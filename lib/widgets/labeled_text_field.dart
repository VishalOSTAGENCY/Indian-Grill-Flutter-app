import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';

/// A labelled text field styled for the dark "contact form" card: an
/// uppercase cream label above a white input, matching the website forms.
class LabeledTextField extends StatelessWidget {
  const LabeledTextField({
    super.key,
    required this.controller,
    required this.label,
    this.keyboardType,
    this.maxLines = 1,
    this.validator,
    this.textInputAction,
  });

  final TextEditingController controller;
  final String label;
  final TextInputType? keyboardType;
  final int maxLines;
  final String? Function(String?)? validator;
  final TextInputAction? textInputAction;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label.toUpperCase(),
            style: TextStyle(
                color: AppColors.textOnDark.withValues(alpha: 0.85),
                fontSize: 11,
                letterSpacing: 1,
                fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          validator: validator,
          textInputAction: textInputAction,
          style: const TextStyle(color: AppColors.text),
          decoration: const InputDecoration(isDense: true),
        ),
        const SizedBox(height: 14),
      ],
    );
  }
}
