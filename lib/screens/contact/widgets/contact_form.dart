import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/repository/content_repository.dart';
import '../../../core/services/api_exception.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/validators.dart';
import '../../../widgets/labeled_text_field.dart';

/// Native "Contact Form" card (mirrors the website's dark form section). Submits
/// through `ig-app/v1/enquiry` — no WebView, no reCAPTCHA dependency.
class ContactForm extends StatefulWidget {
  const ContactForm({super.key});

  @override
  State<ContactForm> createState() => _ContactFormState();
}

class _ContactFormState extends State<ContactForm> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _tel = TextEditingController();
  final _comment = TextEditingController();
  bool _submitting = false;

  @override
  void dispose() {
    for (final c in [_name, _email, _tel, _comment]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);
    try {
      await context.read<ContentRepository>().sendEnquiry(
            type: 'contact',
            name: _name.text.trim(),
            email: _email.text.trim(),
            phone: _tel.text.trim(),
            message: _comment.text.trim(),
          );
      if (!mounted) return;
      setState(() => _submitting = false);
      _showSuccess();
      _formKey.currentState!.reset();
      for (final c in [_name, _email, _tel, _comment]) {
        c.clear();
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _submitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(ApiException.from(e).message)),
      );
    }
  }

  void _showSuccess() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        icon: const Icon(Icons.check_circle, color: AppColors.gold, size: 48),
        title: Text('Message Sent', style: AppTheme.heading(fontSize: 20)),
        content: const Text(
          'Thank you for reaching out. We will get back to you shortly.',
          textAlign: TextAlign.center,
        ),
        actions: [
          Center(
            child: ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('DONE'),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.surfaceAlt,
      padding: const EdgeInsets.all(20),
      child: Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: AppColors.bgDark,
          borderRadius: BorderRadius.circular(AppTheme.radiusCard),
        ),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                  child: Text('Send Us a Message',
                      style: AppTheme.script(fontSize: 26))),
              Center(
                child: Text('CONTACT FORM',
                    style: AppTheme.heading(
                        fontSize: 20, color: AppColors.textOnDark)),
              ),
              const SizedBox(height: 6),
              Center(child: Container(width: 56, height: 2, color: AppColors.gold)),
              const SizedBox(height: 22),
              LabeledTextField(
                  controller: _name,
                  label: 'Name',
                  validator: Validators.required),
              LabeledTextField(
                  controller: _email,
                  label: 'Email',
                  keyboardType: TextInputType.emailAddress,
                  validator: Validators.email),
              LabeledTextField(
                  controller: _tel,
                  label: 'Telephone',
                  keyboardType: TextInputType.phone,
                  validator: Validators.phone),
              LabeledTextField(
                  controller: _comment, label: 'Comment', maxLines: 4),
              const SizedBox(height: 6),
              ElevatedButton(
                onPressed: _submitting ? null : _submit,
                child: _submitting
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white))
                    : const Text('SEND'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
