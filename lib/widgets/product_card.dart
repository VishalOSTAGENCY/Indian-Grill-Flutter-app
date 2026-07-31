import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_colors.dart';
import '../core/models/product.dart';
import '../core/providers/cart_provider.dart';
import '../core/routes/app_routes.dart';
import '../core/theme/app_theme.dart';
import 'app_network_image.dart';

/// Mirrors the website's `.ig-product-card`: media on top, body with title,
/// short description, price, and an "Add to Cart" / "View Cart" pill.
class ProductCard extends StatelessWidget {
  const ProductCard({super.key, required this.product, required this.onTap});

  final Product product;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppTheme.radiusCard),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppTheme.radiusCard),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(
              aspectRatio: 1.3,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: AppNetworkImage(
                      url: product.imageUrl,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(AppTheme.radiusCard),
                      ),
                    ),
                  ),
                  if (!product.inStock)
                    Positioned(
                      top: 8,
                      left: 8,
                      child: _tag('Sold Out', AppColors.error),
                    ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.heading(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      product.summary,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textMuted,
                        height: 1.3,
                      ),
                    ),
                    // Pushes the price + button to the bottom so they align
                    // across cards regardless of description length.
                    const Spacer(),
                    Text(
                      product.formattedPrice,
                      style: AppTheme.heading(
                        fontSize: 16,
                        color: AppColors.goldDeep,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: _AddButton(product: product),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tag(String label, Color color) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(3),
        ),
        child: Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 10,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
}

class _AddButton extends StatelessWidget {
  const _AddButton({required this.product});
  final Product product;

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final inCart = cart.quantityOf(product.id) > 0;

    if (!product.inStock) {
      return _disabled('Sold Out');
    }

    // Products with add-on options open the detail page to customise (so options
    // are never skipped); simple products add straight to the cart.
    if (product.hasOptions) {
      return OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.goldDeep,
          side: const BorderSide(color: AppColors.gold),
          padding: const EdgeInsets.symmetric(vertical: 8),
          minimumSize: const Size(0, 36),
          shape: const StadiumBorder(),
          textStyle: AppTheme.heading(fontSize: 12, color: AppColors.goldDeep),
        ),
        icon: const Icon(Icons.tune, size: 15),
        label: const Text('Customize'),
        onPressed: () => Navigator.of(context)
            .pushNamed(AppRoutes.productDetail, arguments: product),
      );
    }

    return ElevatedButton.icon(
      style: ElevatedButton.styleFrom(
        backgroundColor: inCart ? AppColors.goldDeep : AppColors.gold,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 8),
        minimumSize: const Size(0, 36),
        shape: const StadiumBorder(),
        textStyle: AppTheme.heading(fontSize: 12, color: Colors.white),
      ),
      icon: Icon(inCart ? Icons.check : Icons.add_shopping_cart, size: 15),
      label: Text(inCart ? 'Added' : 'Add to Cart'),
      onPressed: () {
        context.read<CartProvider>().add(product);
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(content: Text('Added ${product.name} to cart')),
          );
      },
    );
  }

  Widget _disabled(String text) => OutlinedButton(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.textMuted,
          side: BorderSide(color: AppColors.textMuted.withValues(alpha: 0.4)),
          padding: const EdgeInsets.symmetric(vertical: 8),
          minimumSize: const Size(0, 36),
          shape: const StadiumBorder(),
          textStyle: AppTheme.heading(fontSize: 12, color: AppColors.textMuted),
        ),
        onPressed: null,
        child: Text(text),
      );
}
