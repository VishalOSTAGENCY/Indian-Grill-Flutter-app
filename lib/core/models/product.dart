import '../utils/money.dart';

/// A food/menu item, parsed from the keyless WooCommerce catalogue
/// (`wc/store/v1/products`). Shape:
/// ```
/// { id, name, description, short_description,
///   images: [{ src }], prices: { price, currency_minor_unit, currency_symbol },
///   is_in_stock, categories: [{ id }] }
/// ```
class Product {
  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.shortDescription,
    required this.imageUrl,
    required this.price,
    required this.currencySymbol,
    required this.inStock,
    required this.categoryIds,
    this.hasOptions = false,
  });

  final int id;
  final String name;
  final String description;
  final String shortDescription;
  final String? imageUrl;
  final double price;
  final String currencySymbol;
  final bool inStock;
  final List<int> categoryIds;

  /// True when the product has add-on options — the grid should open the detail
  /// page (to select them) instead of quick-adding.
  final bool hasOptions;

  String get formattedPrice => Money.format(price, symbol: currencySymbol);

  /// Plain-text summary (catalogue descriptions are short, but strip tags
  /// defensively in case HTML sneaks in).
  String get summary {
    final raw = shortDescription.isNotEmpty ? shortDescription : description;
    return raw.replaceAll(RegExp(r'<[^>]*>'), '').trim();
  }

  /// Flat map for local persistence (cart storage). Mirror of [fromCache];
  /// distinct from the WooCommerce API shape read by [fromJson].
  Map<String, dynamic> toCache() => {
        'id': id,
        'name': name,
        'description': description,
        'short_description': shortDescription,
        'image_url': imageUrl,
        'price': price,
        'currency_symbol': currencySymbol,
        'in_stock': inStock,
        'category_ids': categoryIds,
        'has_options': hasOptions,
      };

  /// Restore a [Product] from [toCache] output.
  factory Product.fromCache(Map<String, dynamic> json) => Product(
        id: (json['id'] as num?)?.toInt() ?? 0,
        name: (json['name'] ?? '').toString(),
        description: (json['description'] ?? '').toString(),
        shortDescription: (json['short_description'] ?? '').toString(),
        imageUrl: json['image_url'] as String?,
        price: (json['price'] as num?)?.toDouble() ?? 0,
        currencySymbol: (json['currency_symbol'] ?? '\$').toString(),
        inStock: json['in_stock'] != false,
        categoryIds: ((json['category_ids'] as List?) ?? const [])
            .whereType<num>()
            .map((e) => e.toInt())
            .toList(),
        hasOptions: json['has_options'] == true,
      );

  factory Product.fromJson(Map<String, dynamic> json) {
    final prices = (json['prices'] as Map?) ?? const {};
    final minorUnit = (prices['currency_minor_unit'] as num?)?.toInt() ?? 2;

    final images = (json['images'] as List?) ?? const [];
    String? img;
    if (images.isNotEmpty && images.first is Map) {
      img = (images.first as Map)['src']?.toString();
    }

    final cats = (json['categories'] as List?) ?? const [];
    final categoryIds = cats
        .whereType<Map>()
        .map((c) => (c['id'] as num?)?.toInt())
        .whereType<int>()
        .toList();

    return Product(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: (json['name'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      shortDescription: (json['short_description'] ?? '').toString(),
      imageUrl: (img != null && img.isNotEmpty) ? img : null,
      price: Money.fromMinor(prices['price'], minorUnit: minorUnit),
      currencySymbol: (prices['currency_symbol'] ?? '\$').toString(),
      inStock: json['is_in_stock'] != false,
      categoryIds: categoryIds,
      hasOptions: json['has_options'] == true,
    );
  }
}
