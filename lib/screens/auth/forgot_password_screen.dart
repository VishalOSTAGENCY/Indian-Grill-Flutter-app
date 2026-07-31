import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/routes/app_routes.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/validators.dart';

/// Two-step password reset:
///   1. Enter email  -> server emails a 6-digit code.
///   2. Enter code + new password -> password is changed and the user is
///      signed in automatically (the API returns a fresh token).
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _code = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  bool _codeSent = false;
  bool _obscure = true;

  @override
  void dispose() {
    for (final c in [_email, _code, _password, _confirm]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _sendCode() async {
    // Only the email field is required at this step.
    if (Validators.email(_email.text.trim()) != null) {
      _formKey.currentState!.validate();
      return;
    }
    final auth = context.read<AuthProvider>();
    final ok = await auth.forgotPassword(_email.text.trim());
    if (!mounted) return;
    if (ok) {
      setState(() => _codeSent = true);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(
            content: Text(
                'If that email is registered, a 6-digit code is on its way.')));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(auth.error ?? AppStrings.genericError)),
      );
    }
  }

  Future<void> _resetPassword() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final ok = await auth.resetPassword(
      email: _email.text.trim(),
      code: _code.text.trim(),
      password: _password.text,
    );
    if (!mounted) return;
    if (ok) {
      final messenger = ScaffoldMessenger.of(context);
      Navigator.of(context)
          .pushNamedAndRemoveUntil(AppRoutes.home, (route) => false);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(
            content: Text('Password updated — you are now signed in.')));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(auth.error ?? AppStrings.genericError)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return Scaffold(
      backgroundColor: AppColors.bgDark,
      appBar: AppBar(backgroundColor: Colors.transparent),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(28),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  Text('Reset Password',
                      style:
                          AppTheme.script(fontSize: 38, color: AppColors.gold)),
                  const SizedBox(height: 6),
                  Text(
                    _codeSent
                        ? 'Enter the code we emailed you and choose a new password.'
                        : 'Enter your account email and we\'ll send you a reset code.',
                    textAlign: TextAlign.center,
                    style: AppTheme.heading(
                        fontSize: 15, color: AppColors.textOnDark),
                  ),
                  const SizedBox(height: 28),

                  // Email — editable in step 1, locked in step 2.
                  TextFormField(
                    controller: _email,
                    enabled: !_codeSent,
                    keyboardType: TextInputType.emailAddress,
                    validator: Validators.email,
                    style: const TextStyle(color: AppColors.text),
                    onFieldSubmitted: (_) => _codeSent ? null : _sendCode(),
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      prefixIcon: Icon(Icons.email_outlined),
                    ),
                  ),

                  if (_codeSent) ...[
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _code,
                      keyboardType: TextInputType.number,
                      maxLength: 6,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                      ],
                      validator: (v) => (v == null || v.trim().length != 6)
                          ? 'Enter the 6-digit code'
                          : null,
                      style: const TextStyle(
                          color: AppColors.text, letterSpacing: 6),
                      decoration: const InputDecoration(
                        labelText: '6-digit code',
                        counterText: '',
                        prefixIcon: Icon(Icons.confirmation_number_outlined),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _password,
                      obscureText: _obscure,
                      validator: Validators.password,
                      style: const TextStyle(color: AppColors.text),
                      decoration: InputDecoration(
                        labelText: 'New password',
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          icon: Icon(_obscure
                              ? Icons.visibility
                              : Icons.visibility_off),
                          onPressed: () =>
                              setState(() => _obscure = !_obscure),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _confirm,
                      obscureText: _obscure,
                      validator: (v) => v != _password.text
                          ? 'Passwords do not match'
                          : null,
                      style: const TextStyle(color: AppColors.text),
                      onFieldSubmitted: (_) => _resetPassword(),
                      decoration: const InputDecoration(
                        labelText: 'Confirm new password',
                        prefixIcon: Icon(Icons.lock_outline),
                      ),
                    ),
                  ],

                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: auth.busy
                          ? null
                          : (_codeSent ? _resetPassword : _sendCode),
                      child: auth.busy
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: Colors.white))
                          : Text(_codeSent ? 'RESET PASSWORD' : 'SEND CODE'),
                    ),
                  ),

                  if (_codeSent) ...[
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: auth.busy ? null : _sendCode,
                      child: const Text('Resend code',
                          style: TextStyle(color: AppColors.gold)),
                    ),
                    TextButton(
                      onPressed: () => setState(() => _codeSent = false),
                      child: const Text('Use a different email',
                          style: TextStyle(color: AppColors.textOnDark)),
                    ),
                  ],

                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    child: const Text('Back to sign in',
                        style: TextStyle(color: AppColors.gold)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
