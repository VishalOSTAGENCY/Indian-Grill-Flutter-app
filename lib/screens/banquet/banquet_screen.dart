import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/repository/content_repository.dart';
import '../../core/routes/app_routes.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/app_bottom_nav.dart';
import '../../widgets/app_drawer.dart';
import '../../widgets/app_header.dart';
import '../../widgets/app_network_image.dart';
import '../../widgets/intro_band.dart';
import '../../widgets/site_footer.dart';

/// Native reproduction of the website's Banquet page (`template-banquet.php`):
/// hero, intro, features, gallery, capacities, CTA.
class BanquetScreen extends StatefulWidget {
  const BanquetScreen({super.key});

  @override
  State<BanquetScreen> createState() => _BanquetScreenState();
}

class _BanquetScreenState extends State<BanquetScreen> {
  List<String> _gallery = const [];

  static const _features = [
    (
      icon: Icons.groups_outlined,
      title: 'Flexible Capacity',
      text: 'From intimate gatherings of 20 to grand weddings of 500+ — '
          'the hall scales to your guest list.',
    ),
    (
      icon: Icons.restaurant_menu,
      title: 'Custom Catering',
      text: 'A menu tuned to your event — vegetarian, non-veg, regional '
          'thalis or live counters, all from our own kitchen.',
    ),
    (
      icon: Icons.music_note_outlined,
      title: 'AV & Lighting',
      text: 'Professional sound, stage lighting and a dedicated tech team '
          'so the speeches and music land just right.',
    ),
    (
      icon: Icons.auto_awesome_outlined,
      title: 'In-House Décor',
      text: 'Drapery, florals, mandap, stage and entrance setups handled '
          'by partners we work with every weekend.',
    ),
  ];

  static const _caps = [
    (name: 'Intimate', num: '20 – 50', text: 'Birthdays, small reunions, private lunches.'),
    (name: 'Standard', num: '50 – 150', text: 'Engagements, corporate evenings, receptions.'),
    (name: 'Grand', num: '150 – 300', text: 'Weddings, sangeets, large family gatherings.'),
    (name: 'Full Hall', num: '300 – 500+', text: 'Large weddings, conventions, community events.'),
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final data = await context.read<ContentRepository>().banquet();
      if (mounted) setState(() => _gallery = data.gallery);
    } catch (_) {
      // Gallery is best-effort; the rest of the page renders regardless.
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: const AppHeader(),
      drawer: const AppDrawer(),
      bottomNavigationBar: const AppBottomNav(currentIndex: 4),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          _intro(),
          _featuresSection(),
          if (_gallery.isNotEmpty) _gallerySection(),
          _capacities(),
          _cta(context),
          const SiteFooter(),
        ],
      ),
    );
  }

  Widget _sectionHead(String eyebrow, String title,
      {Color color = AppColors.text}) {
    return Column(
      children: [
        Text(eyebrow, style: AppTheme.script(fontSize: 24)),
        const SizedBox(height: 2),
        Text(title.toUpperCase(),
            textAlign: TextAlign.center,
            style:
                AppTheme.heading(fontSize: 21, color: color, fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        const Icon(Icons.diamond_outlined, color: AppColors.gold, size: 14),
      ],
    );
  }

  // Compact themed page-heading band (shared with Contact / Careers / Catering).
  Widget _intro() => const IntroBand(
        eyebrow: 'Celebrate with Us',
        title: 'Banquets',
        text: 'A hall for every occasion — from intimate gatherings to grand '
            'weddings, sangeets and corporate evenings, with world-class event '
            'planning and elegant interiors.',
      );

  Widget _featuresSection() {
    return Container(
      color: AppColors.surfaceAlt,
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
      child: Column(
        children: [
          _sectionHead('Why Indian Grill', 'Everything Under One Roof'),
          const SizedBox(height: 24),
          ..._features.map(_featureCard),
        ],
      ),
    );
  }

  Widget _featureCard(({IconData icon, String title, String text}) f) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppTheme.radiusCard),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.gold.withValues(alpha: 0.12),
              border: Border.all(color: AppColors.gold),
            ),
            child: Icon(f.icon, color: AppColors.goldDeep, size: 28),
          ),
          const SizedBox(height: 14),
          Text(f.title.toUpperCase(),
              textAlign: TextAlign.center,
              style:
                  AppTheme.heading(fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text(f.text,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  color: AppColors.textMuted, fontSize: 13.5, height: 1.55)),
        ],
      ),
    );
  }

  Widget _gallerySection() {
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
      child: Column(
        children: [
          _sectionHead('Inside the Hall', 'A Glimpse of Our Banquets'),
          const SizedBox(height: 22),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 1.15,
            ),
            itemCount: _gallery.length,
            itemBuilder: (context, i) => AppNetworkImage(
              url: _gallery[i],
              borderRadius: BorderRadius.circular(AppTheme.radiusCard),
            ),
          ),
        ],
      ),
    );
  }

  Widget _capacities() {
    return Container(
      color: AppColors.surfaceAlt,
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
      child: Column(
        children: [
          _sectionHead('Seating Formats', 'Capacities at a Glance'),
          const SizedBox(height: 24),
          ..._caps.map(_capacityCard),
        ],
      ),
    );
  }

  Widget _capacityCard(({String name, String num, String text}) c) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppTheme.radiusCard),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Text(c.name.toUpperCase(),
              style: AppTheme.heading(
                  fontSize: 13,
                  color: AppColors.goldDeep,
                  letterSpacing: 1.5,
                  fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Text(c.num,
              style: AppTheme.heading(
                  fontSize: 30, fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Text(c.text,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textMuted, fontSize: 13)),
        ],
      ),
    );
  }

  Widget _cta(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppColors.bgDark,
      padding: const EdgeInsets.symmetric(vertical: 44, horizontal: 28),
      child: Column(
        children: [
          Text('Ready to plan?', style: AppTheme.script(fontSize: 26)),
          const SizedBox(height: 4),
          Text('CHECK BANQUET AVAILABILITY',
              textAlign: TextAlign.center,
              style: AppTheme.heading(
                  fontSize: 21,
                  color: AppColors.textOnDark,
                  fontWeight: FontWeight.w700)),
          const SizedBox(height: 14),
          Text(
            'Tell us your date, guest count and the feel you want — our team '
            'will respond within one business day.',
            textAlign: TextAlign.center,
            style: TextStyle(
                color: AppColors.textOnDark.withValues(alpha: 0.85),
                height: 1.6,
                fontSize: 14),
          ),
          const SizedBox(height: 22),
          ElevatedButton(
            onPressed: () => Navigator.of(context)
                .pushNamed(AppRoutes.banquetAvailability),
            child: const Text('CHECK AVAILABILITY'),
          ),
        ],
      ),
    );
  }
}

