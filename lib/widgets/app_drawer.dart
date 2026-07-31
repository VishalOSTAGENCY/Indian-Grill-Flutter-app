import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_colors.dart';
import '../core/providers/cart_provider.dart';
import '../core/providers/info_provider.dart';
import '../core/routes/app_routes.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/launcher.dart';

/// Left navigation drawer — a faithful reproduction of the website's mobile menu:
/// close + cart header, flame logo, home icon, expandable nav, contact footer.
class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final info = context.watch<InfoProvider>().info;
    final cartCount = context.watch<CartProvider>().itemCount;
    final phone = info?.phone ?? '215-855-4900';
    final address = (info?.addressLine.isNotEmpty == true)
        ? info!.addressLine
        : '969 Bethlehem Pike, Montgomeryville PA';

    return Drawer(
      width: 320,
      backgroundColor: AppColors.bgDark,
      shape: const RoundedRectangleBorder(),
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.bgDark, AppColors.bgDarker],
          ),
        ),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            children: [
              // ---- Top row: close + cart ----
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _SquareButton(
                    icon: Icons.close,
                    onTap: () => Navigator.of(context).pop(),
                  ),
                  _SquareButton(
                    icon: Icons.shopping_bag_outlined,
                    badge: cartCount,
                    onTap: () {
                      Navigator.of(context).pop();
                      Navigator.of(context).pushNamed(AppRoutes.cart);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // ---- Logo ----
              Column(
                children: [
                  const Icon(Icons.local_fire_department,
                      color: AppColors.textOnDark, size: 34),
                  const SizedBox(height: 6),
                  Text('Indian Grill',
                      style: AppTheme.heading(
                          fontSize: 22, color: AppColors.textOnDark)),
                  const SizedBox(height: 2),
                  Text('BANQUET & CAKES',
                      style: TextStyle(
                          color: AppColors.gold.withValues(alpha: 0.9),
                          fontSize: 9,
                          letterSpacing: 3)),
                ],
              ),
              const SizedBox(height: 28),

              // ---- Home icon ----
              InkWell(
                onTap: () {
                  Navigator.of(context).pop(); // close the drawer
                  Navigator.of(context).pushNamedAndRemoveUntil(
                    AppRoutes.home,
                    (route) => false,
                  );
                },
                child: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 6),
                  child: Icon(Icons.home, color: AppColors.textOnDark, size: 26),
                ),
              ),
              const SizedBox(height: 8),

              // ---- Navigation ----
              _DrawerItem(
                label: 'ORDER ONLINE',
                onTap: () => _go(context, AppRoutes.menu),
              ),
              _DrawerItem(
                label: 'CATERING ENQUIRY',
                onTap: () => _go(context, AppRoutes.catering),
              ),
              _DrawerExpandable(
                label: 'BANQUET',
                children: [
                  _SubItem('BANQUET',
                      () => _go(context, AppRoutes.banquet)),
                  _SubItem('BANQUET MENU',
                      () => _go(context, AppRoutes.banquetMenu)),
                ],
              ),
              _DrawerItem(
                label: 'GALLERY',
                onTap: () => _go(context, AppRoutes.gallery),
              ),
              _DrawerExpandable(
                label: 'CONTACT US',
                initiallyExpanded: true,
                children: [
                  _SubItem('CONTACT US', () => _go(context, AppRoutes.contact)),
                  _SubItem('ABOUT US', () => _go(context, AppRoutes.about)),
                  _SubItem('CAREER', () => _go(context, AppRoutes.careers)),
                ],
              ),
              _DrawerItem(
                label: 'OUR CAKES',
                onTap: () => _openCakes(context),
              ),

              const SizedBox(height: 24),
              const Divider(color: AppColors.borderSoft),
              const SizedBox(height: 16),

              // ---- Footer ----
              Text('OPEN UNTIL 21:30',
                  style: AppTheme.heading(
                      fontSize: 12, color: AppColors.gold, letterSpacing: 1)),
              const SizedBox(height: 10),
              Text(address,
                  style: TextStyle(
                      color: AppColors.textOnDark.withValues(alpha: 0.7),
                      fontSize: 12,
                      height: 1.4)),
              const SizedBox(height: 10),
              GestureDetector(
                onTap: () => Launcher.call(phone),
                child: Text(phone,
                    style: AppTheme.heading(
                        fontSize: 15, color: AppColors.textOnDark)),
              ),
              if (_socialLinks(info?.socials ?? const {}).isNotEmpty) ...[
                const SizedBox(height: 16),
                Row(
                  children: [
                    for (final s in _socialLinks(info?.socials ?? const {}))
                      Padding(
                        padding: const EdgeInsets.only(right: 10),
                        child: _SocialSquare(s.$1, s.$2),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _go(BuildContext context, String route) {
    Navigator.of(context).pop();
    Navigator.of(context).pushNamed(route);
  }

  void _openCakes(BuildContext context) {
    // Open the shell's dedicated "Our Cakes" tab (index 2), which uses a
    // cakes-scoped MenuProvider — the app-wide provider hides cake categories.
    Navigator.of(context).pop();
    Navigator.of(context)
        .pushNamedAndRemoveUntil(AppRoutes.home, (r) => false, arguments: 2);
  }
}

/// Gold-bordered square button (close / cart) from the header row.
class _SquareButton extends StatelessWidget {
  const _SquareButton({required this.icon, required this.onTap, this.badge = 0});
  final IconData icon;
  final VoidCallback onTap;
  final int badge;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.bgSoft,
              border: Border.all(color: AppColors.gold),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(icon, color: AppColors.gold, size: 20),
          ),
          if (badge > 0)
            Positioned(
              right: -6,
              top: -6,
              child: Container(
                padding: const EdgeInsets.all(4),
                constraints:
                    const BoxConstraints(minWidth: 18, minHeight: 18),
                decoration: const BoxDecoration(
                    color: AppColors.gold, shape: BoxShape.circle),
                child: Text(badge > 99 ? '99+' : '$badge',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w700)),
              ),
            ),
        ],
      ),
    );
  }
}

