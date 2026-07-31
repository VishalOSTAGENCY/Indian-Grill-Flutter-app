/// Orders from `ig-app/v1/orders`. Amounts here are already in major units
/// (the API returns `subtotal`, `total`, etc. as numbers like `25.0`).
class OrderItem {
  OrderItem({
    required this.name,
    required this.quantity,
    required this.total,
    required this.imageUrl,
  });

  final String name;
  final int quantity;
  final double total;
  final String? imageUrl;

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    final img = (json['image'] ?? '').toString();
    return OrderItem(
      name: (json['name'] ?? '').toString(),
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      total: (json['total'] as num?)?.toDouble() ?? 0,
      imageUrl: img.isNotEmpty ? img : null,
    );
  }
}

class CustomerOrder {
  CustomerOrder({
    required this.id,
    required this.number,
    required this.status,
    required this.orderType,
    required this.currencySymbol,
    required this.subtotal,
    required this.discountTotal,
    required this.total,
    required this.paymentMethod,
    required this.customerNote,
    required this.dateCreated,
    required this.items,
  });

  final int id;
  final String number;
  final String status;
  final String orderType;
  final String currencySymbol;
  final double subtotal;
  final double discountTotal;
  final double total;
  final String paymentMethod;
  final String customerNote;
  final DateTime? dateCreated;
  final List<OrderItem> items;

  String fmt(double v) => '$currencySymbol${v.toStringAsFixed(2)}';
  String get formattedTotal => fmt(total);

  String get statusLabel =>
      status.isEmpty ? '' : status[0].toUpperCase() + status.substring(1);

  factory CustomerOrder.fromJson(Map<String, dynamic> json) {
    return CustomerOrder(
      id: (json['id'] as num?)?.toInt() ?? 0,
      number: (json['number'] ?? '').toString(),
      status: (json['status'] ?? '').toString(),
      orderType: (json['order_type'] ?? 'pickup').toString(),
      currencySymbol: (json['currency_symbol'] ?? '\$').toString(),
      subtotal: (json['subtotal'] as num?)?.toDouble() ?? 0,
      discountTotal: (json['discount_total'] as num?)?.toDouble() ?? 0,
      total: (json['total'] as num?)?.toDouble() ?? 0,
      paymentMethod: (json['payment_method'] ?? '').toString(),
      customerNote: (json['customer_note'] ?? '').toString(),
      dateCreated: DateTime.tryParse((json['date_created'] ?? '').toString()),
      items: ((json['items'] as List?) ?? const [])
          .whereType<Map>()
          .map((e) => OrderItem.fromJson(e.cast<String, dynamic>()))
          .toList(),
    );
  }
}
