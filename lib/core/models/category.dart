/// A product category, from `wc/store/v1/products/categories` or the `/home`
/// endpoint. The catalogue returns `image` as `{ src }` (or null); `/home`
/// returns it as a plain string.
class Category {
  Category({
    required this.id,
    required this.name,
    required this.slug,
    required this.imageUrl,
    required this.count,
  });

  final int id;
  final String name;
  final String slug;
  final String? imageUrl;
  final int count;

  factory Category.fromJson(Map<String, dynamic> json) {
    String? img;
    final image = json['image'];
    if (image is Map) {
      img = image['src']?.toString();
    } else if (image is String && image.isNotEmpty) {
      img = image;
    }

    return Category(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: (json['name'] ?? '').toString(),
      slug: (json['slug'] ?? '').toString(),
      imageUrl: (img != null && img.isNotEmpty) ? img : null,
      count: (json['count'] as num?)?.toInt() ?? 0,
    );
  }
}
