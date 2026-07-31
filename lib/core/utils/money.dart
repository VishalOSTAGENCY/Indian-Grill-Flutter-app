/// Helpers for the WooCommerce Store API money format, where prices arrive as
/// integer strings in the currency's minor unit (e.g. `"1599"` with
/// `currency_minor_unit: 2` means $15.99).
class Money {
  /// Convert a minor-unit string + minor-unit exponent into a double amount.
  static double fromMinor(Object? raw, {int minorUnit = 2}) {
    if (raw == null) return 0;
    final value = double.tryParse(raw.toString()) ?? 0;
    return value / _pow10(minorUnit);
  }

  /// Format an amount with the given symbol, e.g. `$15.99`.
  static String format(double amount, {String symbol = '\$'}) {
    return '$symbol${amount.toStringAsFixed(2)}';
  }

  /// Format directly from a minor-unit string.
  static String formatMinor(
    Object? raw, {
    int minorUnit = 2,
    String symbol = '\$',
  }) {
    return format(fromMinor(raw, minorUnit: minorUnit), symbol: symbol);
  }

  static int _pow10(int n) {
    var r = 1;
    for (var i = 0; i < n; i++) {
      r *= 10;
    }
    return r;
  }
}
