import '../config/app_config.dart';
import '../models/category.dart';
import '../models/paginated.dart';
import '../models/product.dart';
import '../models/product_option.dart';
import '../services/api_client.dart';

/// Reads the food menu from the keyless WooCommerce catalogue
/// (`wc/store/v1`, served by the `ig-app-catalogue-api` mu-plugin).
class CatalogRepository {
  CatalogRepository(this._api);

  final ApiClient _api;

  Future<List<Category>> categories() async {
    final res = await _api.getRaw(
      '${AppConfig.store}/products/categories',
      query: {'per_page': 100},
    );
    final list = (res.data as List?) ?? const [];
    return list
        .whereType<Map>()
        .map((e) => Category.fromJson(e.cast<String, dynamic>()))
        .where((c) => c.count > 0)
        .toList();
  }

  /// Products, optionally filtered by [categoryId] or [search], with paging.
  Future<Paginated<Product>> products({
    int? categoryId,
    String? search,
    int page = 1,
    int perPage = AppConfig.defaultPageSize,
  }) async {
    final query = <String, dynamic>{
      'page': page,
      'per_page': perPage,
      if (categoryId != null) 'category': categoryId,
      if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
    };

    final res = await _api.getRaw('${AppConfig.store}/products', query: query);
    final list = (res.data as List?) ?? const [];
    final items = list
        .whereType<Map>()
        .map((e) => Product.fromJson(e.cast<String, dynamic>()))
        .toList();

    final total = int.tryParse(
          res.headers.value('x-wp-total') ?? '',
        ) ??
        items.length;
    final totalPages = int.tryParse(
          res.headers.value('x-wp-totalpages') ?? '',
        ) ??
        1;

    return Paginated(
      items: items,
      page: page,
      totalPages: totalPages,
      total: total,
    );
  }

  Future<Product> product(int id) async {
    final res = await _api.getRaw('${AppConfig.store}/products/$id');
    return Product.fromJson((res.data as Map).cast<String, dynamic>());
  }

  /// Add-on options for a product (Special Instructions, Choice of, …).
  Future<List<ProductOption>> productOptions(int id) async {
    final data = await _api.getEnvelope('${AppConfig.igApp}/products/$id/options');
    final list = ((data as Map)['options'] as List?) ?? const [];
    return list
        .whereType<Map>()
        .map((e) => ProductOption.fromJson(e.cast<String, dynamic>()))
        .toList();
  }
}
