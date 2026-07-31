import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../core/constants/app_colors.dart';
import 'web_iframe/web_iframe_stub.dart'
    if (dart.library.html) 'web_iframe/web_iframe_web.dart';

/// A WebView embedded *inline* inside a scrolling page.
///
/// Used to drop the website's real content (the Contact Form 7 form, the Google
/// map) into an otherwise-native screen so the design matches the website and
/// submissions go through the original form (reCAPTCHA, validation, email).
///
/// * [showOnlySelector] — inject CSS so only that element shows (e.g. the form
///   section), hiding the site header/footer and sibling sections.
/// * Height auto-sizes to the measured content when [fixedHeight] is null.
/// * Empty gesture recognizers let the parent list scroll while taps still
///   reach the form fields.
class InlineWebView extends StatefulWidget {
  const InlineWebView({
    super.key,
    required this.url,
    this.fixedHeight,
    this.showOnlySelector,
    this.darkBackground = false,
    this.iframe = false,
  });

  final String url;
  final double? fixedHeight;
  final String? showOnlySelector;
  final bool darkBackground;

  /// Load [url] inside an HTML <iframe> instead of as a top-level page. Required
  /// for the Google Maps embed, which refuses to render unless it is framed
  /// ("The Google Maps Embed API must be used in an iframe").
  final bool iframe;

  @override
  State<InlineWebView> createState() => _InlineWebViewState();
}

class _InlineWebViewState extends State<InlineWebView> {
  WebViewController? _controller;
  late double _height = widget.fixedHeight ?? 360;
  bool _error = false;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    // webview_flutter has no web implementation; show a placeholder there.
    if (kIsWeb) return;
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(
          widget.darkBackground ? AppColors.bgDark : AppColors.surface)
      ..addJavaScriptChannel('IGHeight', onMessageReceived: (msg) {
        final h = double.tryParse(msg.message);
        if (h != null && (h - _height).abs() > 2) {
          setState(() => _height = h.clamp(120, 5000));
        }
      })
      ..setNavigationDelegate(NavigationDelegate(
        onPageFinished: (_) {
          if (mounted) setState(() => _loaded = true);
          _onLoaded();
        },
        onWebResourceError: (e) {
          if (e.isForMainFrame ?? true) setState(() => _error = true);
        },
        // Only allow main-frame navigation to the site host (and Google /
        // reCAPTCHA / gstatic for the map + form captcha); block anything else.
        onNavigationRequest: (req) {
          final base = Uri.tryParse(widget.url);
          final target = Uri.tryParse(req.url);
          if (base == null || target == null) return NavigationDecision.navigate;
          final t = target.host.toLowerCase();
          final b = base.host.toLowerCase();
          final allowed = t.isEmpty ||
              t == b ||
              t.endsWith('.$b') ||
              t.contains('google.') ||
              t == 'recaptcha.net' ||
              t.endsWith('.gstatic.com');
          return allowed
              ? NavigationDecision.navigate
              : NavigationDecision.prevent;
        },
      ));
    _load();

    // Safety: never leave the spinner up forever if onPageFinished is missed.
    Future.delayed(const Duration(seconds: 8), () {
      if (mounted && !_loaded) setState(() => _loaded = true);
    });

