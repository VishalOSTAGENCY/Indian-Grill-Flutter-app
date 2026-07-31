import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/config/app_config.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/constants/testimonials.dart';
import '../../core/models/category.dart';
import '../../core/models/product.dart';
import '../../core/providers/cart_provider.dart';
import '../../core/providers/home_provider.dart';
import '../../core/providers/menu_provider.dart';
import '../../core/providers/view_state.dart';
import '../../core/routes/app_routes.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/launcher.dart';
import '../../widgets/app_drawer.dart';
import '../../widgets/app_header.dart';
import '../../widgets/app_network_image.dart';
import '../../widgets/inline_web_view.dart';
import '../../widgets/site_footer.dart';
import '../../widgets/state_views.dart';

/// Section-for-section reproduction of the live mobile homepage.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: const AppHeader(),
      drawer: const AppDrawer(),
      body: Consumer<HomeProvider>(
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
          if (data == null) return const SizedBox.shrink();

          return RefreshIndicator(
            color: AppColors.gold,
            onRefresh: () => provider.load(refresh: true),
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _Hero(banner: data.banner),
                _OrderOnline(categories: data.categories),
                _OurMenu(items: provider.menuPreview),
                const _DeliveryBand(),
                _FavoriteDelivery(items: provider.favorites),
                const _Testimonials(),
                const _MapBand(),
                const SiteFooter(),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.banner});
  final String? banner;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Image fills the band; the content Container below drives the height
        // (min 480, grows if text-scale makes the copy taller) so the hero can
        // never RenderFlex-overflow.
        Positioned.fill(
          child: AppNetworkImage(url: banner, fit: BoxFit.cover),
        ),
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.bgDark.withValues(alpha: 0.5),
                  AppColors.bgDark.withValues(alpha: 0.85),
                ],
              ),
            ),
          ),
        ),
        Container(
          constraints: const BoxConstraints(minHeight: 480),
          alignment: Alignment.center,
          padding: const EdgeInsets.fromLTRB(28, 40, 28, 40),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
                Text(AppStrings.address,
                    textAlign: TextAlign.center,
                    style: AppTheme.script(fontSize: 24)),
                const SizedBox(height: 6),
                Text('Indian Grill',
                    textAlign: TextAlign.center,
                    style: AppTheme.heading(
                        fontSize: 42,
                        color: AppColors.textOnDark,
                        letterSpacing: 2,
                        fontWeight: FontWeight.w700)),
                const SizedBox(height: 14),
                Text(
                  'Welcome to Indian Grill. Discover a world of culinary delights '
                  'and indulge in an unforgettable dining experience. Explore our '
                  'Menu and make a reservation today.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      color: AppColors.textOnDark.withValues(alpha: 0.9),
                      height: 1.55,
                      fontSize: 13.5),
                ),
                const SizedBox(height: 22),
                ElevatedButton(
                  onPressed: () =>
                      Navigator.of(context).pushNamed(AppRoutes.menu),
                  child: const Text('ORDER ONLINE'),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Section header: gold script eyebrow + dashed-flanked Cinzel title.
class _SectionHead extends StatelessWidget {
  const _SectionHead({required this.eyebrow, required this.title});
  final String eyebrow;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(eyebrow, style: AppTheme.script(fontSize: 26)),
        const SizedBox(height: 2),
        Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _dash(),
            Flexible(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(title.toUpperCase(),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.heading(
                        fontSize: 22, fontWeight: FontWeight.w700)),
              ),
            ),
            _dash(),
          ],
        ),
      ],
    );
  }

  Widget _dash() => Container(width: 28, height: 1.5, color: AppColors.gold);
}

class _OrderOnline extends StatelessWidget {
  const _OrderOnline({required this.categories});
  final List<Category> categories;

  @override
  Widget build(BuildContext context) {
    // Exclude cake categories — they have their own "Our Cakes" tab.
    final foodCategories = categories
        .where((c) => !MenuProvider.cakeCategorySlugs.contains(c.slug))
        .toList();
    if (foodCategories.isEmpty) return const SizedBox.shrink();
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Column(
        children: [
          const _SectionHead(eyebrow: 'Delivery Service', title: 'Order Online'),
          const SizedBox(height: 22),
          SizedBox(
            height: 170,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: foodCategories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 14),
              itemBuilder: (context, i) =>
                  _OrderTile(category: foodCategories[i]),
            ),
          ),
        ],
      ),
    );
  }
}

