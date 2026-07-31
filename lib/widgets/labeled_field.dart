import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';

/// A form field with a small caption label sitting ABOVE it, so the label
/// stays visible even after the user types (unlike an in-field placeholder).
///
/// Wrap any input widget:
/// ```dart
/// LabeledField(label: 'Email', child: TextFormField(...))
/// ```
class LabeledField extends StatelessWidget {
  const LabeledField({super.key, required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 6),
          child: Text(
            label,
            style: const TextStyle(
              color: AppColors.textOnDark,
              fontSize: 13,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.3,
            ),
          ),
        ),
        child,
      ],
    );
  }
}
