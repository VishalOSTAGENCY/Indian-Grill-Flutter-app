import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/repository/content_repository.dart';
import '../../../core/services/api_exception.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/validators.dart';
import '../../../widgets/labeled_text_field.dart';

/// Native "Send Your Application" card (mirrors the website career form).
/// Submits through `ig-app/v1/enquiry` (type `career`).
class CareerForm extends StatefulWidget {
  const CareerForm({super.key});

  @override
  State<CareerForm> createState() => _CareerFormState();
}

class _CareerFormState extends State<CareerForm> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _mobile = TextEditingController();
  final _designation = TextEditingController();
  final _about = TextEditingController();
  final _cvLink = TextEditingController();
  bool _submitting = false;

  @override
  void dispose() {
    for (final c in [_name, _email, _mobile, _designation, _about, _cvLink]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);
    final message = [
      if (_designation.text.trim().isNotEmpty)
        'Designation: ${_designation.text.trim()}',
      if (_about.text.trim().isNotEmpty) 'About: ${_about.text.trim()}',
      if (_cvLink.text.trim().isNotEmpty) 'CV: ${_cvLink.text.trim()}',
    ].join('\n');
    try {
      await context.read<ContentRepository>().sendEnquiry(
            type: 'career',
            name: _name.text.trim(),
            email: _email.text.trim(),
            phone: _mobile.text.trim(),
            message: message.isEmpty ? 'Job application' : message,
          );
      if (!mounted) return;
      setState(() => _submitting = false);
      _showSuccess();
      _formKey.currentState!.reset();
      for (final c in [_name, _email, _mobile, _designation, _about, _cvLink]) {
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
        title: Text('Application Sent', style: AppTheme.heading(fontSize: 20)),
        content: const Text(
          'Thank you for applying to Indian Grill. We read every single '
          'application and will be in touch if there is a fit.',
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
              Center(child: Text('Apply', style: AppTheme.script(fontSize: 26))),
              Center(
                child: Text('SEND YOUR APPLICATION',
                    textAlign: TextAlign.center,
                    style: AppTheme.heading(
                        fontSize: 18, color: AppColors.textOnDark)),
              ),
              const SizedBox(height: 8),
              Text(
                'Tell us a little about you. Share a link to your CV if you have '
                'one — we read every single application.',
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: AppColors.textOnDark.withValues(alpha: 0.7),
                    fontSize: 13),
              ),
              const SizedBox(height: 20),
              LabeledTextField(
                  controller: _name,
                  label: 'Your Name (required)',
                  validator: Validators.required),
              LabeledTextField(
                  controller: _email,
                  label: 'Your Email (required)',
                  keyboardType: TextInputType.emailAddress,
                  validator: Validators.email),
              LabeledTextField(
                  controller: _mobile,
                  label: 'Your Mobile Number (required)',
                  keyboardType: TextInputType.phone,
                  validator: Validators.phone),
              LabeledTextField(controller: _designation, label: 'Designation'),
              LabeledTextField(
                  controller: _about,
                  label: 'Tell us something interesting about yourself',
                  maxLines: 4),
              LabeledTextField(
                  controller: _cvLink,
                  label: 'Link to your CV (optional)',
                  keyboardType: TextInputType.url),
              const SizedBox(height: 6),
              ElevatedButton(
                onPressed: _submitting ? null : _submit,
                child: _submitting
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white))
                    : const Text('SUBMIT'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
