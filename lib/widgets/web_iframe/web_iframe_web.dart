import 'dart:ui_web' as ui_web;

import 'package:flutter/widgets.dart';
import 'package:web/web.dart' as web;

/// Web implementation: renders an HTML `<iframe>` via [HtmlElementView].
/// Used because `webview_flutter` has no web backend.
class WebIframe extends StatelessWidget {
  WebIframe({super.key, required this.url})
      : _viewType = 'ig-iframe-${url.hashCode}' {
    if (_registered.add(_viewType)) {
      ui_web.platformViewRegistry.registerViewFactory(_viewType, (int _) {
        final iframe =
            web.document.createElement('iframe') as web.HTMLIFrameElement;
        iframe.src = url;
        iframe.style.border = '0';
        iframe.style.width = '100%';
        iframe.style.height = '100%';
        iframe.setAttribute('frameborder', '0');
        iframe.setAttribute('loading', 'lazy');
        return iframe;
      });
    }
  }

  final String url;
  final String _viewType;

  static final Set<String> _registered = <String>{};

  @override
  Widget build(BuildContext context) => HtmlElementView(viewType: _viewType);
}
