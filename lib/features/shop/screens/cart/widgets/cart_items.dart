// lib/features/shop/screens/cart/widgets/cart_items.dart
import 'package:flutter/material.dart';
import 'package:flutter_application_1/utils/constants/sizes.dart';
import 'package:flutter_application_1/utils/http/http_client.dart'; // THttpHelper
import 'package:get/get.dart';
import 'package:flutter_application_1/common/widgets/products/cart/cart_item.dart';
import 'package:flutter_application_1/common/widgets/products/cart/add_and_remove_cart.dart';
import 'package:flutter_application_1/common/widgets/products/product_carts/product_price_text.dart';

class TCartItems extends StatefulWidget {
  const TCartItems({super.key, this.showAddRemoveButtons = true});

  final bool showAddRemoveButtons;

  @override
  State<TCartItems> createState() => _TCartItemsState();
}

class _TCartItemsState extends State<TCartItems> {
  bool _loading = true;
  List<Map<String, dynamic>> _items = [];
  // track updating variant ids to disable buttons for that item
  final Set<String> _updatingVariants = {};

  @override
  void initState() {
    super.initState();
    _fetchCart();
  }

  Future<void> _fetchCart() async {
    setState(() => _loading = true);
    try {
      final res = await THttpHelper.get('/client/cart');
      // backend returns { ok: true, result: { items: [...], totalAmount } }
      final result = (res is Map && res.containsKey('result'))
          ? res['result']
          : res;
      final itemsList = result != null && result['items'] is List
          ? result['items'] as List
          : <dynamic>[];
      // normalize to List<Map<String,dynamic>>
      _items = itemsList.map((e) {
        if (e is Map<String, dynamic>) return e;
        if (e is Map) return Map<String, dynamic>.from(e);
        return <String, dynamic>{};
      }).toList();
    } catch (e) {
      debugPrint('fetchCart error: $e');
      Get.snackbar('Lỗi', 'Không tải được giỏ hàng');
      _items = [];
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _updateQuantity(Map<String, dynamic> item, int newQty) async {
    if (newQty < 1) {
      await _removeItem(item);
      return;
    }

    final variantId = _extractVariantId(item);
    if (variantId == null) return;

    _updatingVariants.add(variantId);
    setState(() {});

    try {
      await THttpHelper.post(
        '/client/cart/add',
        body: {
          'productId': _extractProductId(item),
          'productItemId': variantId,
          'quantity': newQty,
        },
      );
      // refresh list
      await _fetchCart();
    } catch (e) {
      debugPrint('updateQuantity error: $e');
      Get.snackbar('Lỗi', 'Cập nhật số lượng thất bại');
    } finally {
      _updatingVariants.remove(variantId);
      setState(() {});
    }
  }

  Future<void> _removeItem(Map<String, dynamic> item) async {
    final variantId = _extractVariantId(item);
    if (variantId == null) return;

    _updatingVariants.add(variantId);
    setState(() {});

    try {
      await THttpHelper.delete(
        '/client/cart/item',
        body: {'productItemId': variantId},
      );
      await _fetchCart();
    } catch (e) {
      debugPrint('removeItem error: $e');
      Get.snackbar('Lỗi', 'Xóa sản phẩm thất bại');
    } finally {
      _updatingVariants.remove(variantId);
      setState(() {});
    }
  }

  String? _extractVariantId(Map<String, dynamic> item) {
    // backend shape: item['variant']?['_id']
    try {
      final variant = item['variant'];
      if (variant is Map && variant.containsKey('_id'))
        return variant['_id']?.toString();
    } catch (_) {}
    // fallback: maybe item['_rowId'] or variantId at root (not ideal)
    return null;
  }

  String? _extractProductId(Map<String, dynamic> item) {
    try {
      final product = item['product'];
      if (product is Map && product.containsKey('_id'))
        return product['_id']?.toString();
    } catch (_) {}
    return null;
  }

  int _lineAmount(Map<String, dynamic> item) {
    // backend provides 'lineAmount' or unitPrice * quantity
    try {
      if (item.containsKey('lineAmount')) {
        final v = item['lineAmount'];
        if (v is num) return v.toInt();
        return int.parse(v.toString());
      }
      final unit = item['unitPrice'] ?? (item['product']?['price'] ?? 0);
      final qty = item['quantity'] ?? 0;
      final u = unit is num ? unit.toInt() : int.parse(unit.toString());
      final q = qty is num ? qty.toInt() : int.parse(qty.toString());
      return u * q;
    } catch (_) {
      return 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());

    if (_items.isEmpty) {
      return Center(
        child: Text(
          'Giỏ hàng trống',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      );
    }

    return Column(
      children: [
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          separatorBuilder: (_, __) =>
              const SizedBox(height: TSizes.spaceBtwSections),
          itemCount: _items.length,
          itemBuilder: (_, index) {
            final item = _items[index];
            final qty = (item['quantity'] is num)
                ? (item['quantity'] as num).toInt()
                : int.tryParse(item['quantity']?.toString() ?? '0') ?? 0;
            final variantId = _extractVariantId(item);
            final isUpdating =
                variantId != null && _updatingVariants.contains(variantId);
            return Column(
              children: [
                TCartItem(item: item, onDelete: () => _removeItem(item)),
                if (widget.showAddRemoveButtons)
                  const SizedBox(height: TSizes.spaceBtwItems),
                if (widget.showAddRemoveButtons)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const SizedBox(width: 70),
                          // Disable callbacks when updating
                          TProductQuantityWithAddAndRemoveButton(
                            quantity: qty,
                            onIncrease: isUpdating
                                ? () {}
                                : () => _updateQuantity(item, qty + 1),
                            onDecrease: isUpdating
                                ? () {}
                                : () => _updateQuantity(item, qty - 1),
                          ),
                        ],
                      ),
                      TProductPriceText(price: _lineAmount(item)),
                    ],
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: 12),
        // Footer: total
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          child: Align(
            alignment: Alignment.centerRight,
            child: Text(
              'Tổng: ${_items.fold<int>(0, (s, it) {
                try {
                  if (it is Map<String, dynamic>) {
                    final la = it['lineAmount'] ?? 0;
                    final value = la is num ? la.toInt() : int.tryParse(la.toString()) ?? 0;
                    return s + value;
                  }
                  return s;
                } catch (_) {
                  return s;
                }
              })} đ',
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
        ),
      ],
    );
  }
}
