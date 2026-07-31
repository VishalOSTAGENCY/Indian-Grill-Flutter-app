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
import 'widgets/catering_form.dart';

/// Section-for-section reproduction of the website's Catering Enquiry page
/// (`template-catering-enquiry.php`): hero, intro, split, packages, the native
/// enquiry form, and a FAQ accordion.
class CateringScreen extends StatefulWidget {
  const CateringScreen({super.key});

  @override
  State<CateringScreen> createState() => _CateringScreenState();
}

class _CateringScreenState extends State<CateringScreen> {
  final _formKey = GlobalKey();
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  static const _bullets = [
    'Menus for every diet — vegan, Jain, halal, gluten-free.',
    'Serve-ware, staff, and on-site chefs included on Celebration and Grand Banquet.',
    'Tasting sessions available on request.',
    'Full setup and breakdown — we leave your venue spotless.',
  ];

  static const _packages = [
    (
      title: 'Essential',
      desc: 'Classic buffet menu for up to 50 guests.',
      detail: '6 dishes · 2 breads · 1 dessert',
      featured: false,
    ),
    (
      title: 'Celebration',
      desc: 'Extended menu with a live counter for up to 150 guests.',
      detail: '10 dishes · Tandoor station · 2 desserts',
      featured: true,
    ),
    (
      title: 'Grand Banquet',
      desc: 'Full-service catering for weddings and large events.',
      detail: 'Custom menu · 3 live counters · Thali service',
      featured: false,
    ),
  ];

  static const _faq = [
    (
      'How far in advance should I book?',
      'For weekends and festive dates, 3–4 weeks is ideal. Weekday events can usually be arranged with 10 days notice.'
    ),
    (
      'Do you provide staff and equipment?',
      'Yes — servers, live-counter chefs, chafing dishes, and serve-ware are all included on Celebration and Grand Banquet packages.'
    ),
    (
      'Is a tasting session available?',
      'Complimentary tastings are available for orders above 150 guests; smaller tastings are charged per plate.'
    ),
    (
      'Can you handle dietary restrictions?',
      'Every menu can be adjusted for vegan, Jain, halal, gluten-free, and nut-free. Tell us on the enquiry form.'
    ),
  ];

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: const AppHeader(),
      drawer: const AppDrawer(),
      bottomNavigationBar: const AppBottomNav(currentIndex: 4),
      // SingleChildScrollView so the form (mid-list) is always laid out and the
      // enquiry buttons can reliably scroll to it (a lazy ListView wouldn't).
      body: SingleChildScrollView(
        controller: _scroll,
        padding: EdgeInsets.zero,
        child: Column(
          children: [
            _intro(),
            _split(),
            _packagesSection(),
            Container(key: _formKey, child: const CateringForm()),
            _faqSection(),
            const SiteFooter(),
          ],
        ),
      ),
    );
  }

  // 1. Intro band (compact, shared).
  Widget _intro() => IntroBand(
        eyebrow: 'Bring the Grill to You',
        title: 'Catering Enquiry',
        text: 'Weddings, corporate lunches, private events — we bring the full '
            'Indian Grill experience to your venue.',
        buttonLabel: 'SEND AN ENQUIRY',
        onButton: _scrollToForm,
      );

  // 2. Split — photo + copy + bullets.
  Widget _split() {
    return Container(
      color: AppColors.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 16 / 10,
            child: AppNetworkImage(
              url: '${AppConfig.siteBase}/cristiano-assets/hero-indian-thali.jpg',
              fit: BoxFit.cover,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('How We Cater', style: AppTheme.script(fontSize: 24)),
                const SizedBox(height: 2),
                Text('FROM 20 GUESTS TO 2,000',
                    style: AppTheme.heading(
                        fontSize: 20, fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Container(width: 48, height: 2, color: AppColors.gold),
                const SizedBox(height: 16),
                Text(
                  'Our catering team brings the full Indian Grill experience to '
                  'your venue — tandoor stations, live chaat counters, regional '
                  'thalis, and bespoke menus tailored to your event.',
                  style: const TextStyle(
                      color: AppColors.textMuted, height: 1.6, fontSize: 14),
                ),
                const SizedBox(height: 16),
                ..._bullets.map((t) => Padding(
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

  // 3. Packages.
  Widget _packagesSection() {
    return Container(
      color: AppColors.surfaceAlt,
      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
      child: Column(
        children: [
          Text('Packages', style: AppTheme.script(fontSize: 24)),
          const SizedBox(height: 2),
          Text('PICK A STARTING POINT',
              textAlign: TextAlign.center,
              style:
                  AppTheme.heading(fontSize: 22, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          const Icon(Icons.diamond_outlined, color: AppColors.gold, size: 14),
          const SizedBox(height: 8),
          Text('Every package is fully customisable.',
              style: const TextStyle(
                  color: AppColors.textMuted, fontSize: 13)),
          const SizedBox(height: 24),
          ..._packages.map(_packageCard),
        ],
      ),
    );
  }

  Widget _packageCard(
      ({String title, String desc, String detail, bool featured}) p) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppTheme.radiusCard),
        border: Border.all(
          color: p.featured ? AppColors.gold : AppColors.border,
          width: p.featured ? 1.5 : 1,
        ),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        children: [
          if (p.featured)
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                  color: AppColors.gold,
                  borderRadius: BorderRadius.circular(999)),
              child: Text('MOST POPULAR',
                  style: AppTheme.heading(
                      fontSize: 10, color: Colors.white, letterSpacing: 1)),
            ),
          Text(p.title.toUpperCase(),
              style:
                  AppTheme.heading(fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text(p.desc,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  color: AppColors.textMuted, fontSize: 13, height: 1.5)),
          const SizedBox(height: 12),
          Container(width: 40, height: 1, color: AppColors.border),
          const SizedBox(height: 12),
          Text(p.detail,
              textAlign: TextAlign.center,
              style: AppTheme.heading(
                  fontSize: 12.5,
                  color: AppColors.goldDeep,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 16),
          OutlinedButton(
              onPressed: _scrollToForm, child: const Text('ENQUIRE')),
        ],
      ),
    );
  }

  // 5. FAQ accordion.
  Widget _faqSection() {
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
      child: Column(
        children: [
          Text('Questions', style: AppTheme.script(fontSize: 24)),
          const SizedBox(height: 2),
          Text('CATERING FAQ',
              style:
                  AppTheme.heading(fontSize: 22, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          const Icon(Icons.diamond_outlined, color: AppColors.gold, size: 14),
          const SizedBox(height: 20),
          ..._faq.asMap().entries.map((e) =>
              _FaqItem(q: e.value.$1, a: e.value.$2, initiallyOpen: e.key == 0)),
        ],
      ),
    );
  }
}

class _FaqItem extends StatelessWidget {
  const _FaqItem({required this.q, required this.a, this.initiallyOpen = false});
  final String q;
  final String a;
  final bool initiallyOpen;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppColors.surfaceAlt,
        borderRadius: BorderRadius.circular(AppTheme.radiusCard),
        border: Border.all(color: AppColors.border),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          initiallyExpanded: initiallyOpen,
          iconColor: AppColors.gold,
          collapsedIconColor: AppColors.gold,
          tilePadding: const EdgeInsets.symmetric(horizontal: 16),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          title: Text(q,
              style: AppTheme.heading(
                  fontSize: 14, fontWeight: FontWeight.w600)),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Text(a,
                  style: const TextStyle(
                      color: AppColors.textMuted, fontSize: 13, height: 1.5)),
            ),
          ],
        ),
      ),
    );
  }
}
