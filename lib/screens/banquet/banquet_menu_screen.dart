import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/config/app_config.dart';
import '../../core/constants/app_colors.dart';
import '../../core/repository/content_repository.dart';
import '../../core/routes/app_routes.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/app_bottom_nav.dart';
import '../../widgets/app_drawer.dart';
import '../../widgets/app_header.dart';
import '../../widgets/app_network_image.dart';
import '../../widgets/site_footer.dart';

/// Native reproduction of the website's Banquet Menu page
/// (`template-banquet-menu.php`): gallery strip, intro, numbered menu spreads,
/// CTA.
class BanquetMenuScreen extends StatefulWidget {
  const BanquetMenuScreen({super.key});

  @override
  State<BanquetMenuScreen> createState() => _BanquetMenuScreenState();
}

class _BanquetMenuScreenState extends State<BanquetMenuScreen> {
  List<String> _gallery = const [];

  static const _sections = [
    (
      roman: 'I',
      eyebrow: 'To Begin',
      title: 'Veg Appetizers',
      items: [
        'Vegetable Samosa', 'Vegetable Pakora', 'Paneer Tikka',
        'Hara Bhara Kabab', 'Aloo Tikki', 'Vegetable Manchurian',
        'Onion Bhaji', 'Mixed Vegetable Pakora',
      ],
    ),
    (
      roman: 'II',
      eyebrow: 'From the Tandoor',
      title: 'Non Veg Appetizers',
      items: [
        'Chicken Tikka', 'Chicken Seekh Kabab', 'Chicken Malai Kabab',
        'Tandoori Chicken', 'Chicken Manchurian', 'Chilli Chicken',
        'Assorted Kabab', 'Fish Tikka', 'Shrimp Pakora', 'Fish Pakora',
      ],
    ),
    (
      roman: 'III',
      eyebrow: 'House Specialties',
      title: 'Veg Entree',
      items: [
        'Paneer Butter Masala', 'Palak Paneer', 'Shahi Paneer',
        'Kadhai Paneer', 'Mattar Paneer', 'Mixed Vegetable Curry',
        'Dal Makhani', 'Chana Masala', 'Aloo Gobi', 'Bhindi Masala',
      ],
    ),
    (
      roman: 'IV',
      eyebrow: 'Slow-Cooked Curries',
      title: 'Non Veg Entree',
      items: [
        'Butter Chicken', 'Chicken Tikka Masala', 'Chicken Curry',
        'Lamb Curry', 'Lamb Vindaloo', 'Lamb Korma', 'Goat Curry',
        'Fish Curry', 'Shrimp Curry', 'Karahi Chicken',
      ],
    ),
    (
      roman: 'V',
      eyebrow: 'Sweet Endings',
      title: 'Desserts',
      items: [
        'Gulab Jamun', 'Rasmalai', 'Kheer', 'Gajar ka Halwa',
        'Kulfi', 'Jalebi', 'Mango Lassi', 'Falooda',
      ],
    ),
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final data = await context.read<ContentRepository>().banquet();
      if (mounted) setState(() => _gallery = data.menuGallery);
    } catch (_) {
      // Gallery strip is optional.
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
          const _Hero(),
          if (_gallery.isNotEmpty) _galleryStrip(),
          _intro(),
          ..._sections.asMap().entries.map(
              (e) => _spread(e.value, alt: e.key.isOdd)),
          _cta(context),
          const SiteFooter(),
        ],
      ),
    );
  }

  Widget _galleryStrip() {
    return SizedBox(
      height: 130,
      child: Row(
        children: [
          for (final url in _gallery.take(4))
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(1),
                child: AppNetworkImage(url: url, fit: BoxFit.cover),
              ),
            ),
        ],
      ),
    );
  }

  Widget _intro() {
    return Container(
      width: double.infinity,
      color: AppColors.surface,
      padding: const EdgeInsets.fromLTRB(28, 40, 28, 8),
      child: Column(
        children: [
          Text('Curated Selections', style: AppTheme.script(fontSize: 26)),
          const SizedBox(height: 2),
          Text('OUR BANQUET MENU',
              textAlign: TextAlign.center,
              style:
                  AppTheme.heading(fontSize: 22, fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          Container(width: 56, height: 2, color: AppColors.gold),
          const SizedBox(height: 16),
          Text(
            'A flexible banquet menu, plated by our chefs and tuned to your '
            'event. Pick a few items from each section — vegetarian, non-veg, '
            'dessert — and we will build a balanced spread for your guests.',
            textAlign: TextAlign.center,
            style: const TextStyle(
                color: AppColors.textMuted, height: 1.6, fontSize: 14),
          ),
          const SizedBox(height: 14),
          const Icon(Icons.diamond_outlined, color: AppColors.gold, size: 16),
        ],
      ),
    );
  }

  Widget _spread(
      ({String roman, String eyebrow, String title, List<String> items}) s,
      {required bool alt}) {
    return Container(
      width: double.infinity,
      color: alt ? AppColors.surfaceAlt : AppColors.surface,
      padding: const EdgeInsets.symmetric(vertical: 34, horizontal: 24),
      child: Column(
        children: [
          Container(
            width: 46,
            height: 46,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.gold.withValues(alpha: 0.12),
              border: Border.all(color: AppColors.gold),
            ),
            child: Text(s.roman,
                style: AppTheme.heading(
                    fontSize: 16,
                    color: AppColors.goldDeep,
                    fontWeight: FontWeight.w700)),
          ),
          const SizedBox(height: 12),
          Text(s.eyebrow, style: AppTheme.script(fontSize: 22)),
          const SizedBox(height: 2),
          Text(s.title.toUpperCase(),
              textAlign: TextAlign.center,
              style:
                  AppTheme.heading(fontSize: 20, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Container(width: 48, height: 2, color: AppColors.gold),
          const SizedBox(height: 18),
          ...s.items.map((item) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 7),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const Icon(Icons.circle, color: AppColors.gold, size: 6),
                    const SizedBox(width: 10),
                    Flexible(
                      child: Text(item,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              color: AppColors.text,
                              fontSize: 14.5,
                              height: 1.4)),
                    ),
                  ],
                ),
              )),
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
          Text('Plan your event', style: AppTheme.script(fontSize: 26)),
          const SizedBox(height: 4),
          Text('CUSTOMIZE YOUR BANQUET MENU',
              textAlign: TextAlign.center,
              style: AppTheme.heading(
                  fontSize: 20,
                  color: AppColors.textOnDark,
                  fontWeight: FontWeight.w700)),
          const SizedBox(height: 14),
          Text(
            'Tell us your guest count, dietary preferences and event date — '
            'we will tailor a menu and quote within one business day.',
            textAlign: TextAlign.center,
            style: TextStyle(
                color: AppColors.textOnDark.withValues(alpha: 0.85),
                height: 1.6,
                fontSize: 14),
          ),
          const SizedBox(height: 22),
          ElevatedButton(
            onPressed: () =>
                Navigator.of(context).pushNamed(AppRoutes.catering),
            child: const Text('SEND ENQUIRY'),
          ),
        ],
      ),
    );
  }
}

/// Hero banner with a bordered "BANQUET MENU" title box over a food image.
class _Hero extends StatelessWidget {
  const _Hero();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 200,
      child: Stack(
        fit: StackFit.expand,
        children: [
          AppNetworkImage(
            url: '${AppConfig.siteBase}/cristiano-assets/hero-indian-thali.jpg',
            fit: BoxFit.cover,
          ),
          DecoratedBox(
            decoration: BoxDecoration(
                color: AppColors.bgDark.withValues(alpha: 0.5)),
          ),
          Center(
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 30, vertical: 18),
              decoration: BoxDecoration(
                color: AppColors.bgDark.withValues(alpha: 0.6),
                border: Border.all(color: AppColors.gold),
              ),
              child: Text('BANQUET MENU',
                  style: AppTheme.heading(
                      fontSize: 20,
                      color: AppColors.textOnDark,
                      letterSpacing: 2,
                      fontWeight: FontWeight.w700)),
            ),
          ),
        ],
      ),
    );
  }
}
