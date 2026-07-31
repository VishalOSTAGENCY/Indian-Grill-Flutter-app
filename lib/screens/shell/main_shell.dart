import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/providers/menu_provider.dart';
import '../../core/repository/catalog_repository.dart';
import '../../widgets/app_bottom_nav.dart';
import '../gallery/gallery_screen.dart';
import '../home/home_screen.dart';
import '../menu/menu_screen.dart';
import '../more/more_screen.dart';

/// Bottom-tab shell hosting the five primary destinations. Uses an IndexedStack
/// so each tab keeps its state when switching.
class MainShell extends StatefulWidget {
  const MainShell({super.key, this.initialIndex = 0});

  final int initialIndex;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  late int _index = widget.initialIndex;

  late final List<Widget> _tabs = [
    const HomeScreen(),
    // Order Online — full menu, uses the app-wide MenuProvider.
    const MenuScreen(),
    // Our Cakes — scoped MenuProvider so it doesn't fight the Order Online tab.
    ChangeNotifierProvider<MenuProvider>(
      create: (ctx) => MenuProvider(ctx.read<CatalogRepository>()),
      child: const MenuScreen(categorySlug: 'cakes'),
    ),
    const GalleryScreen(),
    const MoreScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // On a non-Home tab, the hardware back button returns to Home instead
      // of exiting the app. On Home, back exits as normal.
      canPop: _index == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        setState(() => _index = 0);
      },
      child: Scaffold(
        body: IndexedStack(index: _index, children: _tabs),
        bottomNavigationBar: AppBottomNav(
          currentIndex: _index,
          onTap: (i) => setState(() => _index = i),
        ),
      ),
    );
  }
}
