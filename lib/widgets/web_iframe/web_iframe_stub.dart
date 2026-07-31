import 'package:flutter/widgets.dart';

/// Non-web fallback (never built on mobile — the callers guard with kIsWeb).
class WebIframe extends StatelessWidget {
  const WebIframe({super.key, required this.url});
  final String url;

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
