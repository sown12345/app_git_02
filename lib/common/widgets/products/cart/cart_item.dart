// lib/common/widgets/products/cart/cart_item.dart
import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/widgets/images/t_rounded_image.dart';
import 'package:flutter_application_1/common/widgets/texts/product_title_text.dart';
import 'package:flutter_application_1/common/widgets/texts/t_brand_title_text_with_verify_icon.dart';
import 'package:flutter_application_1/utils/constants/colors.dart';
import 'package:flutter_application_1/utils/constants/image_strings.dart';
import 'package:flutter_application_1/utils/constants/sizes.dart';
import 'package:flutter_application_1/utils/helpers/helper_functions.dart';
import 'package:iconsax/iconsax.dart';

class TCartItem extends StatelessWidget {
  /// Accepts backend item map (no model file required)
  /// If item is null, falls back to the static UI for compatibility.
  const TCartItem({
    super.key,
    this.item,
    this.onDelete,
    this.showPrice = false,
  });

  final Map<String, dynamic>? item;
  final VoidCallback? onDelete;
  final bool showPrice;

  String _string(dynamic v) => v?.toString() ?? '';

  @override
  Widget build(BuildContext context) {
    final dark = THelperFunctions.isDarkMode(context);

    // fallback values (original static)
    String imageUrl = TImages.productImage1;
    String brand = 'Nike';
    String title = 'Quan ao';
    String color = 'Green';
    String size = 'S';

    if (item != null) {
      final product = item!['product'];
      final variant = item!['variant'];
      if (product is Map) {
        title = _string(product['name']);
        // try product image keys
        imageUrl = _string(
          product['image'] ?? product['thumbnail'] ?? TImages.productImage1,
        );
        brand = _string(product['brand'] ?? brand);
      }
      if (variant is Map) {
        color = _string(variant['color'] ?? color);
        size = _string(variant['size'] ?? size);
        // variant may have its own image
        imageUrl = _string(variant['image'] ?? imageUrl);
      }
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        TRoundedImage(
          imageUrl: imageUrl,
          width: 60,
          height: 60,
          padding: EdgeInsets.all(TSizes.sm),
          backgroundColor: dark ? TColors.darkerGrey : TColors.light,
        ),
        const SizedBox(width: TSizes.spaceBtwItems),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TBrandTitleWithVerifiedIcon(title: brand),
              Flexible(child: TProductTitleText(title: title, maxLines: 1)),
              const SizedBox(height: 4),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: 'Color: ',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    TextSpan(
                      text: color,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    const TextSpan(text: '  '),
                    TextSpan(
                      text: 'Size: ',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    TextSpan(
                      text: size,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (onDelete != null) ...[
          const SizedBox(width: TSizes.spaceBtwItems),
          IconButton(
            icon: const Icon(Iconsax.trash, size: 20),
            onPressed: onDelete,
          ),
        ],
      ],
    );
  }
}
