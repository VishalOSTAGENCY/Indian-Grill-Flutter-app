import 'package:flutter_test/flutter_test.dart';
import 'package:restaurant_mobile_app/core/models/cart_item.dart';
import 'package:restaurant_mobile_app/core/models/product.dart';
import 'package:restaurant_mobile_app/core/models/product_option.dart';
import 'package:restaurant_mobile_app/core/utils/money.dart';

void main() {
  group('Money', () {
    test('converts minor-unit string to amount', () {
      expect(Money.fromMinor('1599'), 15.99);
      expect(Money.fromMinor('200'), 2.00);
      expect(Money.fromMinor(null), 0);
    });

    test('formats with symbol', () {
      expect(Money.format(15.99), '\$15.99');
      expect(Money.formatMinor('1599'), '\$15.99');
    });
  });

  group('Product.fromJson', () {
    final json = {
      'id': 1791,
      'name': 'GOAT PALAK',
      'description': 'Goat cubes cooked with creamed spinach',
      'short_description': 'Goat cubes cooked with creamed spinach',
      'images': [
        {'src': 'http://localhost/indian-grill/wp-content/uploads/goat.jpg'}
      ],
      'prices': {
        'price': '1599',
        'currency_minor_unit': 2,
        'currency_symbol': '\$'
      },
      'is_in_stock': true,
      'categories': [
        {'id': 64}
      ],
    };

    test('parses fields and price', () {
      final p = Product.fromJson(json);
      expect(p.id, 1791);
      expect(p.name, 'GOAT PALAK');
      expect(p.price, 15.99);
      expect(p.formattedPrice, '\$15.99');
      expect(p.inStock, true);
      expect(p.categoryIds, [64]);
      expect(p.imageUrl, isNotNull);
    });
  });

  group('CartItem', () {
    test('line total = price * quantity', () {
      final p = Product.fromJson({
        'id': 1,
        'name': 'X',
        'description': '',
        'short_description': '',
        'images': [],
        'prices': {'price': '500', 'currency_minor_unit': 2, 'currency_symbol': '\$'},
        'is_in_stock': true,
        'categories': [],
      });
      final item = CartItem(product: p, quantity: 3);
      expect(item.lineTotal, 15.0);
      expect(item.toOrderItemJson(), {'product_id': 1, 'quantity': 3});
    });

    test('toCache/fromCache round-trips product, quantity and options', () {
      final p = Product.fromJson({
        'id': 882,
        'name': 'Rice',
        'description': 'Basmati',
        'short_description': 'Basmati',
        'images': [
          {'src': 'http://x/rice.jpg'}
        ],
        'prices': {'price': '299', 'currency_minor_unit': 2, 'currency_symbol': '\$'},
        'is_in_stock': true,
        'categories': [
          {'id': 64}
        ],
        'has_options': true,
      });
      final item = CartItem(
        product: p,
        quantity: 2,
        options: [
          SelectedOption(
            field: 'product-options[882][3]',
            label: 'Add Ons:',
            valueLabel: 'Plain Basmati Rice',
            value: 'plain-basmati-rice',
            price: 0.79,
          ),
        ],
      );

      final restored = CartItem.fromCache(item.toCache());

      expect(restored.product.id, 882);
      expect(restored.product.name, 'Rice');
      expect(restored.product.price, 2.99);
      expect(restored.product.hasOptions, true);
      expect(restored.quantity, 2);
      expect(restored.options.length, 1);
      expect(restored.options.first.field, 'product-options[882][3]');
      expect(restored.options.first.valueLabel, 'Plain Basmati Rice');
      expect(restored.options.first.price, 0.79);
      expect(restored.addonPrice, 0.79);
      expect(restored.lineTotal, closeTo((2.99 + 0.79) * 2, 1e-9));
      expect(restored.signature, item.signature);
    });
  });
}
