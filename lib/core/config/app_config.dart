import 'dart:io' show Platform;
import 'package:flutter/foundation.dart';

/// Central configuration for the app's connection to the WordPress backend.
///
/// The environment is selected at build/run time with a `--dart-define`:
/// ```
/// flutter run --dart-define=FLAVOR=dev       # local XAMPP
/// flutter run --dart-define=FLAVOR=staging   # default
/// flutter run --dart-define=FLAVOR=prod      # production
/// ```
/// An explicit `--dart-define=API_BASE_URL=...` always overrides the flavour's
/// default base (handy for CI, a LAN device, or a one-off target).
enum AppFlavor { dev, staging, prod }

class AppConfig {
  AppConfig._();

  static const String _flavorName =
      String.fromEnvironment('FLAVOR', defaultValue: 'staging');
  static const String _apiBaseOverride = String.fromEnvironment('API_BASE_URL');

  /// Production / staging bases (WordPress installed at the domain root).
  static const String _prodBase = 'https://indian-grill.com';
  static const String _stagingBase = 'https://dev.indian-grill.com';

  /// LAN IP / domain for a physical device when running the `dev` flavour
  /// (e.g. `'192.168.0.114'`). Leave null to auto-select localhost / 10.0.2.2.
  static const String? _localOverride = null;

  /// Resolved flavour for this build.
  static AppFlavor get flavor {
    switch (_flavorName.toLowerCase().trim()) {
      case 'prod':
      case 'production':
        return AppFlavor.prod;
      case 'dev':
      case 'development':
      case 'local':
        return AppFlavor.dev;
      default:
        return AppFlavor.staging;
    }
  }

  /// True only for a production build — use to gate debug-only UI.
  static bool get isProd => flavor == AppFlavor.prod;

  /// Human-readable flavour label (for a debug banner, logs, etc.).
  static String get flavorLabel {
    switch (flavor) {
      case AppFlavor.prod:
        return 'Production';
      case AppFlavor.staging:
        return 'Staging';
      case AppFlavor.dev:
        return 'Development';
    }
  }

  /// Scheme + host (+ install path), WITHOUT a trailing slash.
  static String get _siteBase {
    if (_apiBaseOverride.isNotEmpty) return _apiBaseOverride;
    switch (flavor) {
      case AppFlavor.prod:
        return _prodBase;
      case AppFlavor.staging:
        return _stagingBase;
      case AppFlavor.dev:
        if (_localOverride != null) {
          return 'http://$_localOverride/indian-grill';
        }
        if (kIsWeb) return 'http://localhost/indian-grill';
        // dart:io is safe here because kIsWeb already returned above.
        if (Platform.isAndroid) return 'http://10.0.2.2/indian-grill';
        return 'http://localhost/indian-grill';
    }
  }

  /// Public site base (scheme + host + install path), no trailing slash.
  /// Used for theme assets like `cristiano-assets/*` that aren't served via REST.
  static String get siteBase => _siteBase;

  /// WordPress REST root, e.g. `https://dev.indian-grill.com/wp-json`.
  static String get wpJson => '$_siteBase/wp-json';

  /// App-specific namespace (auth, orders, content).
  static String get igApp => '$wpJson/ig-app/v1';

  /// WooCommerce Store API namespace (the food menu / catalogue).
  static String get store => '$wpJson/wc/store/v1';

  /// Front-end WordPress pages that host the original Contact Form 7 forms
  /// (with reCAPTCHA, validation, file upload and email). Shown in a WebView so
  /// the app submits through the exact same form the website uses.
  static String get careerFormUrl => '$_siteBase/career/';
  static String get contactPageUrl => '$_siteBase/contact-us-2/';
  static String get cateringFormUrl => '$_siteBase/catering-enquiry/';
  static String get reservationFormUrl => '$_siteBase/reservation/';
  static String get cakeFormUrl => '$_siteBase/cake-request/';

  /// Banquet info + banquet menu pages. No native screen yet, so the drawer
  /// opens these website pages.
  static String get banquetUrl => '$_siteBase/banquet/';
  static String get banquetMenuUrl => '$_siteBase/banquet-menu/';

  /// Google Maps embed for the restaurant location (keyless share-embed URL).
  static String get mapEmbedUrl =>
      'https://maps.google.com/maps?q=${Uri.encodeComponent("969 Bethlehem Pike, Montgomeryville, PA 18936")}&t=m&z=15&ie=UTF8&iwloc=&output=embed&hl=en';

  static const Duration connectTimeout = Duration(seconds: 20);
  static const Duration receiveTimeout = Duration(seconds: 20);

  static const int defaultPageSize = 20;
}
