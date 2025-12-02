import 'package:flutter/material.dart';
import 'package:flutter_application_1/utils/constants/sizes.dart';
import 'package:flutter_application_1/utils/constants/image_strings.dart';
import 'package:flutter_application_1/utils/helpers/helper_functions.dart';
import 'package:flutter_application_1/common/widgets/images/t_rounded_image.dart';

class TProductImageSlider extends StatefulWidget {
  final Map<String, dynamic>? product;
  const TProductImageSlider({super.key, this.product});

  @override
  State<TProductImageSlider> createState() => _TProductImageSliderState();
}

class _TProductImageSliderState extends State<TProductImageSlider> {
  int _index = 0;
  PageController? _pageController;

  List<String> _images() {
    final p = widget.product;
    if (p == null) return [TImages.productImage1];
    final candidates = <dynamic>[
      p['images'],
      p['gallery'],
      p['media'],
      p['thumbnails'],
      p['imagesUrls'],
      p['image'],
      p['thumbnail'],
    ];
    for (final c in candidates) {
      if (c == null) continue;
      if (c is String) return [c];
      if (c is List) {
        final list = c
            .where((e) => e != null)
            .map((e) => e.toString())
            .toList();
        if (list.isNotEmpty) return list;
      }
      if (c is Map && c['url'] != null) return [c['url'].toString()];
    }
    // fallback
    return [TImages.productImage1];
  }

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final images = _images();
    final dark = THelperFunctions.isDarkMode(context);

    return Column(
      children: [
        SizedBox(
          height: 320,
          child: PageView.builder(
            controller: _pageController,
            itemCount: images.length,
            onPageChanged: (i) => setState(() => _index = i),
            itemBuilder: (_, i) {
              final url = images[i];
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Center(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(TSizes.cardRadiusLg),
                    child: TRoundedImage(
                      imageUrl: url,
                      width: double.infinity,
                      height: 320,
                      padding: EdgeInsets.zero,
                      backgroundColor: dark
                          ? const Color(0xff1f1f1f)
                          : const Color(0xfff5f5f5),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: TSizes.spaceBtwItems / 2),
        // indicators
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(images.length, (i) {
            return AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: _index == i ? 24 : 8,
              height: 8,
              decoration: BoxDecoration(
                color: _index == i
                    ? Theme.of(context).primaryColor
                    : Colors.grey[400],
                borderRadius: BorderRadius.circular(8),
              ),
            );
          }),
        ),
      ],
    );
  }
}
