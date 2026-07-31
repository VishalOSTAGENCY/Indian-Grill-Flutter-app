/// One gallery photo + the list of gallery categories, from `ig-app/v1/gallery`.
class GalleryItem {
  GalleryItem({
    required this.id,
    required this.title,
    required this.imageUrl,
    required this.thumbnailUrl,
    required this.categories,
  });

  final int id;
  final String title;
  final String imageUrl;
  final String thumbnailUrl;
  final List<String> categories;

  factory GalleryItem.fromJson(Map<String, dynamic> json) {
    return GalleryItem(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: (json['title'] ?? '').toString(),
      imageUrl: (json['image'] ?? '').toString(),
      thumbnailUrl: (json['thumbnail'] ?? json['image'] ?? '').toString(),
      categories: ((json['categories'] as List?) ?? const [])
          .map((e) => e.toString())
          .toList(),
    );
  }
}

class GalleryCategory {
  GalleryCategory({required this.name, required this.slug, required this.count});

  final String name;
  final String slug;
  final int count;

  factory GalleryCategory.fromJson(Map<String, dynamic> json) {
    return GalleryCategory(
      name: (json['name'] ?? '').toString(),
      slug: (json['slug'] ?? '').toString(),
      count: (json['count'] as num?)?.toInt() ?? 0,
    );
  }
}

/// Combined gallery payload.
class GalleryData {
  GalleryData({required this.categories, required this.images});

  final List<GalleryCategory> categories;
  final List<GalleryItem> images;

  factory GalleryData.fromJson(Map<String, dynamic> json) {
    return GalleryData(
      categories: ((json['categories'] as List?) ?? const [])
          .whereType<Map>()
          .map((e) => GalleryCategory.fromJson(e.cast<String, dynamic>()))
          .toList(),
      images: ((json['images'] as List?) ?? const [])
          .whereType<Map>()
          .map((e) => GalleryItem.fromJson(e.cast<String, dynamic>()))
          .toList(),
    );
  }
}
