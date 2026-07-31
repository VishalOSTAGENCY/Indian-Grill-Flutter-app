import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_colors.dart';
import '../core/providers/cart_provider.dart';
import '../core/routes/app_routes.dart';
import '../core/theme/app_theme.dart';

/// Shared site header shown on every page: hamburger (opens the drawer) +
/// "INDIAN GRILL" wordmark + account icon + cart icon with badge.
///
/// Pages that are pushed onto a flow (cart, checkout, product, etc.) can pass
/// [showBack] to swap the hamburger for a back arrow while keeping the
/// wordmark / account / cart identity.
class AppHeader extends StatelessWidget implements PreferredSizeWidget {
  const AppHeader({super.key, this.showBack = false});

  final bool showBack;

  @override
  Size get preferredSize => const Size.fromHeight(58);

  @override
  Widget build(BuildContext context) {
    final cartCount = context.watch<CartProvider>().itemCount;
    // Show a back arrow on any pushed screen (or when explicitly requested);
    // shell tabs are the root route (canPop == false) and keep the hamburger.
    final showBackArrow = showBack || Navigator.of(context).canPop();

    return AppBar(
      backgroundColor: AppColors.bgDark,
      elevation: 0,
      automaticallyImplyLeading: false,
      titleSpacing: 0,
      leadingWidth: 64,
      leading: Padding(
        padding: const EdgeInsets.only(left: 12),
        child: Center(
          child: showBackArrow
              ? IconButton(
                  icon: const Icon(Icons.arrow_back, color: AppColors.gold),
                  onPressed: () => Navigator.of(context).maybePop(),
                )
              : Builder(
                  builder: (context) => InkWell(
                    onTap: () => Scaffold.of(context).openDrawer(),
                    borderRadius: BorderRadius.circular(6),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.bgSoft,
                        border: Border.all(color: AppColors.gold),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Icon(Icons.menu,
                          color: AppColors.gold, size: 20),
                    ),
                  ),
                ),
        ),
      ),
      title: Text('INDIAN GRILL',
          style: AppTheme.heading(
              fontSize: 17, color: AppColors.gold, letterSpacing: 2)),
      actions: [
        IconButton(
          icon: const Icon(Icons.person_outline, color: AppColors.gold),
          tooltip: 'Account',
          onPressed: () => Navigator.of(context).pushNamed(AppRoutes.profile),
        ),
        IconButton(
          icon: Stack(
            clipBehavior: Clip.none,
            children: [
              const Icon(Icons.shopping_bag_outlined, color: AppColors.gold),
              if (cartCount > 0)
                Positioned(
                  right: -6,
                  top: -6,
                  child: Container(
                    padding: const EdgeInsets.all(3),
                    constraints:
                        const BoxConstraints(minWidth: 16, minHeight: 16),
                    decoration: const BoxDecoration(
                        color: AppColors.gold, shape: BoxShape.circle),
                    child: Text(cartCount > 99 ? '99+' : '$cartCount',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.w700)),
                  ),
                ),
            ],
          ),
          tooltip: 'Cart',
          onPressed: () => Navigator.of(context).pushNamed(AppRoutes.cart),
        ),
        const SizedBox(width: 4),
      ],
    );
  }
}
