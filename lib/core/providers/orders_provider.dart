import 'package:flutter/foundation.dart';

import '../models/order.dart';
import '../repository/order_repository.dart';
import '../services/api_exception.dart';
import 'view_state.dart';

/// Order history for the authenticated user.
class OrdersProvider extends ChangeNotifier {
  OrdersProvider(this._repo);

  final OrderRepository _repo;

  ViewStatus status = ViewStatus.idle;
  final List<CustomerOrder> orders = [];
  String? error;

  int _page = 1;
  int _totalPages = 1;
  bool get hasMore => _page < _totalPages;

  /// Pagination footer state for the orders list.
  bool loadingMore = false;
  String? loadMoreError;

  Future<void> load({bool refresh = false}) async {
    if (status.isLoading) return;
    if (orders.isNotEmpty && !refresh) return;
    _page = 1;
    orders.clear();
    status = ViewStatus.loading;
    error = null;
    notifyListeners();
    try {
      final result = await _repo.history(page: 1);
      orders.addAll(result.items);
      _totalPages = result.totalPages;
      status = ViewStatus.success;
    } catch (e) {
      error = ApiException.from(e).message;
      status = ViewStatus.error;
    }
    notifyListeners();
  }

  Future<void> loadMore() async {
    if (!hasMore || status.isLoading || loadingMore) return;
    loadingMore = true;
    loadMoreError = null;
    notifyListeners();
    try {
      final next = _page + 1;
      final result = await _repo.history(page: next);
      orders.addAll(result.items);
      _page = next;
      _totalPages = result.totalPages;
    } catch (e) {
      loadMoreError = ApiException.from(e).message;
    } finally {
      loadingMore = false;
      notifyListeners();
    }
  }

  /// Reset on logout.
  void clear() {
    orders.clear();
    status = ViewStatus.idle;
    _page = 1;
    _totalPages = 1;
    loadingMore = false;
    loadMoreError = null;
    notifyListeners();
  }
}
