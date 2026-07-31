import 'package:flutter/foundation.dart';

import '../models/home_data.dart';
import '../models/product.dart';
import '../repository/catalog_repository.dart';
import '../repository/content_repository.dart';
import '../services/api_exception.dart';
import 'view_state.dart';

/// Loads everything the home screen renders: the `/home` payload (banner,
/// category rail, popular) plus a handful of catalogue products used by the
/// "Our Menu" (featured dishes) and "Favorite Delivery" sections — the latter
/// need full [Product] objects so Add-to-Cart works.
class HomeProvider extends ChangeNotifier {
  HomeProvider(this._content, this._catalog);

  final ContentRepository _content;
  final CatalogRepository _catalog;

  ViewStatus status = ViewStatus.idle;
  HomeData? data;
  List<Product> featured = [];
  String? error;

  /// Up to 6 dishes for the "Our Menu" list.
  List<Product> get menuPreview => featured.take(6).toList();

  /// First 3 dishes for the "Favorite Delivery" cards.
  List<Product> get favorites => featured.take(3).toList();

  Future<void> load({bool refresh = false}) async {
    if (status.isLoading) return;
    if (data != null && !refresh) return;
    status = ViewStatus.loading;
    error = null;
    notifyListeners();
    try {
      // Primary content — the home payload. If this fails, the screen errors.
      data = await _content.home();

      // Featured dishes are a best-effort enhancement: if the catalogue
      // endpoint isn't available (e.g. the mu-plugin isn't deployed), the home
      // page still renders with its banner, categories and popular items.
      try {
        final page = await _catalog.products(perPage: 6);
        featured = page.items;
      } catch (_) {
        featured = [];
      }

      status = ViewStatus.success;
    } catch (e) {
      error = ApiException.from(e).message;
      status = ViewStatus.error;
    }
    notifyListeners();
  }
}
