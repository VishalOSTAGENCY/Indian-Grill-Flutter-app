import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/models/product_option.dart';
import '../../../core/theme/app_theme.dart';

/// Result of the user's current option selections.
class OptionsState {
  OptionsState({required this.selected, required this.valid, required this.addonPrice});
  final List<SelectedOption> selected;
  final bool valid;
  final double addonPrice;
}

/// Renders a product's add-on options natively (text / radio / checkbox /
/// dropdown) and reports the selection + validity + add-on price as it changes.
class ProductOptionsSelector extends StatefulWidget {
  const ProductOptionsSelector({
    super.key,
    required this.options,
    required this.currencySymbol,
    required this.onChanged,
  });

  final List<ProductOption> options;
  final String currencySymbol;
  final ValueChanged<OptionsState> onChanged;

  @override
  State<ProductOptionsSelector> createState() => _ProductOptionsSelectorState();
}

class _ProductOptionsSelectorState extends State<ProductOptionsSelector> {
  // field -> value: String (text/radio/select) or Set<String> (checkbox).
  final Map<String, dynamic> _sel = {};

  @override
  void initState() {
    super.initState();
    for (final o in widget.options) {
      if (o.isCheckbox) _sel[o.field] = <String>{};
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _report());
  }

  void _report() {
    final selected = <SelectedOption>[];
    var addon = 0.0;
    var valid = true;

    for (final o in widget.options) {
      if (o.isText) {
        final txt = (_sel[o.field] as String?)?.trim() ?? '';
        if (o.required && txt.isEmpty) valid = false;
        if (txt.isNotEmpty) {
          selected.add(SelectedOption(
              field: o.field, label: o.label, valueLabel: txt, value: txt, price: 0));
        }
      } else if (o.isRadio || o.isSelect) {
        final v = _sel[o.field] as String?;
        if (o.required && (v == null || v.isEmpty)) valid = false;
        if (v != null && v.isNotEmpty) {
          final c = o.choices.firstWhere((c) => c.value == v,
              orElse: () => ProductOptionChoice(value: v, label: v, price: 0));
          addon += c.price;
          selected.add(SelectedOption(
              field: o.field, label: o.label, valueLabel: c.label, value: v, price: c.price));
        }
      } else if (o.isCheckbox) {
        final set = (_sel[o.field] as Set<String>?) ?? {};
        if (o.required && set.isEmpty) valid = false;
        if (o.min > 0 && set.length < o.min) valid = false; // min cardinality
        if (o.max > 0 && set.length > o.max) valid = false; // max cardinality
        if (set.isNotEmpty) {
          final chosen = o.choices.where((c) => set.contains(c.value)).toList();
          final price = chosen.fold<double>(0, (s, c) => s + c.price);
          addon += price;
          selected.add(SelectedOption(
            field: o.field,
            label: o.label,
            valueLabel: chosen.map((c) => c.label).join(', '),
            value: set.length == 1 ? set.first : set.toList(),
            price: price,
          ));
        }
      }
    }
    widget.onChanged(OptionsState(selected: selected, valid: valid, addonPrice: addon));
  }

  void _set(String field, dynamic value) {
    setState(() => _sel[field] = value);
    _report();
  }

  String _priceTag(double p) =>
      p > 0 ? '  +${widget.currencySymbol}${p.toStringAsFixed(2)}' : '';

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: widget.options.map(_buildOption).toList(),
    );
  }

  Widget _buildOption(ProductOption o) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(o.label, style: AppTheme.heading(fontSize: 15)),
              if (o.required)
                const Text(' *', style: TextStyle(color: AppColors.error)),
            ],
          ),
          if (_checkboxHint(o) != null)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(_checkboxHint(o)!,
                  style:
                      const TextStyle(color: AppColors.textMuted, fontSize: 12)),
            ),
          const SizedBox(height: 8),
          if (o.isText) _text(o),
          if (o.isRadio) ..._radios(o),
          if (o.isCheckbox) ..._checks(o),
          if (o.isSelect) _select(o),
        ],
      ),
    );
  }

  Widget _text(ProductOption o) => TextField(
        minLines: 1,
        maxLines: 3,
        onChanged: (v) => _set(o.field, v),
        decoration: const InputDecoration(hintText: 'Optional…', isDense: true),
      );

  List<Widget> _radios(ProductOption o) {
    final v = _sel[o.field] as String?;
    return o.choices.map((c) {
      final selected = v == c.value;
      return InkWell(
        onTap: () => _set(o.field, c.value),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              Icon(
                selected
                    ? Icons.radio_button_checked
                    : Icons.radio_button_unchecked,
                color: selected ? AppColors.gold : AppColors.textMuted,
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(child: Text('${c.label}${_priceTag(c.price)}')),
            ],
          ),
        ),
      );
    }).toList();
  }

  String? _checkboxHint(ProductOption o) {
    if (!o.isCheckbox) return null;
    if (o.min > 0 && o.max > 0) {
      return o.min == o.max ? 'Choose ${o.min}' : 'Choose ${o.min}–${o.max}';
    }
    if (o.max > 0) return 'Choose up to ${o.max}';
    if (o.min > 0) return 'Choose at least ${o.min}';
    return null;
  }

  List<Widget> _checks(ProductOption o) {
    final set = (_sel[o.field] as Set<String>?) ?? {};
    final atMax = o.max > 0 && set.length >= o.max;
    return o.choices.map((c) {
      final checked = set.contains(c.value);
      // At the max, block adding more (but still allow un-checking).
      final disabled = atMax && !checked;
      void toggle() {
        final next = Set<String>.from(set);
        checked ? next.remove(c.value) : next.add(c.value);
        _set(o.field, next);
      }

      return InkWell(
        onTap: disabled ? null : toggle,
        child: Opacity(
          opacity: disabled ? 0.4 : 1,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Row(
              children: [
                Checkbox(
                  value: checked,
                  activeColor: AppColors.gold,
                  onChanged: disabled ? null : (_) => toggle(),
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                Expanded(child: Text('${c.label}${_priceTag(c.price)}')),
              ],
            ),
          ),
        ),
      );
    }).toList();
  }

  Widget _select(ProductOption o) {
    final v = _sel[o.field] as String?;
    return DropdownButtonFormField<String>(
      initialValue: v,
      isExpanded: true,
      decoration: const InputDecoration(isDense: true),
      hint: const Text('Select…'),
      items: o.choices
          .map((c) => DropdownMenuItem(
              value: c.value, child: Text('${c.label}${_priceTag(c.price)}')))
          .toList(),
      onChanged: (val) => _set(o.field, val),
    );
  }
}
