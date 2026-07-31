import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/providers/cart_provider.dart';
import '../../core/providers/info_provider.dart';
import '../../core/repository/catalog_repository.dart';
import '../../core/repository/order_repository.dart';
import '../../core/routes/app_routes.dart';
import '../../core/services/api_exception.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/money.dart';
import '../../core/utils/validators.dart';
import '../../widgets/app_header.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstName = TextEditingController();
  final _lastName = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _notes = TextEditingController();
  final _coupon = TextEditingController();
  // Delivery address.
  final _address1 = TextEditingController();
  final _city = TextEditingController();
  final _state = TextEditingController();
  final _postcode = TextEditingController();

  String _orderType = 'pickup';
  bool _submitting = false;
  // Synchronous re-entrancy guard — beats a same-frame double-tap (the
  // disabled-button rebuild from setState only lands on the next frame).
  bool _inFlight = false;

  // Live re-validation (H-4): items that are sold out / no longer available.
  final Set<int> _unavailableIds = {};
  final List<String> _unavailableNames = [];

  @override
  void initState() {
    super.initState();
    // Prefill from the authenticated user, if any.
    final user = context.read<AuthProvider>().user;
    if (user != null) {
      _firstName.text = user.firstName;
      _lastName.text = user.lastName;
      _email.text = user.email;
      _phone.text = user.phone;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _revalidate());
  }

  /// Re-check each cart line against the live catalogue so a sold-out/deleted
  /// item is surfaced before submit (instead of a generic order error).
  Future<void> _revalidate() async {
    final cart = context.read<CartProvider>();
    final catalog = context.read<CatalogRepository>();
    if (cart.isEmpty) return;
    final ids = <int>{};
    final names = <String>[];
    for (final item in cart.items) {
      try {
        final p = await catalog.product(item.product.id);
        if (!p.inStock) {
          ids.add(item.product.id);
          names.add(item.product.name);
        }
      } catch (_) {
        // Product fetch failed (deleted/unavailable) — treat as unavailable.
        ids.add(item.product.id);
        names.add(item.product.name);
      }
    }
    if (!mounted || ids.isEmpty) return;
    setState(() {
      _unavailableIds
        ..clear()
        ..addAll(ids);
      _unavailableNames
        ..clear()
        ..addAll(names);
    });
  }

  void _removeUnavailable() {
    final cart = context.read<CartProvider>();
    for (var i = cart.items.length - 1; i >= 0; i--) {
      if (_unavailableIds.contains(cart.items[i].product.id)) {
        cart.removeAt(i);
      }
    }
    setState(() {
      _unavailableIds.clear();
      _unavailableNames.clear();
    });
  }

  @override
  void dispose() {
    for (final c in [
      _firstName, _lastName, _email, _phone, _notes, _coupon,
      _address1, _city, _state, _postcode,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _placeOrder() async {
    if (_inFlight) return; // synchronous — blocks the same-frame second tap
    if (!_formKey.currentState!.validate()) return;
    final cart = context.read<CartProvider>();
    if (cart.isEmpty) return;

    _inFlight = true;
    setState(() => _submitting = true);
    try {
      final order = await context.read<OrderRepository>().placeOrder(
            items: cart.items,
            firstName: _firstName.text.trim(),
            lastName: _lastName.text.trim(),
            email: _email.text.trim(),
            phone: _phone.text.trim(),
            orderType: _orderType,
            address: _orderType == 'delivery'
                ? {
                    'address_1': _address1.text.trim(),
                    'city': _city.text.trim(),
                    'state': _state.text.trim(),
                    'postcode': _postcode.text.trim(),
                  }
                : null,
            coupon: _coupon.text.trim(),
            notes: _notes.text.trim(),
          );
      if (!mounted) return;
      cart.clear();
      Navigator.of(context).pushReplacementNamed(
        AppRoutes.orderConfirmation,
        arguments: order,
      );
    } catch (e) {
      if (!mounted) return;
      _inFlight = false;
      setState(() => _submitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(ApiException.from(e).message)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final symbol =
        cart.items.isNotEmpty ? cart.items.first.product.currencySymbol : '\$';
    // Authoritative rate from the backend (/info); 0 when unknown -> fall back
    // to a subtotal-only summary.
    final taxRate = context.watch<InfoProvider>().info?.taxRatePercent ?? 0;
    final total = cart.subtotal * (1 + taxRate / 100);

    return Scaffold(
      backgroundColor: AppColors.surfaceAlt,
      appBar: const AppHeader(showBack: true),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            if (_unavailableNames.isNotEmpty) _unavailableBanner(),
            _sectionLabel('Order Type'),
            const SizedBox(height: 8),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'pickup', label: Text('Pickup'), icon: Icon(Icons.storefront)),
                ButtonSegment(value: 'delivery', label: Text('Delivery'), icon: Icon(Icons.delivery_dining)),
              ],
              selected: {_orderType},
              onSelectionChanged: (s) => setState(() => _orderType = s.first),
              style: ButtonStyle(
                backgroundColor: WidgetStateProperty.resolveWith((states) =>
                    states.contains(WidgetState.selected)
                        ? AppColors.gold
                        : AppColors.surface),
                foregroundColor: WidgetStateProperty.resolveWith((states) =>
                    states.contains(WidgetState.selected)
                        ? Colors.white
                        : AppColors.text),
              ),
            ),
            const SizedBox(height: 24),
            _sectionLabel('Contact Details'),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _field(_firstName, 'First name', validator: Validators.required)),
                const SizedBox(width: 12),
                Expanded(child: _field(_lastName, 'Last name')),
              ],
            ),
            const SizedBox(height: 12),
            _field(_email, 'Email', keyboardType: TextInputType.emailAddress, validator: Validators.email),
            const SizedBox(height: 12),
            _field(_phone, 'Phone', keyboardType: TextInputType.phone, validator: Validators.phone),
            if (_orderType == 'delivery') ...[
              const SizedBox(height: 24),
              _sectionLabel('Delivery Address'),
              const SizedBox(height: 12),
              _field(_address1, 'Street address', validator: Validators.required),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: _field(_city, 'City', validator: Validators.required)),
                  const SizedBox(width: 12),
                  Expanded(child: _field(_state, 'State', validator: Validators.required)),
                ],
              ),
              const SizedBox(height: 12),
              _field(_postcode, 'ZIP / Postcode',
                  keyboardType: TextInputType.number,
                  validator: Validators.required),
            ],
            const SizedBox(height: 24),
            _sectionLabel('Notes (optional)'),
            const SizedBox(height: 12),
            _field(_notes, 'e.g. extra napkins, allergies…', maxLines: 3),
            const SizedBox(height: 24),
            _sectionLabel('Coupon (optional)'),
            const SizedBox(height: 12),
            _field(_coupon, 'Promo code'),
            const SizedBox(height: 8),
            const Text(
              'Any valid discount is applied to your order total at confirmation.',
              style: TextStyle(color: AppColors.textMuted, fontSize: 12),
            ),
            const SizedBox(height: 24),
            _OrderSummary(symbol: symbol, taxRatePercent: taxRate),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.gold.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppTheme.radiusCard),
                border: Border.all(color: AppColors.border),
              ),
              child: const Row(
                children: [
                  Icon(Icons.payments_outlined, color: AppColors.goldDeep),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Payment is Pay-at-Pickup (cash). No card required.',
                      style: TextStyle(color: AppColors.text, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed:
                    (_submitting || cart.isEmpty || _unavailableIds.isNotEmpty)
                        ? null
                        : _placeOrder,
                child: _submitting
                    ? const SizedBox(
                        height: 20, width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : Text(
                        'PLACE ORDER · ${Money.format(taxRate > 0 ? total : cart.subtotal, symbol: symbol)}'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionLabel(String text) =>
      Text(text, style: AppTheme.heading(fontSize: 16));

  Widget _unavailableBanner() {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppTheme.radiusCard),
        border: Border.all(color: AppColors.error),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.error_outline, color: AppColors.error, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text('Some items are no longer available',
                    style: AppTheme.heading(
                        fontSize: 14, color: AppColors.error)),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(_unavailableNames.join(', '),
              style: const TextStyle(color: AppColors.text, fontSize: 13)),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton(
              onPressed: _removeUnavailable,
              child: const Text('REMOVE & CONTINUE'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    TextInputType? keyboardType,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      validator: validator,
      decoration: InputDecoration(labelText: label),
    );
  }
}

class _OrderSummary extends StatelessWidget {
  const _OrderSummary({required this.symbol, required this.taxRatePercent});
  final String symbol;
  final double taxRatePercent;

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final tax = cart.subtotal * taxRatePercent / 100;
    final total = cart.subtotal + tax;
    final rateLabel = taxRatePercent % 1 == 0
        ? taxRatePercent.toStringAsFixed(0)
        : taxRatePercent.toStringAsFixed(2);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppTheme.radiusCard),
      ),
      child: Column(
        children: [
          ...cart.items.map((i) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Text('${i.quantity}×  ',
                        style: const TextStyle(
                            color: AppColors.goldDeep,
                            fontWeight: FontWeight.w700)),
                    Expanded(
                      child: Text(i.product.name,
                          maxLines: 1, overflow: TextOverflow.ellipsis),
                    ),
                    Text(Money.format(i.lineTotal, symbol: symbol)),
                  ],
                ),
              )),
          const Divider(),
          _row('Subtotal', Money.format(cart.subtotal, symbol: symbol)),
          if (taxRatePercent > 0) ...[
            const SizedBox(height: 6),
            _row('Tax ($rateLabel%)', Money.format(tax, symbol: symbol),
                muted: true),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Divider(height: 1),
            ),
            _row('Total', Money.format(total, symbol: symbol), emphasize: true),
          ] else ...[
            const SizedBox(height: 4),
            const Align(
              alignment: Alignment.centerRight,
              child: Text(
                'Tax is added to your final total at confirmation.',
                style: TextStyle(color: AppColors.textMuted, fontSize: 12),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _row(String label, String value,
      {bool muted = false, bool emphasize = false}) {
    final labelStyle = emphasize
        ? AppTheme.heading(fontSize: 16)
        : TextStyle(
            fontSize: 14,
            color: muted ? AppColors.textMuted : AppColors.text,
            fontWeight: FontWeight.w600);
    final valueStyle = emphasize
        ? AppTheme.heading(
            fontSize: 17, color: AppColors.goldDeep, fontWeight: FontWeight.w700)
        : TextStyle(
            fontSize: 14,
            color: muted ? AppColors.textMuted : AppColors.text,
            fontWeight: FontWeight.w600);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [Text(label, style: labelStyle), Text(value, style: valueStyle)],
    );
  }
}