/// A top-level (non-expandable) menu row.
class _DrawerItem extends StatelessWidget {
  const _DrawerItem({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Text(label,
            style: AppTheme.heading(
                fontSize: 14,
                color: AppColors.textOnDark,
                fontWeight: FontWeight.w600,
                letterSpacing: 1)),
      ),
    );
  }
}

class _SubItem {
  _SubItem(this.label, this.onTap);
  final String label;
  final VoidCallback onTap;
}

/// Expandable menu row with a gold underline when open and dash-prefixed
/// sub-items, matching the website's accordion sub-menus.
class _DrawerExpandable extends StatefulWidget {
  const _DrawerExpandable({
    required this.label,
    required this.children,
    this.initiallyExpanded = false,
  });
  final String label;
  final List<_SubItem> children;
  final bool initiallyExpanded;

  @override
  State<_DrawerExpandable> createState() => _DrawerExpandableState();
}

class _DrawerExpandableState extends State<_DrawerExpandable> {
  late bool _open = widget.initiallyExpanded;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: () => setState(() => _open = !_open),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.label,
                    style: AppTheme.heading(
                        fontSize: 14,
                        color: AppColors.textOnDark,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1)),
                if (_open) ...[
                  const SizedBox(height: 8),
                  Container(width: 34, height: 2, color: AppColors.gold),
                ],
              ],
            ),
          ),
        ),
        if (_open)
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: widget.children.map((s) {
                return InkWell(
                  onTap: s.onTap,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    child: Row(
                      children: [
                        Container(
                            width: 16, height: 1, color: AppColors.gold),
                        const SizedBox(width: 12),
                        Text(s.label,
                            style: TextStyle(
                                color: AppColors.textOnDark
                                    .withValues(alpha: 0.65),
                                fontSize: 12,
                                letterSpacing: 1)),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
      ],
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

class _SocialSquare extends StatelessWidget {
  const _SocialSquare(this.icon, this.url);
  final IconData icon;
  final String url;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => Launcher.web(url),
      borderRadius: BorderRadius.circular(6),
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: AppColors.bgSoft,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: AppColors.borderSoft),
        ),
        child: Icon(icon, color: AppColors.gold, size: 18),
      ),
    );
  }
}
