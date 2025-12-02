import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/widgets/chips/choice_chip.dart';
import 'package:flutter_application_1/common/widgets/images/t_rounded_container.dart';
import 'package:flutter_application_1/common/widgets/products/product_carts/product_price_text.dart';
import 'package:flutter_application_1/common/widgets/texts/product_title_text.dart';
import 'package:flutter_application_1/common/widgets/texts/section_heading.dart';
import 'package:flutter_application_1/utils/constants/colors.dart';
import 'package:flutter_application_1/utils/constants/sizes.dart';
import 'package:flutter_application_1/utils/helpers/helper_functions.dart';

class TProductAttribures extends StatefulWidget {
  final Map<String, dynamic>? product;
  final String? selectedVariantId;
  final void Function(String? variantId)? onVariantChanged;

  const TProductAttribures({
    super.key,
    this.product,
    this.selectedVariantId,
    this.onVariantChanged,
  });

  @override
  State<TProductAttribures> createState() => _TProductAttriburesState();
}

class _TProductAttriburesState extends State<TProductAttribures> {
  String? _selectedColor;
  String? _selectedSize;
  String? _selectedVariantId;

  List<Map<String, dynamic>> get _variants {
    final p = widget.product;
    if (p == null) return [];
    final raw = p['variants'] ?? p['productItems'] ?? p['items'] ?? [];
    if (raw is List) {
      return raw.whereType<Map<String, dynamic>>().toList();
    }
    return [];
  }

  @override
  void initState() {
    super.initState();
    _selectedVariantId = widget.selectedVariantId;
    if (_selectedVariantId != null) {
      final v = _findVariantById(_selectedVariantId!);
      if (v != null) {
        _selectedColor = _string(v['color']);
        _selectedSize = _string(v['size']);
      }
    }
  }

  String _string(dynamic v) => v?.toString() ?? '';

  Map<String, dynamic>? _findVariantById(String id) {
    try {
      return _variants.firstWhere(
        (v) => (_string(v['_id']) == id || _string(v['id']) == id),
      );
    } catch (_) {
      return null;
    }
  }

  Map<String, dynamic>? _findMatchingVariant() {
    if (_variants.isEmpty) return null;
    if (_selectedColor != null && _selectedSize != null) {
      try {
        return _variants.firstWhere(
          (v) =>
              _string(v['color']) == _selectedColor &&
              _string(v['size']) == _selectedSize,
        );
      } catch (_) {}
    }
    if (_selectedColor != null) {
      try {
        return _variants.firstWhere(
          (v) => _string(v['color']) == _selectedColor,
        );
      } catch (_) {}
    }
    if (_selectedSize != null) {
      try {
        return _variants.firstWhere((v) => _string(v['size']) == _selectedSize);
      } catch (_) {}
    }
    return null;
  }

  List<String> _uniqueColors() {
    final set = <String>{};
    for (final v in _variants) {
      final c = _string(v['color']);
      if (c.isNotEmpty) set.add(c);
    }
    return set.toList();
  }

  List<String> _uniqueSizes() {
    final set = <String>{};
    for (final v in _variants) {
      final s = _string(v['size']);
      if (s.isNotEmpty) set.add(s);
    }
    return set.toList();
  }

  int _displayPrice() {
    final matched =
        _findMatchingVariant() ?? _findVariantById(_selectedVariantId ?? '');
    if (matched != null && matched.isNotEmpty) {
      final unit =
          matched['unitPrice'] ??
          matched['price'] ??
          matched['salePrice'] ??
          matched['priceDiff'] ??
          0;
      if (unit is num) return unit.toInt();
      return int.tryParse(unit?.toString() ?? '0') ?? 0;
    }
    final p = widget.product;
    final base = p?['price'] ?? p?['salePrice'] ?? 0;
    if (base is num) return base.toInt();
    return int.tryParse(base?.toString() ?? '0') ?? 0;
  }

