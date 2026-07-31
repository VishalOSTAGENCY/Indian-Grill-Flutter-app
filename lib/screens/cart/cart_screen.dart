import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/models/cart_item.dart';
import '../../core/providers/cart_provider.dart';
import '../../core/routes/app_routes.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/money.dart';
import '../../widgets/app_header.dart';
import '../../widgets/app_network_image.dart';
import '../../widgets/quantity_selector.dart';
import '../../widgets/state_views.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceAlt,
      appBar: const AppHeader(showBack: true),
      body: Consumer<CartProvider>(
        builder: (context, cart, _) {
          if (cart.isEmpty) {
            return EmptyView(
              message: AppStrings.emptyCart,
              icon: Icons.shopping_bag_outlined,
              action: ElevatedButton(
                onPressed: () =>
                    Navigator.of(context).pushNamed(AppRoutes.menu),
                child: const Text('BROWSE MENU'),
              ),
            );
          }
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 8, 0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('YOUR CART',
                        style: AppTheme.heading(fontSize: 16)),
                    TextButton.icon(
                      icon: const Icon(Icons.delete_outline,
                          size: 18, color: AppColors.error),
                      label: const Text('Clear',
                          style: TextStyle(color: AppColors.error)),
                      onPressed: () => cart.clear(),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  itemCount: cart.items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, i) =>
                      _CartLine(item: cart.items[i], index: i),
                ),
              ),
              _Summary(cart: cart),
            ],
          );
        },
      ),
    );
  }
}

class _CartLine extends StatelessWidget {
  const _CartLine({required this.item, required this.index});
  final CartItem item;
  final int index;

  @override
  Widget build(BuildContext context) {
    final cart = context.read<CartProvider>();
    return Dismissible(
      key: ValueKey(item.signature),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => cart.removeAt(index),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: AppColors.error,
          borderRadius: BorderRadius.circular(AppTheme.radiusCard),
        ),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppTheme.radiusCard),
        ),
        child: Row(
          children: [
            Expanded(
              child: InkWell(
                onTap: () => Navigator.of(context).pushNamed(
                  AppRoutes.productDetail,
                  arguments: item.product,
                ),
                borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                child: Row(
                  children: [
                    AppNetworkImage(
                      url: item.product.imageUrl,
                      width: 64,
                      height: 64,
                      borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.product.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTheme.heading(fontSize: 14),
                          ),
                          if (item.optionsSummary.isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Text(
                              item.optionsSummary,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  color: AppColors.textMuted,
                                  fontSize: 11.5,
                                  height: 1.3),
                            ),
                          ],
                          const SizedBox(height: 4),
                          Text(
                            Money.format(item.unitPrice,
                                symbol: item.product.currencySymbol),
                            style: const TextStyle(color: AppColors.textMuted),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  Money.format(item.lineTotal,
                      symbol: item.product.currencySymbol),
                  style: AppTheme.heading(
                    fontSize: 15,
                    color: AppColors.goldDeep,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    InkWell(
                      onTap: () => cart.removeAt(index),
                      borderRadius: BorderRadius.circular(20),
                      child: const Padding(
                        padding: EdgeInsets.all(4),
                        child: Icon(Icons.delete_outline,
                            color: AppColors.error, size: 20),
                      ),
                    ),
                    const SizedBox(width: 8),
                    QuantitySelector(
                      quantity: item.quantity,
                      onIncrement: () => cart.incrementAt(index),
                      onDecrement: () => cart.decrementAt(index),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.cart});
  final CartProvider cart;

  @override
  Widget build(BuildContext context) {
    final symbol =
        cart.items.isNotEmpty ? cart.items.first.product.currencySymbol : '\$';
    return Container(
      padding: EdgeInsets.fromLTRB(
        20, 16, 20, 16 + MediaQuery.of(context).padding.bottom),
      decoration: BoxDecoration(
        color: AppColors.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Subtotal', style: AppTheme.heading(fontSize: 16)),
              Text(
                Money.format(cart.subtotal, symbol: symbol),
                style: AppTheme.heading(
                  fontSize: 20,
                  color: AppColors.goldDeep,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          const Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Taxes & fees calculated at pickup.',
              style: TextStyle(color: AppColors.textMuted, fontSize: 12),
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () =>
                  Navigator.of(context).pushNamed(AppRoutes.checkout),
              child: const Text('PROCEED TO CHECKOUT'),
            ),
          ),
        ],
      ),
    );
  }
}
