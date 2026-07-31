import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/validators.dart';
import '../../widgets/app_header.dart';
import '../../widgets/labeled_field.dart';

/// In-app change password for a signed-in user (verifies the current password).
class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _next = TextEditingController();
  final _confirm = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    for (final c in [_current, _next, _confirm]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final ok = await auth.changePassword(
      currentPassword: _current.text,
      newPassword: _next.text,
    );
    if (!mounted) return;
    if (ok) {
      navigator.pop();
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('Password changed.')));
    } else {
      messenger.showSnackBar(
        SnackBar(content: Text(auth.error ?? AppStrings.genericError)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return Scaffold(
      backgroundColor: AppColors.bgDark,
      appBar: const AppHeader(showBack: true),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(28),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                Text('Change Password',
                    style: AppTheme.script(fontSize: 34, color: AppColors.gold)),
                const SizedBox(height: 24),
                LabeledField(
                  label: 'Current password',
                  child: TextFormField(
                    controller: _current,
                    obscureText: _obscure,
                    validator: Validators.required,
                    style: const TextStyle(color: AppColors.text),
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.lock_outline),
                      suffixIcon: IconButton(
                        icon: Icon(_obscure
                            ? Icons.visibility
                            : Icons.visibility_off),
                        onPressed: () => setState(() => _obscure = !_obscure),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                LabeledField(
                  label: 'New password',
                  child: TextFormField(
                    controller: _next,
                    obscureText: _obscure,
                    validator: Validators.password,
                    style: const TextStyle(color: AppColors.text),
                    decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.lock_reset_outlined)),
                  ),
                ),
                const SizedBox(height: 16),
                LabeledField(
                  label: 'Confirm new password',
                  child: TextFormField(
                    controller: _confirm,
                    obscureText: _obscure,
                    validator: Validators.confirmPassword(_next.text),
                    style: const TextStyle(color: AppColors.text),
                    decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.lock_reset_outlined)),
                  ),
                ),
                const SizedBox(height: 28),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: auth.busy ? null : _save,
                    child: auth.busy
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white))
                        : const Text('CHANGE PASSWORD'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
