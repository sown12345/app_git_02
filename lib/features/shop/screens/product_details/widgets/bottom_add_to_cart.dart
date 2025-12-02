import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_application_1/common/widgets/icons/t_circular_icon.dart';
import 'package:flutter_application_1/utils/constants/colors.dart';
import 'package:flutter_application_1/utils/constants/sizes.dart';
import 'package:flutter_application_1/utils/helpers/helper_functions.dart';
import 'package:flutter_application_1/utils/http/http_client.dart'; // THttpHelper
import 'package:iconsax/iconsax.dart';

class TBottomAddToCart extends StatefulWidget {
  final Map<String, dynamic>? product;
  final String? selectedVariantId;
  final void Function()? onAdded; // optional callback after success

  const TBottomAddToCart({
    super.key,
    this.product,
    this.selectedVariantId,
    this.onAdded,
  });

  @override
  State<TBottomAddToCart> createState() => _TBottomAddToCartState();
}

class _TBottomAddToCartState extends State<TBottomAddToCart> {
  int _quantity = 1;
  bool _loading = false;

  String? _productId() {
    final p = widget.product;
    if (p == null) return null;
    return (p['_id'] ?? p['id'] ?? p['productId'])?.toString();
  }

  Future<void> _addToCart() async {
    final pid = _productId();
    if (pid == null) {
      Get.snackbar('Lỗi', 'Không xác định được sản phẩm');
      return;
    }

    setState(() => _loading = true);
    try {
      await THttpHelper.post(
        '/client/cart/add',
        body: {
          'productId': pid,
          'productItemId': widget.selectedVariantId,
          'quantity': _quantity,
        },
      );

      Get.snackbar('Thành công', 'Đã thêm vào giỏ hàng');
      widget.onAdded?.call();
    } catch (e, st) {
      debugPrint('addToCart error: $e\n$st');
      Get.snackbar('Lỗi', 'Thêm vào giỏ hàng thất bại');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _increase() {
    if (_loading) return;
    setState(() => _quantity++);
  }

  void _decrease() {
    if (_loading) return;
    if (_quantity > 1) setState(() => _quantity--);
  }

  @override
  Widget build(BuildContext context) {
    final dark = THelperFunctions.isDarkMode(context);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: TSizes.defaultSpace,
        vertical: TSizes.defaultSpace / 2,
      ),
      decoration: BoxDecoration(
        color: dark ? TColors.darkerGrey : TColors.light,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(TSizes.cardRadiusLg),
          topRight: Radius.circular(TSizes.cardRadiusLg),
        ),
      ),
      child: Row(
        children: [
          // quantity controls
          Expanded(
            child: Row(
              children: [
                GestureDetector(
                  onTap: _decrease,
                  child: TCircularIcon(
                    icon: Iconsax.minus,
                    backgroundColor: TColors.darkGrey,
                    width: 40,
                    height: 40,
                    color: TColors.white,
                  ),
                ),
                const SizedBox(width: TSizes.spaceBtwItems),
                Text(
                  _quantity.toString(),
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(width: TSizes.spaceBtwItems),
                GestureDetector(
                  onTap: _increase,
                  child: TCircularIcon(
                    icon: Iconsax.add,
                    backgroundColor: TColors.black,
                    width: 40,
                    height: 40,
                    color: TColors.white,
                  ),
                ),
                const SizedBox(width: TSizes.spaceBtwItems),
                // optionally show selected variant label (if provided)
                if (widget.selectedVariantId != null)
                  Flexible(
                    child: Text(
                      'Variant: ${widget.selectedVariantId}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
              ],
            ),
          ),

          // Add to cart button
          ElevatedButton(
            onPressed: _loading ? null : _addToCart,
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.all(TSizes.md),
              backgroundColor: TColors.black,
              side: const BorderSide(color: TColors.black),
            ),
            child: _loading
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Text('Thêm vào giỏ hàng'),
          ),
        ],
      ),
    );
  }
}
