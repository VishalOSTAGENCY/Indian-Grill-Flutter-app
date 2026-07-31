import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../core/theme/app_theme.dart';

/// The website's signature section header: a gold Allura "eyebrow" above a
/// centered Cinzel title (see `rcc_section_title()` in the theme).
class SectionTitle extends StatelessWidget {
  const SectionTitle({
    super.key,
    required this.eyebrow,
    required this.title,
    this.onDark = false,
    this.alignment = CrossAxisAlignment.center,
  });

  final String eyebrow;
  final String title;
  final bool onDark;
  final CrossAxisAlignment alignment;

  @override
  Widget build(BuildContext context) {
    final titleColor = onDark ? AppColors.textOnDark : AppColors.text;
    return Column(
      crossAxisAlignment: alignment,
      children: [
        Text(eyebrow, style: AppTheme.script(fontSize: 26)),
        const SizedBox(height: 4),
        Text(
          title,
          textAlign: alignment == CrossAxisAlignment.center
              ? TextAlign.center
              : TextAlign.start,
          style: AppTheme.heading(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: titleColor,
          ),
        ),
        const SizedBox(height: 8),
        Container(width: 56, height: 2, color: AppColors.gold),
      ],
    );
  }
}
