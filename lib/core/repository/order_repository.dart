import '../config/app_config.dart';
import '../models/cart_item.dart';
import '../models/order.dart';
import '../models/paginated.dart';
import '../services/api_client.dart';

/// Order creation + history via `ig-app/v1/orders`. v1 is pay-at-pickup; no
/// payment gateway is called.
class OrderRepository {
  OrderRepository(this._api);

  final ApiClient _api;

  Future<CustomerOrder> placeOrder({
    required List<CartItem> items,
    required String firstName,
    required String lastName,
    required String email,
    required String phone,
    String orderType = 'pickup',
    Map<String, dynamic>? address,
    String? coupon,
    String? notes,
  }) async {
    final data = await _api.postEnvelope(
      '${AppConfig.igApp}/orders',
      body: {
        'items': items.map((e) => e.toOrderItemJson()).toList(),
        'customer': {
          'first_name': firstName,
          'last_name': lastName,
          'email': email,
          'phone': phone,
        },
        'order_type': orderType,
        if (address != null) 'address': address,
        if (coupon != null && coupon.isNotEmpty) 'coupon': coupon,
        if (notes != null && notes.isNotEmpty) 'notes': notes,
      },
    );
    return CustomerOrder.fromJson((data as Map).cast<String, dynamic>());
  }

  Future<Paginated<CustomerOrder>> history({
    int page = 1,
    int perPage = 10,
  }) async {
    final data = await _api.getEnvelope(
      '${AppConfig.igApp}/orders',
      query: {'page': page, 'per_page': perPage},
    );
    final map = (data as Map);
    final list = ((map['orders'] as List?) ?? const [])
        .whereType<Map>()
        .map((e) => CustomerOrder.fromJson(e.cast<String, dynamic>()))
        .toList();
    return Paginated(
      items: list,
      page: (map['page'] as num?)?.toInt() ?? page,
      totalPages: (map['total_pages'] as num?)?.toInt() ?? 1,
      total: (map['total'] as num?)?.toInt() ?? list.length,
    );
  }

  Future<CustomerOrder> detail(int id) async {
    final data = await _api.getEnvelope('${AppConfig.igApp}/orders/$id');
    return CustomerOrder.fromJson((data as Map).cast<String, dynamic>());
  }

  /// Product ids + quantities to re-add to the cart, from
  /// `POST /orders/{id}/reorder`. (Add-on options are not restored.)
  Future<List<({int productId, int quantity})>> reorderItems(int id) async {
    final data =
        await _api.postEnvelope('${AppConfig.igApp}/orders/$id/reorder');
    final items = ((data as Map?)?['items'] as List?) ?? const [];
    return items
        .whereType<Map>()
        .map((e) => (
              productId: (e['product_id'] as num?)?.toInt() ?? 0,
              quantity: (e['quantity'] as num?)?.toInt() ?? 1,
            ))
        .where((r) => r.productId > 0)
        .toList();
  }
}