  String _stockStatus() {
    final matched =
        _findMatchingVariant() ?? _findVariantById(_selectedVariantId ?? '');
    if (matched != null && matched.isNotEmpty) {
      final s =
          matched['stock'] ??
          matched['quantity'] ??
          matched['available'] ??
          null;
      if (s is num) return (s > 0) ? 'Còn hàng' : 'Hết hàng';
      if (s != null) {
        final n = int.tryParse(s.toString());
        if (n != null) return (n > 0) ? 'Còn hàng' : 'Hết hàng';
      }
    }
    final p = widget.product;
    final s = p?['stock'] ?? p?['quantity'] ?? null;
    if (s is num) return (s > 0) ? 'Còn hàng' : 'Hết hàng';
    if (s != null) {
      final n = int.tryParse(s.toString());
      if (n != null) return (n > 0) ? 'Còn hàng' : 'Hết hàng';
    }
    return 'Không xác định';
  }

  void _onColorSelected(String color) {
    setState(() {
      _selectedColor = color;
      final m = _findMatchingVariant();
      _selectedVariantId = m != null
          ? (_string(m['_id']).isNotEmpty
                ? _string(m['_id'])
                : _string(m['id']))
          : null;
    });
    widget.onVariantChanged?.call(_selectedVariantId);
  }

  void _onSizeSelected(String size) {
    setState(() {
      _selectedSize = size;
      final m = _findMatchingVariant();
      _selectedVariantId = m != null
          ? (_string(m['_id']).isNotEmpty
                ? _string(m['_id'])
                : _string(m['id']))
          : null;
    });
    widget.onVariantChanged?.call(_selectedVariantId);
  }

  @override
  Widget build(BuildContext context) {
    final dark = THelperFunctions.isDarkMode(context);
    final colors = _uniqueColors();
    final sizes = _uniqueSizes();
    final price = _displayPrice();
    final stock = _stockStatus();

    return Column(
      children: [
        // Selected Attribute Pricing & Description
        TRoundedContainer(
          padding: const EdgeInsets.all(TSizes.sm),
          backgroundColor: dark ? TColors.darkerGrey : TColors.grey,
          child: Column(
            children: [
              Row(
                children: [
                  const TSectionHeading(
                    title: 'Biến thể',
                    showActionButton: false,
                  ),
                  const SizedBox(width: TSizes.spaceBtwItems),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const SizedBox(width: 4),
                          const Text(
                            'Giá: ',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                          TProductPriceText(price: price),
                        ],
                      ),
                      Row(
                        children: [
                          const Text(
                            'Hàng hóa: ',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                          Text(
                            stock,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: TSizes.spaceBtwItems),
              TProductTitleText(
                title:
                    widget.product?['shortDescription']?.toString() ??
                    widget.product?['description']?.toString() ??
                    'Một đoạn mô tả sản phẩm ngắn',
                smallSize: true,
                maxLines: 4,
              ),
            ],
          ),
        ),
        const SizedBox(height: TSizes.spaceBtwItems),

        if (colors.isNotEmpty) ...[
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const TSectionHeading(title: 'Màu sắc'),
              const SizedBox(height: TSizes.spaceBtwItems / 2),
              Wrap(
                spacing: 8,
                children: colors.map((c) {
                  final selected = c == _selectedColor;
                  return TChoiceChip(
                    text: c,
                    selected: selected,
                    onSelected: (_) => _onColorSelected(c),
                  );
                }).toList(),
              ),
            ],
          ),
          const SizedBox(height: TSizes.spaceBtwItems),
        ],

        if (sizes.isNotEmpty) ...[
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const TSectionHeading(title: 'Kích thước'),
              const SizedBox(height: TSizes.spaceBtwItems / 2),
              Wrap(
                spacing: 8,
                children: sizes.map((s) {
                  final selected = s == _selectedSize;
                  return TChoiceChip(
                    text: s,
                    selected: selected,
                    onSelected: (_) => _onSizeSelected(s),
                  );
                }).toList(),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
