import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/models/order.dart';
import '../../core/providers/cart_provider.dart';
import '../../core/repository/catalog_repository.dart';
import '../../core/repository/order_repository.dart';
import '../../core/routes/app_routes.dart';
import '../../core/services/api_exception.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/app_bottom_nav.dart';
import '../../widgets/app_header.dart';
import '../../widgets/app_network_image.dart';
import '../../widgets/state_views.dart';

class OrderDetailScreen extends StatefulWidget {
  const OrderDetailScreen({super.key, required this.orderId});

  final int orderId;

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  CustomerOrder? _order;
  String? _error;
  bool _loading = true;
  bool _reordering = false;

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Future<void> _reorder() async {
    if (_reordering) return;
    setState(() => _reordering = true);
    // Capture everything that needs `context` before any await.
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final repo = context.read<OrderRepository>();
    final catalog = context.read<CatalogRepository>();
    final cart = context.read<CartProvider>();
    try {
      final lines = await repo.reorderItems(widget.orderId);
      var added = 0;
      for (final l in lines) {
        try {
          final p = await catalog.product(l.productId);
          if (p.inStock) {
            cart.add(p, quantity: l.quantity);
            added++;
          }
        } catch (_) {
          // Skip items that can't be fetched (deleted/unavailable).
        }
      }
      if (!mounted) return;
      setState(() => _reordering = false);
      messenger.hideCurrentSnackBar();
      if (added == 0) {
        messenger.showSnackBar(const SnackBar(
            content: Text('These items are no longer available.')));
        return;
      }
      navigator.pushNamed(AppRoutes.cart);
      messenger.showSnackBar(
          SnackBar(content: Text('$added item(s) added to your cart.')));
    } catch (e) {
      if (!mounted) return;
      setState(() => _reordering = false);
      messenger.showSnackBar(
          SnackBar(content: Text(ApiException.from(e).message)));
    }
  }

  Future<void> _fetch() async {
    setState(() => _loading = true);
    try {
      final o = await context.read<OrderRepository>().detail(widget.orderId);
      if (!mounted) return;
      setState(() {
        _order = o;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = ApiException.from(e).message;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceAlt,
      appBar: const AppHeader(showBack: true),
      bottomNavigationBar: const AppBottomNav(currentIndex: 4),
      body: _loading
          ? const LoadingView()
          : _error != null
              ? ErrorView(message: _error!, onRetry: _fetch)
              : _content(_order!),
    );
  }

  Widget _content(CustomerOrder o) {
    final date = o.dateCreated != null
        ? DateFormat('MMMM d, y · h:mm a').format(o.dateCreated!.toLocal())
        : '';
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        _card(Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Order #${o.number}', style: AppTheme.heading(fontSize: 18)),
                Text(o.statusLabel,
                    style: AppTheme.heading(
                        fontSize: 14, color: AppColors.goldDeep)),
              ],
            ),
            if (date.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(date, style: const TextStyle(color: AppColors.textMuted)),
            ],
          ],
        )),
        const SizedBox(height: 16),
        Text('Items', style: AppTheme.heading(fontSize: 16)),
        const SizedBox(height: 8),
        ...o.items.map((item) => _itemRow(item, o.currencySymbol)),
        const SizedBox(height: 16),
        _card(Column(
          children: [
            _totalRow('Subtotal', o.fmt(o.subtotal)),
            if (o.discountTotal > 0)
              _totalRow('Discount', '-${o.fmt(o.discountTotal)}'),
            const Divider(),
            _totalRow('Total', o.formattedTotal, emphasize: true),
          ],
        )),
        const SizedBox(height: 16),
        _card(Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _info('Type', o.orderType),
            _info('Payment', o.paymentMethod),
            if (o.customerNote.isNotEmpty) _info('Note', o.customerNote),
          ],
        )),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _reordering ? null : _reorder,
            icon: _reordering
                ? const SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.white))
                : const Icon(Icons.refresh),
            label: Text(_reordering ? 'ADDING…' : 'REORDER'),
          ),
        ),
      ],
    );
  }

  Widget _card(Widget child) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppTheme.radiusCard),
        ),
        child: child,
      );

  Widget _itemRow(OrderItem item, String symbol) => Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppTheme.radiusCard),
        ),
        child: Row(
          children: [
            AppNetworkImage(
              url: item.imageUrl,
              width: 52, height: 52,
              borderRadius: BorderRadius.circular(AppTheme.radiusSm),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text('${item.quantity}× ${item.name}',
                  style: AppTheme.heading(fontSize: 14)),
            ),
            Text('$symbol${item.total.toStringAsFixed(2)}',
                style: const TextStyle(fontWeight: FontWeight.w600)),
          ],
        ),
      );

  Widget _totalRow(String label, String value, {bool emphasize = false}) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: AppTheme.heading(fontSize: 15)),
            Text(value,
                style: emphasize
                    ? AppTheme.heading(
                        fontSize: 18,
                        color: AppColors.goldDeep,
                        fontWeight: FontWeight.w700)
                    : const TextStyle(fontWeight: FontWeight.w600)),
          ],
        ),
      );

  Widget _info(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
                width: 80,
                child: Text(label,
                    style: const TextStyle(color: AppColors.textMuted))),
            Expanded(
                child: Text(value,
                    style: const TextStyle(fontWeight: FontWeight.w600))),
          ],
        ),
      );
}
