import 'category.dart';

/// A "popular" dish teaser from `ig-app/v1/home`. Unlike the catalogue, `/home`
/// returns `price` as a plain number in major units (e.g. `2` = $2.00).
class PopularItem {
  PopularItem({
    required this.id,
    required this.name,
    required this.price,
    required this.imageUrl,
    this.currencySymbol = '\$',
  });

  final int id;
  final String name;
  final double price;
  final String? imageUrl;
  final String currencySymbol;

  String get formattedPrice => '$currencySymbol${price.toStringAsFixed(2)}';

  factory PopularItem.fromJson(Map<String, dynamic> json) {
    final img = (json['image'] ?? '').toString();
    return PopularItem(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: (json['name'] ?? '').toString(),
      price: (json['price'] as num?)?.toDouble() ?? 0,
      imageUrl: img.isNotEmpty ? img : null,
      currencySymbol: (json['currency_symbol'] ?? '\$').toString(),
    );
  }
}

/// Aggregated home-screen payload.
class HomeData {
  HomeData({
    required this.banner,
    required this.categories,
    required this.popular,
  });

  final String? banner;
  final List<Category> categories;
  final List<PopularItem> popular;

  factory HomeData.fromJson(Map<String, dynamic> json) {
    final banner = (json['banner'] ?? '').toString();
    return HomeData(
      banner: banner.isNotEmpty ? banner : null,
      categories: ((json['categories'] as List?) ?? const [])
          .whereType<Map>()
          .map((e) => Category.fromJson(e.cast<String, dynamic>()))
          .toList(),
      popular: ((json['popular'] as List?) ?? const [])
          .whereType<Map>()
          .map((e) => PopularItem.fromJson(e.cast<String, dynamic>()))
          .toList(),
    );
  }
}
