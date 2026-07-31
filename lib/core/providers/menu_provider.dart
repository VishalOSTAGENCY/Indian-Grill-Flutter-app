import 'package:flutter/foundation.dart' hide Category;

import '../config/app_config.dart';
import '../models/category.dart';
import '../models/product.dart';
import '../repository/catalog_repository.dart';
import '../services/api_exception.dart';
import 'view_state.dart';

/// Drives the menu screen: category tabs + a paginated, infinitely-scrolling
/// product list scoped to the selected category (or a search term).
class MenuProvider extends ChangeNotifier {
  MenuProvider(this._repo);

  final CatalogRepository _repo;

  /// Cake categories — excluded from the food menu ("Order Online"), which has
  /// its own dedicated "Our Cakes" tab.
  static const Set<String> cakeCategorySlugs = {
    'cakes',
    'babies',
    'baby-shower',
    'barbie-cakes',
    'birthday-cakes',
    'boys-cake',
    'girls-cake',
    'graduation',
    'wedding-cakes',
  };

  /// Category slugs to hide from this menu's category list (set per use).
  Set<String> hiddenSlugs = {};

  // Categories.
  ViewStatus categoryStatus = ViewStatus.idle;
  List<Category> categories = [];
  Category? selectedCategory;
  String? categoryError;

  // Products (current category / search).
  ViewStatus productStatus = ViewStatus.idle;
  final List<Product> products = [];
  String? productError;
  String? _search;

  /// The active search term, or null when browsing by category.
  String? get searchTerm => _search;

  int _page = 1;
  int _totalPages = 1;
  bool _loadingMore = false;
  bool get hasMore => _page < _totalPages;
  bool get loadingMore => _loadingMore;

  Future<void> loadCategories() async {
    if (categories.isNotEmpty) return;
    categoryStatus = ViewStatus.loading;
    notifyListeners();
    try {
      final all = await _repo.categories();
      categories = hiddenSlugs.isEmpty
          ? all
          : all.where((c) => !hiddenSlugs.contains(c.slug)).toList();
      categoryStatus = ViewStatus.success;
      if (categories.isNotEmpty && selectedCategory == null && _search == null) {
        await selectCategory(categories.first);
      }
    } catch (e) {
      categoryError = ApiException.from(e).message;
      categoryStatus = ViewStatus.error;
    }
    notifyListeners();
  }

  Future<void> selectCategory(Category category) async {
    selectedCategory = category;
    _search = null;
    await _reload();
  }

  Future<void> search(String term) async {
    _search = term.trim().isEmpty ? null : term.trim();
    selectedCategory = null;
    await _reload();
  }

  Future<void> refresh() => _reload();

  Future<void> _reload() async {
    _page = 1;
    _totalPages = 1;
    products.clear();
    productStatus = ViewStatus.loading;
    productError = null;
    notifyListeners();
    try {
      final result = await _repo.products(
        categoryId: selectedCategory?.id,
        search: _search,
        page: 1,
        perPage: AppConfig.defaultPageSize,
      );
      products.addAll(result.items);
      _totalPages = result.totalPages;
      productStatus = ViewStatus.success;
    } catch (e) {
      productError = ApiException.from(e).message;
      productStatus = ViewStatus.error;
    }
    notifyListeners();
  }

  Future<void> loadMore() async {
    if (_loadingMore || !hasMore || productStatus.isLoading) return;
    _loadingMore = true;
    notifyListeners();
    try {
      final next = _page + 1;
      final result = await _repo.products(
        categoryId: selectedCategory?.id,
        search: _search,
        page: next,
        perPage: AppConfig.defaultPageSize,
      );
      products.addAll(result.items);
      _page = next;
      _totalPages = result.totalPages;
    } catch (_) {
      // Keep what we have; the list footer can offer a retry on next scroll.
    }
    _loadingMore = false;
    notifyListeners();
  }
}
