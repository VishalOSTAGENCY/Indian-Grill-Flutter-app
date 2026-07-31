import 'package:flutter/material.dart';

/// Colour palette lifted verbatim from the website theme
/// (`wp-content/themes/redchili-cristiano/style.css` CSS variables) so the app
/// matches the site exactly.
class AppColors {
  AppColors._();

  // Backgrounds (dark restaurant theme).
  static const Color bgDark = Color(0xFF1B2024); // --ig-bg-dark
  static const Color bgDarker = Color(0xFF14181B); // --ig-bg-darker
  static const Color bgSoft = Color(0xFF22282D); // --ig-bg-soft

  // Surfaces (light cards on dark canvas).
  static const Color surface = Color(0xFFFFFFFF); // --ig-surface
  static const Color surfaceAlt = Color(0xFFF5F5F5); // --ig-surface-alt

  // Gold accent.
  static const Color gold = Color(0xFFD1A054); // --ig-gold
  static const Color goldSoft = Color(0xFFE4BE7D); // --ig-gold-soft
  static const Color goldDeep = Color(0xFFB6843B); // --ig-gold-deep

  // Text.
  static const Color text = Color(0xFF1B2024); // --ig-text
  static const Color textMuted = Color(0xFF6B6F73); // --ig-text-muted
  static const Color textOnDark = Color(0xFFF4EFE6); // --ig-text-on-dark

  // Borders.
  static const Color border = Color(0x59D1A054); // rgba(209,160,84,.35)
  static const Color borderSoft = Color(0x1FFFFFFF); // rgba(255,255,255,.12)

  // Feedback.
  static const Color error = Color(0xFFC0392B);
  static const Color success = Color(0xFF2E7D32);

  // Overlay used over hero images.
  static const Color overlay = Color(0x8C1B2024); // rgba(27,32,36,.55)
}
