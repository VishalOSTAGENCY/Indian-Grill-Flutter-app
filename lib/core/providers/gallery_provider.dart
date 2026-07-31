import 'package:flutter/foundation.dart';

import '../models/gallery_item.dart';
import '../repository/content_repository.dart';
import '../services/api_exception.dart';
import 'view_state.dart';

/// Loads gallery images and supports filtering by gallery category.
class GalleryProvider extends ChangeNotifier {
  GalleryProvider(this._repo);

  final ContentRepository _repo;

  ViewStatus status = ViewStatus.idle;
  GalleryData? data;
  String? error;
  String? activeCategory; // slug, null = all

  Future<void> load({String? category, bool refresh = false}) async {
    if (data != null && !refresh && category == activeCategory) return;
    activeCategory = category;
    status = ViewStatus.loading;
    error = null;
    notifyListeners();
    try {
      data = await _repo.gallery(category: category);
      status = ViewStatus.success;
    } catch (e) {
      error = ApiException.from(e).message;
      status = ViewStatus.error;
    }
    notifyListeners();
  }
}
