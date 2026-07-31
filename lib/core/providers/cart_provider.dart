import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../models/cart_item.dart';
import '../models/product.dart';
import '../models/product_option.dart';
import '../services/storage_service.dart';

/// Client-side cart. Lines are keyed by product + chosen options, so the same
/// dish with different options stays separate. Sent to the orders API at checkout.
///
/// The cart is persisted to [StorageService] (prefs) after every change and
/// restored on construction, so it survives app restarts.
class CartProvider extends ChangeNotifier {
  CartProvider(this._storage) {
    _restore();
  }

  final StorageService _storage;
  static const _kCart = 'cart_items';

  final List<CartItem> _items = [];

  void _restore() {
    final raw = _storage.getString(_kCart);
    if (raw == null || raw.isEmpty) return;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        _items.addAll(decoded
            .whereType<Map>()
            .map((e) => CartItem.fromCache(e.cast<String, dynamic>())));
      }
    } catch (_) {
      // Corrupt/incompatible cache — start with an empty cart.
    }
  }

  void _persist() {
    // Fire-and-forget; the in-memory list is the source of truth for the UI.
    _storage.setString(
      _kCart,
      jsonEncode(_items.map((i) => i.toCache()).toList()),
    );
  }

  List<CartItem> get items => List.unmodifiable(_items);
  bool get isEmpty => _items.isEmpty;

  int get itemCount => _items.fold(0, (sum, i) => sum + i.quantity);

  double get subtotal => _items.fold(0, (sum, i) => sum + i.lineTotal);

  /// Total quantity of a product across all lines (for the product card badge).
  int quantityOf(int productId) {
    var n = 0;
    for (final i in _items) {
      if (i.product.id == productId) n += i.quantity;
    }
    return n;
  }

  void add(
    Product product, {
    int quantity = 1,
    List<SelectedOption> options = const [],
  }) {
    final item = CartItem(product: product, quantity: quantity, options: options);
    final idx = _items.indexWhere((i) => i.signature == item.signature);
    if (idx >= 0) {
      _items[idx].quantity += quantity;
    } else {
      _items.add(item);
    }
    _persist();
    notifyListeners();
  }

  void setQuantityAt(int index, int quantity) {
    if (index < 0 || index >= _items.length) return;
    if (quantity <= 0) {
      _items.removeAt(index);
    } else {
      _items[index].quantity = quantity;
    }
    _persist();
    notifyListeners();
  }

  void incrementAt(int index) =>
      setQuantityAt(index, (index >= 0 && index < _items.length)
          ? _items[index].quantity + 1
          : 0);

  void decrementAt(int index) =>
      setQuantityAt(index, (index >= 0 && index < _items.length)
          ? _items[index].quantity - 1
          : 0);

  void removeAt(int index) {
    if (index < 0 || index >= _items.length) return;
    _items.removeAt(index);
    _persist();
    notifyListeners();
  }

  void clear() {
    _items.clear();
    _persist();
    notifyListeners();
  }
}
