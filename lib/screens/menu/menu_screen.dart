import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/models/category.dart';
import '../../core/providers/menu_provider.dart';
import '../../core/providers/view_state.dart';
import '../../core/routes/app_routes.dart';
import '../../widgets/app_drawer.dart';
import '../../widgets/app_header.dart';
import '../../widgets/product_card.dart';
import '../../widgets/state_views.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key, this.categorySlug});

  /// When set, the screen shows only that category's products (no category
  /// tabs, no search) — used by the "Our Cakes" tab.
  final String? categorySlug;

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  final _scrollController = ScrollController();
  final _searchController = TextEditingController();
  Timer? _debounce;

  bool get _scoped => widget.categorySlug != null;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final menu = context.read<MenuProvider>();
      await menu.loadCategories();
      if (!mounted || widget.categorySlug == null) return;
      for (final c in menu.categories) {
        if (c.slug == widget.categorySlug) {
          menu.selectCategory(c);
          break;
        }
      }
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 400) {
      context.read<MenuProvider>().loadMore();
    }
  }

  /// Live search: debounced so it fires ~300ms after the user stops typing
  /// (avoids an API call on every keystroke).
  void _onSearchChanged(String term) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () => _runSearch(term));
  }

  /// Immediate search (keyboard "search" action / Enter).
  void _onSearchSubmitted(String term) {
    _debounce?.cancel();
    _runSearch(term);
  }

  void _runSearch(String term) {
    if (!mounted) return;
    final menu = context.read<MenuProvider>();
    if (term.trim().isEmpty) {
      _restoreCategoryView(menu);
    } else {
      menu.search(term);
    }
  }

  void _clearSearch() {
    _debounce?.cancel();
    _searchController.clear();
    FocusScope.of(context).unfocus();
    _restoreCategoryView(context.read<MenuProvider>());
  }

  /// Return from a search back to the browsing (category) view.
  void _restoreCategoryView(MenuProvider menu) {
    if (menu.selectedCategory != null) {
      menu.selectCategory(menu.selectedCategory!);
    } else if (menu.categories.isNotEmpty) {
      menu.selectCategory(menu.categories.first);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceAlt,
      appBar: const AppHeader(),
      drawer: const AppDrawer(),
      body: Consumer<MenuProvider>(
        builder: (context, menu, _) {
          return Column(
            children: [
              if (!_scoped) ...[
                _SearchBar(
                  controller: _searchController,
                  onChanged: _onSearchChanged,
                  onSubmitted: _onSearchSubmitted,
                  onClear: _clearSearch,
                ),
                _CategoryBar(menu: menu),
              ],
              Expanded(
                  child: _ProductGrid(
                      menu: menu, controller: _scrollController)),
            ],
          );
        },
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar({
    required this.controller,
    required this.onChanged,
    required this.onSubmitted,
    required this.onClear,
  });
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onClear;

  OutlineInputBorder _border(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(30),
        borderSide: BorderSide(color: color, width: width),
      );

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.bgDark,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      // Rebuilds only the field when the text changes, to toggle the clear (×).
      child: ValueListenableBuilder<TextEditingValue>(
        valueListenable: controller,
        builder: (context, value, _) {
          final hasText = value.text.isNotEmpty;
          return Material(
            elevation: 3,
            shadowColor: Colors.black.withValues(alpha: 0.35),
            borderRadius: BorderRadius.circular(30),
            child: TextField(
              controller: controller,
              textInputAction: TextInputAction.search,
              onChanged: onChanged,
              onSubmitted: onSubmitted,
              style: const TextStyle(color: AppColors.text, fontSize: 15),
              cursorColor: AppColors.gold,
              decoration: InputDecoration(
                isDense: true,
                filled: true,
                fillColor: Colors.white,
                hintText: 'Search dishes…',
                hintStyle: const TextStyle(color: AppColors.textMuted),
                prefixIcon: const Icon(Icons.search, color: AppColors.goldDeep),
                suffixIcon: hasText
                    ? IconButton(
                        icon: const Icon(Icons.close,
                            color: AppColors.textMuted, size: 20),
                        splashRadius: 18,
                        tooltip: 'Clear',
                        onPressed: onClear,
                      )
                    : null,
                contentPadding:
                    const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
                border: _border(Colors.transparent),
                enabledBorder: _border(Colors.transparent),
                focusedBorder: _border(AppColors.gold, 1.5),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _CategoryBar extends StatefulWidget {
  const _CategoryBar({required this.menu});
  final MenuProvider menu;

  @override
  State<_CategoryBar> createState() => _CategoryBarState();
}

class _CategoryBarState extends State<_CategoryBar> {
  final GlobalKey _selectedKey = GlobalKey();
  int? _lastScrolledId;

  @override
  Widget build(BuildContext context) {
    final menu = widget.menu;
    if (menu.categoryStatus.isLoading && menu.categories.isEmpty) {
      return const SizedBox(
        height: 52,
        child: Center(
          child: SizedBox(
            width: 20,
            height: 20,
            child:
                CircularProgressIndicator(strokeWidth: 2, color: AppColors.gold),
          ),
        ),
      );
    }
    if (menu.categories.isEmpty) return const SizedBox.shrink();

    // Keep the active chip on screen — scroll it into view when it changes
    // (e.g. opening the menu pre-filtered to "Main Course" from the home rail).
    final sel = menu.selectedCategory;
    if (sel != null && sel.id != _lastScrolledId) {
      _lastScrolledId = sel.id;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final ctx = _selectedKey.currentContext;
        if (ctx != null) {
          Scrollable.ensureVisible(
            ctx,
            alignment: 0.5, // center the active chip
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeInOut,
          );
        }
      });
    }

    return Container(
      height: 52,
      color: AppColors.bgDark,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          children: [
            for (var i = 0; i < menu.categories.length; i++)
              Padding(
                padding: EdgeInsets.only(left: i == 0 ? 0 : 8),
                child: _chip(menu, menu.categories[i]),
              ),
          ],
        ),
      ),
    );
  }

  Widget _chip(MenuProvider menu, Category c) {
    final selected = menu.selectedCategory?.id == c.id;
    return ChoiceChip(
      key: selected ? _selectedKey : null,
      label: Text(c.name),
      selected: selected,
      onSelected: (_) => menu.selectCategory(c),
      backgroundColor: AppColors.bgSoft,
      selectedColor: AppColors.gold,
      labelStyle: TextStyle(
        color: selected ? Colors.white : AppColors.textOnDark,
        fontWeight: FontWeight.w600,
        fontSize: 13,
      ),
      shape: const StadiumBorder(),
      side: BorderSide.none,
    );
  }
}

class _ProductGrid extends StatelessWidget {
  const _ProductGrid({required this.menu, required this.controller});
  final MenuProvider menu;
  final ScrollController controller;

  @override
  Widget build(BuildContext context) {
    if (menu.productStatus.isLoading && menu.products.isEmpty) {
      return const LoadingView();
    }
    if (menu.productStatus.isError && menu.products.isEmpty) {
      return ErrorView(
        message: menu.productError ?? AppStrings.genericError,
        onRetry: menu.refresh,
      );
    }
    if (menu.products.isEmpty) {
      final term = menu.searchTerm;
      if (term != null) {
        return EmptyView(
          message: 'No dishes match "$term".',
          icon: Icons.search_off,
        );
      }
      return const EmptyView(
        message: AppStrings.emptyMenu,
        icon: Icons.no_meals,
      );
    }

    return RefreshIndicator(
      color: AppColors.gold,
      onRefresh: menu.refresh,
      child: GridView.builder(
        controller: controller,
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          childAspectRatio: 0.52,
        ),
        itemCount: menu.products.length + (menu.hasMore ? 2 : 0),
        itemBuilder: (context, i) {
          if (i >= menu.products.length) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(8),
                child: CircularProgressIndicator(
                    strokeWidth: 2, color: AppColors.gold),
              ),
            );
          }
          final p = menu.products[i];
          return ProductCard(
            product: p,
            onTap: () => Navigator.of(context)
                .pushNamed(AppRoutes.productDetail, arguments: p),
          );
        },
      ),
    );
  }
}
