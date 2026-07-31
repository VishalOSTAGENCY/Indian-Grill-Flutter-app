import 'package:url_launcher/url_launcher.dart';

/// Thin wrappers around url_launcher for phone, email, and maps.
class Launcher {
  Launcher._();

  static Future<void> call(String phone) =>
      _open(Uri(scheme: 'tel', path: phone.replaceAll(RegExp(r'\s'), '')));

  static Future<void> email(String address) =>
      _open(Uri(scheme: 'mailto', path: address));

  static Future<void> maps(String query) => _open(
        Uri.parse(
          'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(query)}',
        ),
      );

  static Future<void> web(String url) => _open(Uri.parse(url));

  static Future<void> _open(Uri uri) async {
    // Do NOT gate on canLaunchUrl — it returns false on many devices even for
    // launchable URLs (missing query schemes, etc.), silently killing the CTA.
    // Launch directly and fall back through modes.
    try {
      final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (ok) return;
    } catch (_) {/* fall through */}
    try {
      await launchUrl(uri, mode: LaunchMode.platformDefault);
    } catch (_) {/* truly unlaunchable — nothing more to do */}
  }
}
