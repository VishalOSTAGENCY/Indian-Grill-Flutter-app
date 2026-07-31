import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:provider/provider.dart';

import '../../core/config/app_config.dart';
import '../../core/constants/app_colors.dart';
import '../../core/providers/info_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/launcher.dart';
import '../../widgets/app_bottom_nav.dart';
import '../../widgets/app_drawer.dart';
import '../../widgets/app_header.dart';
import '../../widgets/inline_web_view.dart';
import '../../widgets/intro_band.dart';
import '../../widgets/site_footer.dart';
import 'widgets/contact_form.dart';

/// Section-for-section reproduction of the website's Contact page
/// (`template-contact.php`): hero title, intro, contact details, opening hours,
/// Find Us map, and the **original** Contact Form 7 form (id 49) embedded inline
/// so submissions go through the real form (reCAPTCHA, validation, email).
class ContactScreen extends StatefulWidget {
  const ContactScreen({super.key});

  @override
  State<ContactScreen> createState() => _ContactScreenState();
}

class _ContactScreenState extends State<ContactScreen> {
  final _scroll = ScrollController();
  final _formKey = GlobalKey();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _scrollToForm() {
    final ctx = _formKey.currentContext;
    if (ctx == null || !_scroll.hasClients) return;
    final box = ctx.findRenderObject();
    if (box is! RenderBox) return;
    final viewport = RenderAbstractViewport.of(box);
    final reveal = viewport.getOffsetToReveal(box, 0.0).offset - 12;
    final target = reveal.clamp(
        _scroll.position.minScrollExtent, _scroll.position.maxScrollExtent);
    _scroll.animateTo(target,
        duration: const Duration(milliseconds: 500), curve: Curves.easeInOut);
  }

  // Fallbacks used only when the /info payload hasn't loaded.
  static const _address1 = '969 Bethlehem Pike';
  static const _address2 = 'Montgomeryville, PA 18936';
  static const _phone = '215-855-4900';
  static const _email = 'contact@indian-grill.com';

  // Matches the template's default opening hours.
  static const _hours = [
    ('Monday', '11:30 - 21:30', 1),
    ('Tuesday', '11:30 - 21:30', 2),
    ('Wednesday', '11:30 - 21:30', 3),
    ('Thursday', '11:30 - 21:30', 4),
    ('Friday', '11:30 - 21:30', 5),
    ('Saturday', '11:30 - 22:00', 6),
    ('Sunday', '11:30 - 22:00', 7),
  ];

  @override
  Widget build(BuildContext context) {
    final info = context.watch<InfoProvider>().info;
    final address = (info?.addressLine.isNotEmpty == true)
        ? info!.addressLine
        : '$_address1, $_address2';
    final phone = (info?.phone.isNotEmpty == true) ? info!.phone : _phone;
    final email = (info?.email.isNotEmpty == true) ? info!.email : _email;

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: const AppHeader(),
      drawer: const AppDrawer(),
      bottomNavigationBar: const AppBottomNav(currentIndex: 4),
      body: SingleChildScrollView(
        controller: _scroll,
        padding: EdgeInsets.zero,
        child: Column(
          children: [
            _intro(),
            _contactInfo(address, phone, email),
            _openingHours(),
            _findUs(address),
            Container(key: _formKey, child: const ContactForm()),
            const SiteFooter(),
          ],
        ),
      ),
    );
  }

  // Compact dark intro band (shared with Catering / Careers).
  Widget _intro() => IntroBand(
        eyebrow: 'Get in Touch',
        title: 'Contact Us',
        text: 'Questions, reservations, private dining or catering — '
            'we\'d love to hear from you.',
        buttonLabel: 'SEND A MESSAGE',
        onButton: _scrollToForm,
      );

  // Address / phone / email rows.
  Widget _contactInfo(String address, String phone, String email) {
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
      child: Column(
        children: [
          _infoRow(Icons.location_on_outlined, address,
              () => Launcher.maps(address)),
          _infoRow(Icons.phone_outlined, phone, () => Launcher.call(phone)),
          _infoRow(Icons.mail_outline, email, () => Launcher.email(email)),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String text, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.gold),
              ),
              child: Icon(icon, color: AppColors.goldDeep, size: 20),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(text,
                  style: const TextStyle(
                      color: AppColors.text, fontSize: 14, height: 1.4)),
            ),
          ],
        ),
      ),
    );
  }

  // Opening hours card.
  Widget _openingHours() {
    final today = DateTime.now().weekday;
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      child: Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: const Color(0xFFFBF6EC), // warm cream, like the site
          borderRadius: BorderRadius.circular(AppTheme.radiusCard),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            Text('OPENING HOURS',
                style: AppTheme.heading(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Container(width: 56, height: 2, color: AppColors.gold),
            const SizedBox(height: 18),
            ..._hours.map((h) {
              final isToday = h.$3 == today;
              return Container(
                padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 8),
                decoration: BoxDecoration(
                  color: isToday
                      ? AppColors.gold.withValues(alpha: 0.18)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Row(
                  children: [
                    Text(h.$1.toUpperCase(),
                        style: TextStyle(
                            fontSize: 12.5,
                            letterSpacing: 0.5,
                            fontWeight:
                                isToday ? FontWeight.w700 : FontWeight.w500,
                            color: AppColors.text)),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: DottedLine(),
                      ),
                    ),
                    Text(h.$2,
                        style: TextStyle(
                            fontSize: 12.5,
                            color: AppColors.textMuted,
                            fontWeight:
                                isToday ? FontWeight.w700 : FontWeight.w500)),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  // Find Us map (real Google embed, inline).
  Widget _findUs(String address) {
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      child: Column(
        children: [
          Text('FIND US',
              style: AppTheme.heading(fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Container(width: 56, height: 2, color: AppColors.gold),
          const SizedBox(height: 18),
          Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppTheme.radiusCard),
              border: Border.all(color: AppColors.border),
              boxShadow: [
                BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 14,
                    offset: const Offset(0, 6)),
              ],
            ),
            child: Column(
              children: [
                SizedBox(
                  height: 220,
                  width: double.infinity,
                  child: InlineWebView(
                    url: AppConfig.mapEmbedUrl,
                    fixedHeight: 220,
                    iframe: true,
                  ),
                ),
                Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: const BoxDecoration(
                    color: AppColors.surfaceAlt,
                    border: Border(top: BorderSide(color: AppColors.border)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.location_on,
                          color: AppColors.gold, size: 24),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(address,
                            style: const TextStyle(
                                color: AppColors.text,
                                fontSize: 13,
                                height: 1.35)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              icon: const Icon(Icons.directions, size: 18),
              label: const Text('GET DIRECTIONS'),
              onPressed: () => Launcher.maps(address),
            ),
          ),
        ],
      ),
    );
  }

}

/// A thin dotted leader line between a day and its hours.
class DottedLine extends StatelessWidget {
  const DottedLine({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 1,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final count = (constraints.maxWidth / 6).floor();
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(
              count > 0 ? count : 1,
              (_) => Container(
                width: 2,
                height: 1,
                color: AppColors.textMuted.withValues(alpha: 0.45),
              ),
            ),
          );
        },
      ),
    );
  }
}
