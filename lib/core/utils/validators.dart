/// Reusable form validators for the auth and checkout forms.
class Validators {
  Validators._();

  static String? required(String? v) {
    if (v == null || v.trim().isEmpty) return 'Required';
    return null;
  }

  static String? email(String? v) {
    if (v == null || v.trim().isEmpty) return 'Email is required';
    final re = RegExp(r'^[\w.\-+]+@[\w\-]+\.[\w.\-]+$');
    if (!re.hasMatch(v.trim())) return 'Enter a valid email';
    return null;
  }

  /// Optional email — only validates format when a value is present.
  static String? emailOptional(String? v) {
    if (v == null || v.trim().isEmpty) return null;
    return email(v);
  }

  static String? phone(String? v) {
    if (v == null || v.trim().isEmpty) return 'Phone is required';
    final digits = v.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 7) return 'Enter a valid phone number';
    return null;
  }

  static String? password(String? v) {
    if (v == null || v.isEmpty) return 'Password is required';
    if (v.length < 8) return 'At least 8 characters';
    if (!RegExp(r'[A-Za-z]').hasMatch(v) || !RegExp(r'\d').hasMatch(v)) {
      return 'Use at least one letter and one number';
    }
    return null;
  }

  /// Confirm-password: must be non-empty and match [original].
  static String? Function(String?) confirmPassword(String original) {
    return (String? v) {
      if (v == null || v.isEmpty) return 'Please confirm your password';
      if (v != original) return 'Passwords do not match';
      return null;
    };
  }
}
