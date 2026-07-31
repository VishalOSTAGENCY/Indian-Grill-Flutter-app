import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_colors.dart';
import '../core/constants/app_strings.dart';
import '../core/providers/info_provider.dart';
import '../core/routes/app_routes.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/launcher.dart';

/// The site footer (Lunch Time · brand · address · Open Until · Follow Us ·
/// quick links · copyright). Reused at the bottom of every scrollable page.
class SiteFooter extends StatelessWidget {
  const SiteFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final info = context.watch<InfoProvider>().info;
    final phone = info?.phone ?? '(215)-855-4900';
    final address = info?.addressLine.isNotEmpty == true
        ? info!.addressLine
        : '969 Bethlehem Pike, Montgomeryville PA';
    final hours = info != null && info.hours.isNotEmpty
        ? '${info.hours.first.key}: ${info.hours.first.value}'
        : 'Monday to Sunday: 11:30 AM - 9:30 PM';
    final socials = _socialLinks(info?.socials ?? const {});

    return Container(
      color: AppColors.bgDarker,
      padding: EdgeInsets.fromLTRB(
          24, 32, 24, 24 + MediaQuery.of(context).padding.bottom),
      child: Column(
        children: [
          Text('Lunch Time', style: AppTheme.script(fontSize: 26)),
          const SizedBox(height: 6),
          Text('Various Business Lunch Offer',
              style:
                  AppTheme.heading(fontSize: 14, color: AppColors.textOnDark)),
          const SizedBox(height: 4),
          Text(hours,
              style: TextStyle(
                  color: AppColors.textOnDark.withValues(alpha: 0.7),
                  fontSize: 13)),
          const SizedBox(height: 24),
          const Divider(color: AppColors.borderSoft),
          const SizedBox(height: 24),
          Text(AppStrings.appName,
              style: AppTheme.heading(
                  fontSize: 24,
                  color: AppColors.textOnDark,
                  letterSpacing: 2)),
          Text(AppStrings.tagline, style: AppTheme.script(fontSize: 24)),
          const SizedBox(height: 12),
          Text(address,
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: AppColors.textOnDark.withValues(alpha: 0.75),
                  fontSize: 13)),
          const SizedBox(height: 12),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            children: [
              GestureDetector(
                onTap: () => Launcher.call(phone),
                child: Text(phone,
                    style: const TextStyle(
                        color: AppColors.textOnDark, fontSize: 14)),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                    color: AppColors.gold,
                    borderRadius: BorderRadius.circular(999)),
                child: Text('OPEN UNTIL 9:30 PM',
                    style: AppTheme.heading(
                        fontSize: 11, color: Colors.white, letterSpacing: 0.5)),
              ),
            ],
          ),
          if (socials.isNotEmpty) ...[
            const SizedBox(height: 24),
            Text('FOLLOW US',
                style: AppTheme.heading(
                    fontSize: 12,
                    color: AppColors.textOnDark,
                    letterSpacing: 2)),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (final s in socials) _Social(icon: s.$1, url: s.$2),
              ],
            ),
          ],
          const SizedBox(height: 24),
          const Divider(color: AppColors.borderSoft),
          const SizedBox(height: 16),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 16,
            runSpacing: 8,
            children: [
              _FooterLink('OUR MENU', AppRoutes.menu),
              _FooterLink('ONLINE ORDERING', AppRoutes.menu),
              _FooterLink('BOOK A TABLE', AppRoutes.contact),
            ],
          ),
          const SizedBox(height: 16),
          Text('© ${DateTime.now().year} Indian Grill. All rights reserved.',
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: AppColors.textOnDark.withValues(alpha: 0.5),
                  fontSize: 11)),
        ],
      ),
    );
  }
}

/// Build (icon, url) pairs from the /info socials map, skipping empty URLs.
List<(IconData, String)> _socialLinks(Map<String, String> socials) {
  const icons = {
    'facebook': Icons.facebook,
    'instagram': Icons.camera_alt_outlined,
    'twitter': Icons.alternate_email,
    'tripadvisor': Icons.travel_explore,
    'youtube': Icons.play_circle_outline,
  };
  final out = <(IconData, String)>[];
  socials.forEach((k, v) {
    if (v.trim().isEmpty || v.trim() == '#') return;
    out.add((icons[k.toLowerCase()] ?? Icons.public, v.trim()));
  });
  return out;
}

class _Social extends StatelessWidget {
  const _Social({required this.icon, required this.url});
  final IconData icon;
  final String url;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Launcher.web(url),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 6),
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.gold),
        ),
        child: Icon(icon, color: AppColors.gold, size: 18),
      ),
    );
  }
}

class _FooterLink extends StatelessWidget {
  const _FooterLink(this.label, this.route);
  final String label;
  final String route;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.of(context).pushNamed(route),
      child: Text(label,
          style: AppTheme.heading(
              fontSize: 11, color: AppColors.gold, letterSpacing: 1)),
    );
  }
}
