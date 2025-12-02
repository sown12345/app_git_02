import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/widgets/texts/section_heading.dart';
import 'package:flutter_application_1/features/shop/screens/product_details/widgets/bottom_add_to_cart.dart';
import 'package:flutter_application_1/features/shop/screens/product_details/widgets/product_attribure.dart';
import 'package:flutter_application_1/features/shop/screens/product_details/widgets/product_detail_images_slider.dart';
import 'package:flutter_application_1/features/shop/screens/product_details/widgets/product_meta_data.dart';
import 'package:flutter_application_1/features/shop/screens/product_details/widgets/rating_and_share.dart';
import 'package:flutter_application_1/utils/constants/sizes.dart';
import 'package:iconsax/iconsax.dart';
import 'package:readmore/readmore.dart';

class ProductDetailScreen extends StatefulWidget {
  final Map<String, dynamic>? product;
  const ProductDetailScreen({super.key, this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  String? _selectedVariantId;

  void _onVariantChanged(String? variantId) {
    setState(() => _selectedVariantId = variantId);
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    return Scaffold(
      bottomNavigationBar: TBottomAddToCart(
        product: product,
        selectedVariantId: _selectedVariantId,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            ///Product Image Slider - pass product so slider can show real images
            TProductImageSlider(product: product),

            ///Product Details
            Padding(
              padding: EdgeInsets.only(
                right: TSizes.defaultSpace,
                left: TSizes.defaultSpace,
                bottom: TSizes.defaultSpace,
              ),
              child: Column(
                children: [
                  ///Rating & Share
                  const TRatingAndShare(),

                  ///Price, Title, Stock, Brand
                  TProductMetaData(
                    product: product,
                    selectedVariantId: _selectedVariantId,
                  ),

                  ///Attribute (variants) - notify parent via callback
                  TProductAttribures(
                    product: product,
                    selectedVariantId: _selectedVariantId,
                    onVariantChanged: _onVariantChanged,
                  ),
                  const SizedBox(height: TSizes.spaceBtwSections),

                  ///Checkout Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {},
                      child: const Text('Xem thêm'),
                    ),
                  ),
                  const SizedBox(height: TSizes.spaceBtwSections),

                  ///Description
                  const TSectionHeading(
                    title: 'Mô tả',
                    showActionButton: false,
                  ),
                  const SizedBox(height: TSizes.spaceBtwItems),
                  ReadMoreText(
                    product?['description']?.toString() ??
                        'Day la mo ta san pham dai oi la dai',
                    trimLines: 2,
                    trimMode: TrimMode.Line,
                    trimCollapsedText: 'Nhiều hơn',
                    trimExpandedText: 'Ít lại',
                    moreStyle: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                    lessStyle: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),

                  ///Reviews
                  const Divider(),
                  const SizedBox(height: TSizes.spaceBtwItems),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const TSectionHeading(
                        title: 'Review(199)',
                        showActionButton: false,
                      ),
                      IconButton(
                        onPressed: () {},
                        icon: const Icon(Iconsax.arrow_right_3, size: 18),
                      ),
                    ],
                  ),
                  const SizedBox(height: TSizes.spaceBtwSections),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
