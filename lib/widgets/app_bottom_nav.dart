import 'package:flutter/material.dart';

import '../core/routes/app_routes.dart';

/// Shared bottom navigation bar.
///
/// * Inside [MainShell], pass [onTap] to switch the IndexedStack tab.
/// * On any other (pushed) page, omit [onTap]: tapping a tab returns to the
///   shell at that tab via the home route, so the bar behaves consistently
///   everywhere it appears.
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({super.key, required this.currentIndex, this.onTap});

  final int currentIndex;
  final ValueChanged<int>? onTap;

  static const items = [
    BottomNavigationBarItem(
      icon: Icon(Icons.home_outlined),
      activeIcon: Icon(Icons.home),
      label: 'Home',
    ),
    BottomNavigationBarItem(
      icon: Icon(Icons.restaurant_menu_outlined),
      activeIcon: Icon(Icons.restaurant_menu),
      label: 'Order Online',
    ),
    BottomNavigationBarItem(
      icon: Icon(Icons.cake_outlined),
      activeIcon: Icon(Icons.cake),
      label: 'Our Cakes',
    ),
    BottomNavigationBarItem(
      icon: Icon(Icons.photo_library_outlined),
      activeIcon: Icon(Icons.photo_library),
      label: 'Gallery',
    ),
    BottomNavigationBarItem(
      icon: Icon(Icons.more_horiz),
      activeIcon: Icon(Icons.more_horiz),
      label: 'More',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: currentIndex,
      onTap: onTap ??
          (i) => Navigator.of(context).pushNamedAndRemoveUntil(
                AppRoutes.home,
                (route) => false,
                arguments: i,
              ),
      items: items,
    );
  }
}
