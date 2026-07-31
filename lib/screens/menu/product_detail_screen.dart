import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/models/product.dart';
import '../../core/models/product_option.dart';
import '../../core/providers/cart_provider.dart';
import '../../core/repository/catalog_repository.dart';
import '../../core/routes/app_routes.dart';
import '../../core/services/api_exception.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/app_bottom_nav.dart';
import '../../widgets/app_header.dart';
import '../../widgets/app_network_image.dart';
import '../../widgets/quantity_selector.dart';
import '../../widgets/state_views.dart';
import 'widgets/product_options_selector.dart';

/// Shows a single dish. [arg] is either a [Product] (from the menu grid) or an
/// `int` product id (from the home "popular" rail).
class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({super.key, required this.arg});

  final Object? arg;

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  Product? _product;
  String? _error;
  bool _loading = false;
  int _quantity = 1;

  List<ProductOption> _options = [];
  OptionsState _optState =
      OptionsState(selected: const [], valid: true, addonPrice: 0);

  @override
  void initState() {
    super.initState();
    final arg = widget.arg;
    if (arg is Product) {
      _product = arg;
      _fetchOptions(arg.id);
    } else if (arg is int) {
      _fetch(arg);
    } else {
      _error = AppStrings.genericError;
    }
  }

  Future<void> _fetch(int id) async {
    setState(() => _loading = true);
    try {
      final p = await context.read<CatalogRepository>().product(id);
      if (!mounted) return;
      setState(() {
        _product = p;
        _loading = false;
      });
      _fetchOptions(id);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = ApiException.from(e).message;
        _loading = false;
      });
    }
  }

  Future<void> _fetchOptions(int id) async {
    try {
      final opts = await context.read<CatalogRepository>().productOptions(id);
      if (!mounted) return;
      setState(() => _options = opts);
    } catch (_) {
      // Options are non-critical; leave the dish orderable without them.
    }
  }

  void _addToCart() {
    final p = _product;
    if (p == null) return;
    context.read<CartProvider>().add(
          p,
          quantity: _quantity,
          options: _optState.selected,
        );
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text('Added ${p.name} to cart'),
        action: SnackBarAction(
          label: 'VIEW CART',
          textColor: AppColors.gold,
          onPressed: () => Navigator.of(context).pushNamed(AppRoutes.cart),
        ),
      ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: const AppHeader(showBack: true),
      body: _build(),
      // Add-to-cart bar sits directly above the shared bottom navigation.
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_product != null)
            _AddToCartBar(
              product: _product!,
              quantity: _quantity,
              addonPrice: _optState.addonPrice,
              enabled: _optState.valid,
              onAdd: _addToCart,
            ),
          const AppBottomNav(currentIndex: 1),
        ],
      ),
    );
  }

  Widget _build() {
    if (_loading) {
      return const LoadingView();
    }
    if (_error != null && _product == null) {
      return ErrorView(
        message: _error!,
        onRetry: widget.arg is int ? () => _fetch(widget.arg as int) : null,
      );
    }
    final p = _product!;

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: AspectRatio(
            aspectRatio: 1.2,
            child: AppNetworkImage(url: p.imageUrl, fit: BoxFit.cover),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(p.name, style: AppTheme.heading(fontSize: 26, fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text(
                      p.formattedPrice,
                      style: AppTheme.heading(
                        fontSize: 22,
                        color: AppColors.goldDeep,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 12),
                    if (p.inStock)
                      _badge('In Stock', AppColors.success)
                    else
                      _badge('Sold Out', AppColors.error),
                  ],
                ),
                const SizedBox(height: 20),
                if (p.summary.isNotEmpty) ...[
                  Text('Description', style: AppTheme.heading(fontSize: 16)),
                  const SizedBox(height: 8),
                  Text(
                    p.summary,
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      height: 1.6,
                      fontSize: 15,
                    ),
                  ),
                ],
                if (_options.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  const Divider(),
                  const SizedBox(height: 12),
                  ProductOptionsSelector(
                    options: _options,
                    currencySymbol: p.currencySymbol,
                    onChanged: (s) => setState(() => _optState = s),
                  ),
                  const Divider(),
                ],
                const SizedBox(height: 16),
                Row(
                  children: [
                    Text('Quantity', style: AppTheme.heading(fontSize: 16)),
                    const Spacer(),
                    QuantitySelector(
                      quantity: _quantity,
                      onIncrement: () => setState(() => _quantity++),
                      onDecrement: () => setState(() => _quantity--),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _badge(String label, Color color) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: color),
        ),
        child: Text(
          label,
          style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w700),
        ),
      );
}

class _AddToCartBar extends StatelessWidget {
  const _AddToCartBar({
    required this.product,
    required this.quantity,
    required this.addonPrice,
    required this.enabled,
    required this.onAdd,
  });

  final Product product;
  final int quantity;
  final double addonPrice;
  final bool enabled;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final total = (product.price + addonPrice) * quantity;
    final canAdd = product.inStock && enabled;
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          icon: const Icon(Icons.shopping_bag_outlined, size: 18),
          label: Text(!product.inStock
              ? 'SOLD OUT'
              : !enabled
                  ? 'SELECT REQUIRED OPTIONS'
                  : 'ADD $quantity TO CART · ${product.currencySymbol}${total.toStringAsFixed(2)}'),
          onPressed: canAdd ? onAdd : null,
        ),
      ),
    );
  }
}