    // Fallbacks: re-run the isolation in case onPageFinished is missed or fires
    // before the form (and its reCAPTCHA) have finished rendering.
    if (widget.showOnlySelector != null) {
      for (final ms in const [1500, 3000, 5000]) {
        Future.delayed(Duration(milliseconds: ms), () {
          if (mounted) _onLoaded();
        });
      }
    }
  }

  /// Load the content — either the URL directly, or (for the map) wrapped in an
  /// <iframe> so the Google embed will render.
  void _load() {
    if (widget.iframe) {
      _controller?.loadHtmlString(
        _iframeHtml(widget.url),
        baseUrl: 'https://www.google.com/',
      );
    } else {
      _controller?.loadRequest(Uri.parse(widget.url));
    }
  }

  String _iframeHtml(String url) {
    final safe = url.replaceAll('"', '&quot;');
    return '<!DOCTYPE html><html><head>'
        '<meta name="viewport" content="width=device-width, initial-scale=1">'
        '<style>html,body{margin:0;padding:0;height:100%;overflow:hidden}'
        'iframe{border:0;width:100%;height:100%;display:block}</style></head>'
        '<body><iframe src="$safe" allowfullscreen loading="lazy" '
        'referrerpolicy="no-referrer-when-downgrade"></iframe></body></html>';
  }

  /// Quote a Dart string as a safe JS single-quoted string literal.
  String _jsString(String s) => "'${s.replaceAll(r'\', r'\\').replaceAll("'", r"\'")}'";

  void _onLoaded() {
    final sel = widget.showOnlySelector;
    if (sel == null) return;
    final bg = widget.darkBackground ? '#1b2024' : '#f5f5f5';
    // Robust "isolate": walk up from the target element and hide every sibling
    // at each level up to <body>. This shows ONLY the form section regardless of
    // how the page wraps it (header/footer/banner/other sections all disappear).
    final js = '''
      (function(){
        var SEL=${_jsString(sel)}, BG=${_jsString(bg)};
        function isolate(){
          var el=document.querySelector(SEL);
          if(!el){ return; }
          var node=el;
          while(node && node.parentElement){
            var parent=node.parentElement;
            var kids=parent.children;
            for(var i=0;i<kids.length;i++){
              if(kids[i]!==node){ kids[i].style.setProperty('display','none','important'); }
            }
            if(parent.tagName==='BODY'){ break; }
            node=parent;
          }
          try{ document.documentElement.style.background=BG; }catch(e){}
          var b=document.body;
          b.style.setProperty('margin','0','important');
          b.style.setProperty('padding','0','important');
          b.style.setProperty('background',BG,'important');
          el.style.setProperty('display','block','important');
          el.style.setProperty('padding','14px','important');
          if(window.IGHeight){
            IGHeight.postMessage(String(Math.ceil(el.getBoundingClientRect().height)+24));
          }
        }
        isolate();
        [300,800,1600,2800,4200].forEach(function(t){ setTimeout(isolate,t); });
        try{ var t=document.querySelector(SEL); if(t){ new ResizeObserver(isolate).observe(t); } }catch(e){}
        window.addEventListener('resize', isolate);
      })();
    ''';
    _controller?.runJavaScript(js);
  }

  @override
  Widget build(BuildContext context) {
    if (kIsWeb) {
      // Flutter web: embed via an HTML <iframe>. Cross-origin pages can't be
      // restyled, so jump to the form anchor when a selector is given.
      final webUrl = widget.showOnlySelector != null
          ? '${widget.url}${widget.showOnlySelector}'
          : widget.url;
      return SizedBox(
        height: widget.fixedHeight ?? 620,
        child: WebIframe(url: webUrl),
      );
    }
    if (_error) {
      return SizedBox(
        height: 160,
        child: Center(
          child: TextButton.icon(
            icon: const Icon(Icons.refresh, color: AppColors.gold),
            label: const Text('Reload', style: TextStyle(color: AppColors.gold)),
            onPressed: () {
              setState(() {
                _error = false;
                _loaded = false;
              });
              _load();
            },
          ),
        ),
      );
    }
    return SizedBox(
      height: _height,
      child: Stack(
        children: [
          WebViewWidget(
            controller: _controller!,
            // Empty set: the parent scrollable wins vertical drags; taps still
            // reach the embedded form.
            gestureRecognizers: const <Factory<OneSequenceGestureRecognizer>>{},
          ),
          // Loading overlay until the page finishes (hides the blank webview).
          if (!_loaded)
            Positioned.fill(
              child: ColoredBox(
                color: widget.darkBackground
                    ? AppColors.bgDark
                    : AppColors.surface,
                child: const Center(
                  child: SizedBox(
                    height: 26,
                    width: 26,
                    child: CircularProgressIndicator(
                        strokeWidth: 2.4, color: AppColors.gold),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
