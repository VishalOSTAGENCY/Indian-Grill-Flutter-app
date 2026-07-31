import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../../core/config/app_config.dart';
import '../../core/constants/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/app_bottom_nav.dart';
import '../../widgets/app_drawer.dart';
import '../../widgets/app_header.dart';
import '../../widgets/app_network_image.dart';
import '../../widgets/intro_band.dart';
import '../../widgets/site_footer.dart';
import 'widgets/career_form.dart';

/// Faithful reproduction of the website's Careers page (`template-career.php`):
/// intro band, "What We Offer" perks, culture split, and the application form —
/// the **original** Contact Form 7 form (id 3371) embedded *inline* from the
/// page's `#ig-apply` section (reCAPTCHA, CV upload, email all real), shown the
/// same way the Contact page embeds its form.
class CareersScreen extends StatefulWidget {
  const CareersScreen({super.key});

  @override
  State<CareersScreen> createState() => _CareersScreenState();
}

class _CareersScreenState extends State<CareersScreen> {
  final _formKey = GlobalKey();
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  static const _perks = [
    (
      icon: Icons.workspace_premium_outlined,
      title: 'Paid Training',
      text: 'Every new hire is paid from day one of training. We invest in you.'
    ),
    (
      icon: Icons.ramen_dining_outlined,
      title: 'Meals on Shift',
      text: 'Hot family meal at the start of every service. Always.'
    ),
    (
      icon: Icons.schedule,
      title: 'Stable Schedules',
      text: 'Schedules posted two weeks ahead. Paid time off from year one.'
    ),
    (
      icon: Icons.star_outline,
      title: 'Real Growth',
      text: 'Promote from within. Line cook to senior in eighteen months.'
    ),
  ];

  static const _culturePoints = [
    'Hand-ground spices and from-scratch sauces every morning.',
    'A flat, respectful kitchen — yelling is not how we run service.',
    'Mentorship from senior chefs with two decades on the line.',
    'Long-term thinking — most of our team has been here three years or more.',
  ];

  void _scrollToForm() {
    final ctx = _formKey.currentContext;
    if (ctx == null || !_scroll.hasClients) return;
    final box = ctx.findRenderObject();
    if (box is! RenderBox) return;
    // Compute the exact scroll offset that reveals the form, then animate to it
    // (deterministic — ensureVisible can silently no-op on some layouts).
    final viewport = RenderAbstractViewport.of(box);
    final reveal = viewport.getOffsetToReveal(box, 0.0).offset - 12;
    final target = reveal.clamp(
        _scroll.position.minScrollExtent, _scroll.position.maxScrollExtent);
    _scroll.animateTo(target,
        duration: const Duration(milliseconds: 500), curve: Curves.easeInOut);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: const AppHeader(),
      drawer: const AppDrawer(),
      bottomNavigationBar: const AppBottomNav(currentIndex: 4),
      // SingleChildScrollView (not ListView) so every section — including the
      // form far below — is laid out; a lazy ListView never builds the off-screen
      // form, leaving _formKey.currentContext null and scroll-to-form dead.
      body: SingleChildScrollView(
        controller: _scroll,
        padding: EdgeInsets.zero,
        child: Column(
          children: [
            _intro(),
            _whatWeOffer(),
            _culture(),
            // Native application form (submits via ig-app/v1/enquiry).
            Container(key: _formKey, child: const CareerForm()),
            const SiteFooter(),
          ],
        ),
      ),
    );
  }

  // 1. Intro band (compact, shared).
  Widget _intro() => IntroBand(
        eyebrow: 'Join the Team',
        title: 'Careers at Indian Grill',
        text: 'Kitchen, floor, front-of-house — we\'re looking for people who '
            'care about the craft. Fair wages and a real path to grow.',
        buttonLabel: 'APPLY NOW',
        onButton: _scrollToForm,
      );

  // 2. What we offer (perk cards).
  Widget _whatWeOffer() {
    return Container(
      color: AppColors.surfaceAlt,
      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
      child: Column(
        children: [
          Text('Why Indian Grill', style: AppTheme.script(fontSize: 24)),
          const SizedBox(height: 2),
          Text('WHAT WE OFFER',
              style:
                  AppTheme.heading(fontSize: 22, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Container(width: 56, height: 2, color: AppColors.gold),
          const SizedBox(height: 24),
          ..._perks.map((p) => Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppTheme.radiusCard),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 4)),
                  ],
                ),
                child: Column(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.gold),
                      ),
                      child: Icon(p.icon, color: AppColors.gold, size: 26),
                    ),
                    const SizedBox(height: 14),
                    Text(p.title.toUpperCase(),
                        style: AppTheme.heading(
                            fontSize: 14, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 6),
                    Text(p.text,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 13,
                            height: 1.5)),
                  ],
                ),
              )),
        ],
      ),
    );
  }

  // 3. Culture split (photo + copy + bullets).
  Widget _culture() {
    return Container(
      color: AppColors.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 16 / 10,
            child: AppNetworkImage(
              url: '${AppConfig.siteBase}/cristiano-assets/career-culture.jpg',
              fit: BoxFit.cover,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Our Culture', style: AppTheme.script(fontSize: 24)),
                const SizedBox(height: 2),
                Text('WORK WITH PEOPLE WHO CARE',
                    style: AppTheme.heading(
                        fontSize: 20, fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Container(width: 48, height: 2, color: AppColors.gold),
                const SizedBox(height: 16),
                Text(
                  'We run a calm, disciplined kitchen and a warm, focused floor. '
                  'We pay well, train thoroughly, and promote from within. If you '
                  'want to learn and to be trusted, you will fit in here.',
                  style: const TextStyle(
                      color: AppColors.textMuted, height: 1.6, fontSize: 14),
                ),
                const SizedBox(height: 16),
                ..._culturePoints.map((t) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Padding(
                            padding: EdgeInsets.only(top: 2),
                            child: Icon(Icons.check_circle,
                                color: AppColors.gold, size: 18),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(t,
                                style: const TextStyle(
                                    color: AppColors.text,
                                    fontSize: 14,
                                    height: 1.5)),
                          ),
                        ],
                      ),
                    )),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