class _OrderTile extends StatelessWidget {
  const _OrderTile({required this.category});
  final Category category;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        final menu = context.read<MenuProvider>();
        Navigator.of(context).pushNamed(AppRoutes.menu);
        menu.loadCategories().then((_) => menu.selectCategory(category));
      },
      child: SizedBox(
        width: 220,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: AppNetworkImage(
                      url: category.imageUrl,
                      borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                    ),
                  ),
                  Positioned(
                    right: 8,
                    bottom: 8,
                    child: Container(
                      width: 30,
                      height: 30,
                      decoration: const BoxDecoration(
                          color: AppColors.gold, shape: BoxShape.circle),
                      child: const Icon(Icons.arrow_forward,
                          color: Colors.white, size: 16),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(category.name.toUpperCase(),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.heading(
                    fontSize: 13, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}

/// "Our Menu / Featured Dishes" — thumbnail + name + description + price rows.
class _OurMenu extends StatelessWidget {
  const _OurMenu({required this.items});
  final List<Product> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    return Container(
      color: AppColors.surfaceAlt,
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 20),
      child: Column(
        children: [
          const _SectionHead(eyebrow: 'Featured Dishes', title: 'Our Menu'),
          const SizedBox(height: 24),
          ...items.map((p) => _MenuRow(product: p)),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pushNamed(AppRoutes.menu),
            child: const Text('VIEW FULL MENU'),
          ),
        ],
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({required this.product});
  final Product product;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => Navigator.of(context)
          .pushNamed(AppRoutes.productDetail, arguments: product),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppNetworkImage(
              url: product.imageUrl,
              width: 56,
              height: 56,
              borderRadius: BorderRadius.circular(AppTheme.radiusSm),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(product.name.toUpperCase(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTheme.heading(
                                fontSize: 13, fontWeight: FontWeight.w600)),
                      ),
                      const SizedBox(width: 8),
                      Text(product.formattedPrice,
                          style: AppTheme.heading(
                              fontSize: 14,
                              color: AppColors.goldDeep,
                              fontWeight: FontWeight.w700)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    product.summary.isNotEmpty
                        ? product.summary
                        : 'A house favourite, freshly prepared to order.',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        color: AppColors.textMuted, fontSize: 12.5, height: 1.4),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DeliveryBand extends StatelessWidget {
  const _DeliveryBand();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppColors.bgDark,
      padding: const EdgeInsets.symmetric(vertical: 26, horizontal: 24),
      child: Text(
        AppStrings.freeDeliveryText,
        textAlign: TextAlign.center,
        style: AppTheme.heading(
          fontSize: 20,
          color: AppColors.textOnDark,
          fontWeight: FontWeight.w600,
          letterSpacing: 1,
        ),
      ),
    );
  }
}

/// "Favorite Delivery" — full-width product cards with Add to Cart.
class _FavoriteDelivery extends StatelessWidget {
  const _FavoriteDelivery({required this.items});
  final List<Product> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 20),
      child: Column(
        children: [
          const _SectionHead(
              eyebrow: 'Best Sellers for Delivery', title: 'Favorite Delivery'),
          const SizedBox(height: 24),
          ...items.map((p) => Padding(
                padding: const EdgeInsets.only(bottom: 20),
                child: _FavoriteCard(product: p),
              )),
        ],
      ),
    );
  }
}

