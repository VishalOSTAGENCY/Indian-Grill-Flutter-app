import 'package:flutter/foundation.dart';

import '../models/restaurant_info.dart';
import '../repository/content_repository.dart';
import '../services/api_exception.dart';
import 'view_state.dart';

/// Loads and caches the restaurant info (used by About, Contact, Drawer).
class InfoProvider extends ChangeNotifier {
  InfoProvider(this._repo);

  final ContentRepository _repo;

  ViewStatus status = ViewStatus.idle;
  RestaurantInfo? info;
  String? error;

  Future<void> load({bool refresh = false}) async {
    if (info != null && !refresh) return;
    if (status.isLoading) return;
    status = ViewStatus.loading;
    error = null;
    notifyListeners();
    try {
      info = await _repo.info();
      status = ViewStatus.success;
    } catch (e) {
      error = ApiException.from(e).message;
      status = ViewStatus.error;
    }
    notifyListeners();
  }
}
