/// A selectable choice within a product option (e.g. "Mild", or a priced
/// add-on like "Plain Basmati Rice (+ $0.79)").
class ProductOptionChoice {
  ProductOptionChoice({
    required this.value,
    required this.label,
    required this.price,
  });

  final String value;
  final String label;
  final double price;

  factory ProductOptionChoice.fromJson(Map<String, dynamic> json) {
    return ProductOptionChoice(
      value: (json['value'] ?? '').toString(),
      label: (json['label'] ?? '').toString(),
      price: (json['price'] as num?)?.toDouble() ?? 0,
    );
  }
}

/// A product add-on option (Special Instructions, Choice of, Add Ons, …),
/// from `ig-app/v1/products/{id}/options`.
///
/// [type] is one of: `text`, `radio`, `checkbox`, `select`.
/// [field] is the exact form field name the order API expects, e.g.
/// `product-options[882][3]` or `special_instructions`.
class ProductOption {
  ProductOption({
    required this.field,
    required this.label,
    required this.type,
    required this.required,
    required this.min,
    required this.max,
    required this.choices,
  });

  final String field;
  final String label;
  final String type;
  final bool required;
  final int min;
  final int max;
  final List<ProductOptionChoice> choices;

  bool get isText => type == 'text';
  bool get isRadio => type == 'radio';
  bool get isSelect => type == 'select';
  bool get isCheckbox => type == 'checkbox';

  factory ProductOption.fromJson(Map<String, dynamic> json) {
    return ProductOption(
      field: (json['field'] ?? '').toString(),
      label: (json['label'] ?? '').toString(),
      type: (json['type'] ?? 'text').toString(),
      required: json['required'] == true,
      min: (json['min'] as num?)?.toInt() ?? 0,
      max: (json['max'] as num?)?.toInt() ?? 0,
      choices: ((json['choices'] as List?) ?? const [])
          .whereType<Map>()
          .map((e) => ProductOptionChoice.fromJson(e.cast<String, dynamic>()))
          .toList(),
    );
  }
}

/// A user's selection for one option on a cart line — kept on the [CartItem]
/// for display and for the order payload.
class SelectedOption {
  SelectedOption({
    required this.field,
    required this.label,
    required this.valueLabel,
    required this.value,
    required this.price,
  });

  final String field;
  final String label; // option label, e.g. "Choose:"
  final String valueLabel; // chosen text, e.g. "Spicy" / free text
  final Object value; // String, or List<String> for multi-checkbox
  final double price;

  Map<String, dynamic> toJson() => {'field': field, 'value': value};

  /// Full map for local persistence (keeps label + price so the cart renders
  /// without re-fetching).
  Map<String, dynamic> toCache() => {
        'field': field,
        'label': label,
        'value_label': valueLabel,
        'value': value,
        'price': price,
      };

  factory SelectedOption.fromCache(Map<String, dynamic> json) => SelectedOption(
        field: (json['field'] ?? '').toString(),
        label: (json['label'] ?? '').toString(),
        valueLabel: (json['value_label'] ?? '').toString(),
        value: json['value'] is List
            ? (json['value'] as List).map((e) => e.toString()).toList()
            : (json['value'] ?? '').toString(),
        price: (json['price'] as num?)?.toDouble() ?? 0,
      );
}