class _FavoriteCard extends StatelessWidget {
  const _FavoriteCard({required this.product});
  final Product product;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppTheme.radiusCard),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 14,
              offset: const Offset(0, 6)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              AspectRatio(
                aspectRatio: 1.6,
                child: ColoredBox(
                  color: AppColors.surfaceAlt,
                  child: AppNetworkImage(
                    url: product.imageUrl,
                    fit: BoxFit.contain,
                    borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(AppTheme.radiusCard)),
                  ),
                ),
              ),
              Positioned(
                right: 12,
                bottom: 12,
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.gold,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black.withValues(alpha: 0.2),
                          blurRadius: 6)
                    ],
                  ),
                  child: const Icon(Icons.restaurant,
                      color: Colors.white, size: 18),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(product.name.toUpperCase(),
                    style: AppTheme.heading(
                        fontSize: 16, fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                Text(
                  product.summary.isNotEmpty
                      ? product.summary
                      : 'A house favourite, freshly prepared to order.',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      color: AppColors.textMuted, fontSize: 13, height: 1.4),
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(product.formattedPrice,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTheme.heading(
                              fontSize: 18,
                              color: AppColors.goldDeep,
                              fontWeight: FontWeight.w700)),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 18, vertical: 10)),
                      onPressed: product.inStock
                          ? () {
                              if (product.hasOptions) {
                                Navigator.of(context).pushNamed(
                                    AppRoutes.productDetail,
                                    arguments: product);
                                return;
                              }
                              context.read<CartProvider>().add(product);
                              ScaffoldMessenger.of(context)
                                ..hideCurrentSnackBar()
                                ..showSnackBar(SnackBar(
                                    content:
                                        Text('Added ${product.name} to cart')));
                            }
                          : null,
                      child: Text(product.hasOptions ? 'CUSTOMIZE' : 'ADD TO CART'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Testimonials extends StatelessWidget {
  const _Testimonials();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.surfaceAlt,
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Column(
        children: [
          const _SectionHead(
              eyebrow: 'What Our Clients Say', title: 'Testimonials'),
          const SizedBox(height: 36),
          SizedBox(
            height: 250,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: kTestimonials.length,
              separatorBuilder: (_, __) => const SizedBox(width: 16),
              itemBuilder: (context, i) =>
                  _TestimonialCard(item: kTestimonials[i]),
            ),
          ),
        ],
      ),
    );
  }
}

class _TestimonialCard extends StatelessWidget {
  const _TestimonialCard({required this.item});
  final Testimonial item;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 280,
      margin: const EdgeInsets.only(top: 28),
      padding: const EdgeInsets.fromLTRB(20, 40, 20, 20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppTheme.radiusCard),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 12,
              offset: const Offset(0, 4)),
        ],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            top: -56,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.gold, width: 2),
                ),
                padding: const EdgeInsets.all(2),
                child: ClipOval(
                  child: AppNetworkImage(
                      url: item.avatarUrl(AppConfig.siteBase),
                      width: 60,
                      height: 60),
                ),
              ),
            ),
          ),
          Column(
            children: [
              // Space for the avatar that overhangs the top of the card.
              const SizedBox(height: 18),
              Text(item.name.toUpperCase(),
                  textAlign: TextAlign.center,
                  style: AppTheme.heading(
                      fontSize: 13, fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              const Text('★★★★★',
                  style: TextStyle(color: AppColors.gold, fontSize: 14)),
              const SizedBox(height: 10),
              Text('“${item.quote}”',
                  textAlign: TextAlign.center,
                  maxLines: 5,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 13,
                      height: 1.5,
                      fontStyle: FontStyle.italic)),
            ],
          ),
        ],
      ),
    );
  }
}

class _MapBand extends StatelessWidget {
  const _MapBand();

  @override
  Widget build(BuildContext context) {
    const address = '969 Bethlehem Pike, Montgomeryville, PA 18936';
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.fromLTRB(20, 36, 20, 40),
      child: Column(
        children: [
          const _SectionHead(eyebrow: 'Come Visit', title: 'Find Us'),
          const SizedBox(height: 22),
          // Map card: rounded, shadowed, with an address bar under the map.
          Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppTheme.radiusCard),
              border: Border.all(color: AppColors.border),
              boxShadow: [
                BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 14,
                    offset: const Offset(0, 6)),
              ],
            ),
            child: Column(
              children: [
                SizedBox(
                  height: 210,
                  width: double.infinity,
                  child: InlineWebView(
                      url: AppConfig.mapEmbedUrl,
                      fixedHeight: 210,
                      iframe: true),
                ),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 14),
                  decoration: const BoxDecoration(
                    color: AppColors.surfaceAlt,
                    border: Border(top: BorderSide(color: AppColors.border)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.location_on,
                          color: AppColors.gold, size: 24),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Indian Grill',
                                style: AppTheme.heading(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700)),
                            const SizedBox(height: 2),
                            Text(address,
                                style: const TextStyle(
                                    color: AppColors.textMuted,
                                    fontSize: 12.5,
                                    height: 1.35)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              icon: const Icon(Icons.directions, size: 18),
              label: const Text('GET DIRECTIONS'),
              onPressed: () => Launcher.maps(address),
            ),
          ),
        ],
      ),
    );
  }
}
