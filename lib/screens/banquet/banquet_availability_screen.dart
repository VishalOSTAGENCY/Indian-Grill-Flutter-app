import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/repository/content_repository.dart';
import '../../core/services/api_exception.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/validators.dart';
import '../../widgets/app_bottom_nav.dart';
import '../../widgets/app_drawer.dart';
import '../../widgets/app_header.dart';
import '../../widgets/intro_band.dart';
import '../../widgets/labeled_text_field.dart';
import '../../widgets/site_footer.dart';

/// "Check Banquet Availability" — native reproduction of the website's banquet
/// availability form (Expected guests, Date, Time, Name, Email, Phone, Message).
/// Submits via `ig-app/v1/enquiry` with type `banquet`.
class BanquetAvailabilityScreen extends StatefulWidget {
  const BanquetAvailabilityScreen({super.key});

  @override
  State<BanquetAvailabilityScreen> createState() =>
      _BanquetAvailabilityScreenState();
}

class _BanquetAvailabilityScreenState extends State<BanquetAvailabilityScreen> {
  final _formKey = GlobalKey<FormState>();
  final _guests = TextEditingController();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _message = TextEditingController();

  DateTime? _date;
  TimeOfDay? _time;
  bool _submitting = false;
  bool _triedSubmit = false;

  @override
  void dispose() {
    for (final c in [_guests, _name, _email, _phone, _message]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 730)),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _time ?? const TimeOfDay(hour: 18, minute: 0),
    );
    if (picked != null) setState(() => _time = picked);
  }

  String? _guestsValidator(String? v) {
    if (v == null || v.trim().isEmpty) return 'Required';
    final n = int.tryParse(v.trim());
    if (n == null || n <= 0) return 'Enter a valid number of guests';
    return null;
  }

  Future<void> _submit() async {
    setState(() => _triedSubmit = true); // reveals any date/time picker errors
    final formOk = _formKey.currentState!.validate();
    if (!formOk || _date == null || _time == null) return;

    setState(() => _submitting = true);
    final timeLabel = _time!.format(context);
    final message = [
      'Preferred time: $timeLabel',
      if (_message.text.trim().isNotEmpty) 'Message: ${_message.text.trim()}',
    ].join('\n');

    try {
      await context.read<ContentRepository>().sendEnquiry(
            type: 'banquet',
            name: _name.text.trim(),
            email: _email.text.trim(),
            phone: _phone.text.trim(),
            preferredDate: DateFormat('yyyy-MM-dd').format(_date!),
            partySize: int.tryParse(_guests.text.trim()),
            message: message,
          );
      if (!mounted) return;
      setState(() => _submitting = false);
      _showSuccess();
      _formKey.currentState!.reset();
      for (final c in [_guests, _name, _email, _phone, _message]) {
        c.clear();
      }
      setState(() {
        _date = null;
        _time = null;
        _triedSubmit = false;
      });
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
        title: Text('Request Sent', style: AppTheme.heading(fontSize: 20)),
        content: const Text(
          'Thank you! We will check availability and get back to you within '
          'one business day.',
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
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: const AppHeader(),
      drawer: const AppDrawer(),
      bottomNavigationBar: const AppBottomNav(currentIndex: 4),
      body: SingleChildScrollView(
        padding: EdgeInsets.zero,
        child: Column(
          children: [
            const IntroBand(
              eyebrow: 'Plan Your Event',
              title: 'Check Banquet Availability',
              text: 'Share your date, time and guest count — our team will '
                  'confirm availability within one business day.',
            ),
            _formCard(),
            const SiteFooter(),
          ],
        ),
      ),
    );
  }

  Widget _formCard() {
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
                  child: Text('Reserve the Hall',
                      style: AppTheme.script(fontSize: 26))),
              Center(
                child: Text('AVAILABILITY REQUEST',
                    textAlign: TextAlign.center,
                    style: AppTheme.heading(
                        fontSize: 18, color: AppColors.textOnDark)),
              ),
              const SizedBox(height: 22),
              LabeledTextField(
                controller: _guests,
                label: 'Expected Number of Guests',
                keyboardType: TextInputType.number,
                validator: _guestsValidator,
              ),
              _dateField(),
              _timeField(),
              LabeledTextField(
                controller: _name,
                label: 'Name',
                validator: Validators.required,
              ),
              LabeledTextField(
                controller: _email,
                label: 'Email Address',
                keyboardType: TextInputType.emailAddress,
                validator: Validators.email,
              ),
              LabeledTextField(
                controller: _phone,
                label: 'Phone Number',
                keyboardType: TextInputType.phone,
                validator: Validators.phone,
              ),
              LabeledTextField(
                controller: _message,
                label: 'Message',
                maxLines: 4,
              ),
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

  Widget _dateField() => _pickerField(
        label: 'Date',
        value: _date != null
            ? DateFormat('EEE, MMM d, y').format(_date!)
            : 'Select a date',
        hasValue: _date != null,
        icon: Icons.calendar_today_outlined,
        onTap: _pickDate,
        error: _date == null ? 'Please select a date' : null,
      );

  Widget _timeField() => _pickerField(
        label: 'Time',
        value: _time != null ? _time!.format(context) : 'Select a time',
        hasValue: _time != null,
        icon: Icons.access_time,
        onTap: _pickTime,
        error: _time == null ? 'Please select a time' : null,
      );

  /// A tappable field styled like [LabeledTextField], for date/time pickers.
  /// [error] is only shown after a failed submit attempt (tracked implicitly by
  /// a repaint), matching the form-field error style.
  Widget _pickerField({
    required String label,
    required String value,
    required bool hasValue,
    required IconData icon,
    required VoidCallback onTap,
    String? error,
  }) {
    final showError = _triedSubmit && error != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label(label),
        InkWell(
          onTap: onTap,
          child: InputDecorator(
            decoration: InputDecoration(
              isDense: true,
              suffixIcon:
                  Icon(icon, size: 18, color: AppColors.textMuted),
              errorText: showError ? error : null,
            ),
            child: Text(
              value,
              style: TextStyle(
                  color: hasValue ? AppColors.text : AppColors.textMuted),
            ),
          ),
        ),
        const SizedBox(height: 14),
      ],
    );
  }
}
