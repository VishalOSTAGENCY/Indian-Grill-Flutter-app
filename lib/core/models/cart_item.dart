import 'product.dart';
import 'product_option.dart';

/// A line in the local cart. The cart is client-side; on checkout it is sent to
/// `ig-app/v1/orders` as `[{ product_id, quantity, options }]`.
class CartItem {
  CartItem({
    required this.product,
    this.quantity = 1,
    this.options = const [],
  });

  final Product product;
  int quantity;

  /// Selected add-on options (Special Instructions, Choice of, …).
  final List<SelectedOption> options;

  /// Per-unit price of the chosen add-ons.
  double get addonPrice => options.fold(0, (sum, o) => sum + o.price);

  /// Product price + add-ons, per unit.
  double get unitPrice => product.price + addonPrice;

  double get lineTotal => unitPrice * quantity;

  /// Identifies a line by product + chosen options, so the same product with
  /// different options stays on separate lines.
  String get signature {
    final parts = options.map((o) => '${o.field}=${o.value}').toList()..sort();
    return '${product.id}#${parts.join('|')}';
  }

  /// Human-readable one-line summary of the chosen options (for the cart UI).
  String get optionsSummary => options
      .where((o) => o.valueLabel.trim().isNotEmpty)
      .map((o) => o.valueLabel)
      .join(' · ');

  Map<String, dynamic> toOrderItemJson() => {
        'product_id': product.id,
        'quantity': quantity,
        if (options.isNotEmpty)
          'options': {for (final o in options) o.field: o.value},
      };

  /// Full line snapshot for local cart persistence.
  Map<String, dynamic> toCache() => {
        'product': product.toCache(),
        'quantity': quantity,
        'options': options.map((o) => o.toCache()).toList(),
      };

  factory CartItem.fromCache(Map<String, dynamic> json) => CartItem(
        product:
            Product.fromCache((json['product'] as Map).cast<String, dynamic>()),
        quantity: (json['quantity'] as num?)?.toInt() ?? 1,
        options: ((json['options'] as List?) ?? const [])
            .whereType<Map>()
            .map((e) => SelectedOption.fromCache(e.cast<String, dynamic>()))
            .toList(),
      );
}
