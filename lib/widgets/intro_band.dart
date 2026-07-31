import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../core/theme/app_theme.dart';

/// Compact dark "intro band" used at the top of the enquiry/content pages
/// (Contact, Careers, Catering). Deliberately short so it doesn't dominate the
/// screen — gold script eyebrow + heading + diamond + a brief line + optional CTA.
class IntroBand extends StatelessWidget {
  const IntroBand({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.text,
    this.buttonLabel,
    this.onButton,
  });

  final String eyebrow;
  final String title;
  final String text;
  final String? buttonLabel;
  final VoidCallback? onButton;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppColors.bgDark,
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
      child: Column(
        children: [
          Text(eyebrow, style: AppTheme.script(fontSize: 20)),
          Text(title.toUpperCase(),
              textAlign: TextAlign.center,
              style: AppTheme.heading(
                  fontSize: 19,
                  color: AppColors.textOnDark,
                  fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          const Icon(Icons.diamond_outlined, color: AppColors.gold, size: 13),
          const SizedBox(height: 10),
          Text(text,
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: AppColors.textOnDark.withValues(alpha: 0.8),
                  height: 1.45,
                  fontSize: 12.5)),
          if (buttonLabel != null) ...[
            const SizedBox(height: 16),
            SizedBox(
              height: 42,
              child: ElevatedButton(
                onPressed: onButton,
                child: Text(buttonLabel!),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
