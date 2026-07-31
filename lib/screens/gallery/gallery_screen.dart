import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/models/gallery_item.dart';
import '../../core/providers/gallery_provider.dart';
import '../../core/providers/view_state.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/app_drawer.dart';
import '../../widgets/app_header.dart';
import '../../widgets/app_network_image.dart';
import '../../widgets/state_views.dart';

class GalleryScreen extends StatefulWidget {
  const GalleryScreen({super.key});

  @override
  State<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends State<GalleryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
        (_) => context.read<GalleryProvider>().load());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceAlt,
      appBar: const AppHeader(),
      drawer: const AppDrawer(),
      body: Consumer<GalleryProvider>(
        builder: (context, provider, _) {
          if (provider.status.isLoading && provider.data == null) {
            return const LoadingView();
          }
          if (provider.status.isError && provider.data == null) {
            return ErrorView(
              message: provider.error ?? AppStrings.genericError,
              onRetry: () => provider.load(refresh: true),
            );
          }
          final data = provider.data;
          if (data == null) {
            return const EmptyView(
                message: AppStrings.emptyGallery, icon: Icons.photo_outlined);
          }
          // Keep the filter bar visible even when a chosen category is empty,
          // so the user can switch back (no dead-end).
          return Column(
            children: [
              _Filters(provider: provider),
              Expanded(
                child: data.images.isEmpty
                    ? const EmptyView(
                        message: AppStrings.emptyGallery,
                        icon: Icons.photo_outlined)
                    : GridView.builder(
                        padding: const EdgeInsets.all(12),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                        ),
                        itemCount: data.images.length,
                        itemBuilder: (context, i) => _GalleryCell(
                          item: data.images[i],
                          onTap: () => _openViewer(context, data.images, i),
                        ),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _openViewer(BuildContext context, List<GalleryItem> images, int index) {
    showDialog(
      context: context,
      barrierColor: Colors.black87,
      builder: (_) => _Viewer(images: images, initialIndex: index),
    );
  }
}

class _Filters extends StatelessWidget {
  const _Filters({required this.provider});
  final GalleryProvider provider;

  @override
  Widget build(BuildContext context) {
    final cats = provider.data?.categories ?? [];
    if (cats.isEmpty) return const SizedBox.shrink();
    return Container(
      height: 48,
      color: AppColors.bgDark,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        children: [
          _chip(context, 'All', null),
          ...cats.map((c) => _chip(context, c.name, c.slug)),
        ],
      ),
    );
  }

  Widget _chip(BuildContext context, String label, String? slug) {
    final selected = provider.activeCategory == slug;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) {
          if (!selected) provider.load(category: slug, refresh: true);
        },
        backgroundColor: AppColors.bgSoft,
        selectedColor: AppColors.gold,
        labelStyle: TextStyle(
          color: selected ? Colors.white : AppColors.textOnDark,
          fontWeight: FontWeight.w600,
          fontSize: 13,
        ),
        shape: const StadiumBorder(),
        side: BorderSide.none,
      ),
    );
  }
}

class _GalleryCell extends StatelessWidget {
  const _GalleryCell({required this.item, required this.onTap});
  final GalleryItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: AppNetworkImage(
        url: item.thumbnailUrl,
        borderRadius: BorderRadius.circular(AppTheme.radiusCard),
      ),
    );
  }
}

class _Viewer extends StatefulWidget {
  const _Viewer({required this.images, required this.initialIndex});
  final List<GalleryItem> images;
  final int initialIndex;

  @override
  State<_Viewer> createState() => _ViewerState();
}

class _ViewerState extends State<_Viewer> {
  late final PageController _controller =
      PageController(initialPage: widget.initialIndex);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog.fullscreen(
      backgroundColor: Colors.transparent,
      child: Stack(
        children: [
          PageView.builder(
            controller: _controller,
            itemCount: widget.images.length,
            itemBuilder: (context, i) => InteractiveViewer(
              child: Center(
                child: AppNetworkImage(
                  url: widget.images[i].imageUrl,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),
          Positioned(
            top: 40,
            right: 16,
            child: IconButton(
              icon: const Icon(Icons.close, color: Colors.white, size: 30),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
        ],
      ),
    );
  }
}
