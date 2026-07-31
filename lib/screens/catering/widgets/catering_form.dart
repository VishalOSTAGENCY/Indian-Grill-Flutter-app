import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/repository/content_repository.dart';
import '../../../core/services/api_exception.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/validators.dart';
import '../../../widgets/labeled_text_field.dart';

/// Native "Catering Enquiry" form (mirrors the website's dark form section and
/// the real CF7 catering form fields). Submits via `ig-app/v1/enquiry`.
class CateringForm extends StatefulWidget {
  const CateringForm({super.key});

  @override
  State<CateringForm> createState() => _CateringFormState();
}

class _CateringFormState extends State<CateringForm> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _contact = TextEditingController();
  final _guests = TextEditingController();
  final _comments = TextEditingController();

  DateTime? _eventDate;
  String _eventTime = 'Lunch';
  String _catering = 'On Premises';
  String _mealType = 'Sit Down Party';
  String _food = 'Vegetarian';
  bool _submitting = false;

  static const _eventTimes = ['Lunch', 'Dinner', 'Lunch and Dinner', 'Other'];
  static const _cateringTypes = ['On Premises', 'External Location'];
  static const _mealTypes = [
    'Sit Down Party',
    'Buffet',
    'Cocktail Reception',
    'Family Style',
  ];
  static const _foodTypes = ['Vegetarian', 'Non Vegetarian', 'Both'];

  @override
  void dispose() {
    for (final c in [_name, _email, _contact, _guests, _comments]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 730)),
    );
    if (picked != null) setState(() => _eventDate = picked);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_eventDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select an event date.')),
      );
      return;
    }
    setState(() => _submitting = true);
    final message = [
      'Event Time: $_eventTime',
      'Type of Catering: $_catering',
      'Meal Type: $_mealType',
      'Type of Food: $_food',
      if (_comments.text.trim().isNotEmpty) 'Comments: ${_comments.text.trim()}',
    ].join('\n');
    try {
      await context.read<ContentRepository>().sendEnquiry(
            type: 'catering',
            name: _name.text.trim(),
            email: _email.text.trim(),
            phone: _contact.text.trim(),
            preferredDate: DateFormat('yyyy-MM-dd').format(_eventDate!),
            partySize: int.tryParse(_guests.text.trim()),
            message: message,
          );
      if (!mounted) return;
      setState(() => _submitting = false);
      _showSuccess();
      _formKey.currentState!.reset();
      for (final c in [_name, _email, _contact, _guests, _comments]) {
        c.clear();
      }
      setState(() => _eventDate = null);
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
        title: Text('Enquiry Sent', style: AppTheme.heading(fontSize: 20)),
        content: const Text(
          'Thank you! We will come back to you with a quote within one business day.',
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
                  child: Text("Let's Talk",
                      style: AppTheme.script(fontSize: 26))),
              Center(
                child: Text('CATERING ENQUIRY',
                    textAlign: TextAlign.center,
                    style: AppTheme.heading(
                        fontSize: 18, color: AppColors.textOnDark)),
              ),
              const SizedBox(height: 8),
              Text(
                'Tell us about your event and we will come back with a quote '
                'within one business day.',
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: AppColors.textOnDark.withValues(alpha: 0.7),
                    fontSize: 13),
              ),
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
                  controller: _contact,
                  label: 'Contact Number',
                  keyboardType: TextInputType.phone,
                  validator: Validators.phone),
              _dateField(),
              _dropdown('Event Time', _eventTime, _eventTimes,
                  (v) => setState(() => _eventTime = v!)),
              _dropdown('Type of Catering', _catering, _cateringTypes,
                  (v) => setState(() => _catering = v!)),
              _dropdown('Meal Type', _mealType, _mealTypes,
                  (v) => setState(() => _mealType = v!)),
              _dropdown('Type of Food', _food, _foodTypes,
                  (v) => setState(() => _food = v!)),
              LabeledTextField(
                  controller: _guests,
                  label: 'Estimated Number of Guests',
                  keyboardType: TextInputType.number),
              LabeledTextField(
                  controller: _comments, label: 'Comments', maxLines: 4),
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

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(text.toUpperCase(),
            style: TextStyle(
                color: AppColors.textOnDark.withValues(alpha: 0.85),
                fontSize: 11,
                letterSpacing: 1,
                fontWeight: FontWeight.w600)),
      );

  Widget _dateField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label('Event Date'),
        InkWell(
          onTap: _pickDate,
          child: InputDecorator(
            decoration: const InputDecoration(
              isDense: true,
              suffixIcon: Icon(Icons.calendar_today_outlined,
                  size: 18, color: AppColors.textMuted),
            ),
            child: Text(
              _eventDate != null
                  ? DateFormat('EEE, MMM d, y').format(_eventDate!)
                  : 'Select a date',
              style: TextStyle(
                  color:
                      _eventDate != null ? AppColors.text : AppColors.textMuted),
            ),
          ),
        ),
        const SizedBox(height: 14),
      ],
    );
  }

  Widget _dropdown(String label, String value, List<String> items,
      ValueChanged<String?> onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label(label),
        DropdownButtonFormField<String>(
          initialValue: value,
          isExpanded: true,
          decoration: const InputDecoration(isDense: true),
          style: const TextStyle(color: AppColors.text, fontSize: 15),
          dropdownColor: AppColors.surface,
          icon: const Icon(Icons.keyboard_arrow_down, color: AppColors.textMuted),
          items: items
              .map((e) => DropdownMenuItem(value: e, child: Text(e)))
              .toList(),
          onChanged: onChanged,
        ),
        const SizedBox(height: 14),
      ],
    );
  }
}
