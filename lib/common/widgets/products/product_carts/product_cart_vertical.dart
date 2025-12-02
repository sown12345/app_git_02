import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:flutter_application_1/common/styles/shadow.dart';
import 'package:flutter_application_1/common/widgets/icons/t_circular_icon.dart';
import 'package:flutter_application_1/common/widgets/images/t_rounded_container.dart';
import 'package:flutter_application_1/common/widgets/images/t_rounded_image.dart';
import 'package:flutter_application_1/common/widgets/products/product_carts/product_price_text.dart';
import 'package:flutter_application_1/common/widgets/texts/product_title_text.dart';
import 'package:flutter_application_1/common/widgets/texts/t_brand_title_text_with_verify_icon.dart';
import 'package:flutter_application_1/features/shop/screens/product_details/product_detail.dart';
import 'package:flutter_application_1/utils/constants/colors.dart';
import 'package:flutter_application_1/utils/constants/image_strings.dart';
import 'package:flutter_application_1/utils/constants/sizes.dart';
import 'package:iconsax/iconsax.dart';

class TProductCardVertical extends StatelessWidget {
  final Map<String, dynamic>? product;
  const TProductCardVertical({super.key, this.product});

  @override
  Widget build(BuildContext context) {
    final bool dark = Theme.of(context).brightness == Brightness.dark;

    /// image
    final images = product?['images'];
    final String imageUrl = (images is List && images.isNotEmpty)
        ? images[0].toString()
        : TImages.productImage1; // <<-- sửa đúng

    /// product name
    final String title = product?['name']?.toString() ?? "Tên sản phẩm";

    /// price (double)
    final double priceValue =
        double.tryParse(product?['price']?.toString() ?? "0") ?? 0;

    return GestureDetector(
      onTap: () {
        Get.to(
          () => const ProductDetailScreen(),
          arguments: {
            'product': product,
            'id': product?['_id']?.toString() ?? product?['id']?.toString(),
          },
        );
      },
      child: Container(
        width: 180,
        padding: const EdgeInsets.all(1),
        decoration: BoxDecoration(
          boxShadow: [TShadowStyle.verticalProductShadow],
          borderRadius: BorderRadius.circular(TSizes.productImageRadius),
          color: dark ? TColors.darkGrey : TColors.white,
        ),
        child: Column(
          children: [
            TRoundedContainer(
              height: 180,
              padding: EdgeInsets.all(TSizes.sm),
              backgroundColor: dark ? TColors.dark : TColors.light,
              child: TRoundedImage(
                width: double.infinity,
                height: 160,
                imageUrl: imageUrl,
                isNetworkImage: imageUrl != TImages.productImage1,
                applyImageRadius: true,
              ),
            ),

            SizedBox(height: TSizes.sm),

            Padding(
              padding: EdgeInsets.symmetric(horizontal: TSizes.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TProductTitleText(title: title),
                  SizedBox(height: TSizes.xs),
                  TProductPriceText(price: priceValue),
                ],
              ),
            ),

            SizedBox(height: TSizes.sm),

            Padding(
              padding: EdgeInsets.symmetric(horizontal: TSizes.sm),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const TBrandTitleWithVerifiedIcon(title: "Thương hiệu"),

                  TCircularIcon(
                    icon: Iconsax.add,
                    onPressed: () {},
                    color: TColors.white,
                    backgroundColor: TColors.primary,
                    size: TSizes.fontSizeMd,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
