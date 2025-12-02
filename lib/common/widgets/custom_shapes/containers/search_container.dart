import 'package:flutter/material.dart';
import 'package:flutter_application_1/utils/constants/colors.dart';
import 'package:flutter_application_1/utils/constants/sizes.dart';
import 'package:flutter_application_1/utils/device/device_utility.dart';
import 'package:flutter_application_1/utils/helpers/helper_functions.dart';
import 'package:iconsax/iconsax.dart';

class TSearchContainer extends StatelessWidget {
  const TSearchContainer({
    super.key,
    required this.text,
    this.showBorder = true,
    this.icon = Iconsax.search_normal,
    this.showBackground = true,
    this.onTap,
    this.onSearch,
    this.hintText = 'Nhập từ khóa',
    this.useDialog = true,
    this.padding,
  });

  final String text;
  final bool showBorder;
  final IconData icon;
  final bool showBackground;
  final void Function(BuildContext context)? onTap;

  /// Callback when user performs search.
  final void Function(String query)? onSearch;

  /// Hint text shown in the input prompt
  final String hintText;

  /// If true, show dialog to get search text.
  final bool useDialog;

  /// Optional external padding (keeps compatibility with callers using `padding`)
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) {
    final dark = THelperFunctions.isDarkMode(context);
    return GestureDetector(
      onTap: () async {
        // preserve existing onTap behavior if provided
        if (onTap != null) onTap!(context);

        // if onSearch provided, open prompt and call onSearch
        if (onSearch != null && useDialog) {
          String input = '';
          final value = await showDialog<String>(
            context: context,
            builder: (ctx) {
              return AlertDialog(
                title: const Text('Tìm kiếm'),
                content: TextField(
                  autofocus: true,
                  decoration: InputDecoration(hintText: hintText),
                  onChanged: (v) => input = v,
                  onSubmitted: (v) => Navigator.of(ctx).pop(v),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    child: const Text('Hủy'),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(ctx).pop(input),
                    child: const Text('Tìm'),
                  ),
                ],
              );
            },
          );

          if (value != null && value.trim().isNotEmpty) {
            try {
              onSearch!(value.trim());
            } catch (e, st) {
              // swallow errors to avoid crashing UI; log for debug
              print('[TSearchContainer] onSearch error: $e');
              print(st);
            }
          }
        }
      },
      child: Container(
        width: TDeviceUtils.getScreenWidth(context),
        padding:
            padding ??
            const EdgeInsets.symmetric(
              horizontal: TSizes.md,
              vertical: TSizes.sm,
            ),
        decoration: BoxDecoration(
          color: showBackground
              ? (dark ? TColors.dark : TColors.light)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(TSizes.cardRadiusLg),
          border: showBorder ? Border.all(color: TColors.grey) : null,
        ),
        child: Row(
          children: [
            Icon(icon, color: TColors.darkerGrey),
            const SizedBox(width: TSizes.spaceBtwItems),
            Expanded(
              child: Text(text, style: Theme.of(context).textTheme.bodySmall),
            ),
            if (onSearch != null)
              GestureDetector(
                onTap: () async {
                  String input = '';
                  final value = await showDialog<String>(
                    context: context,
                    builder: (ctx) {
                      return AlertDialog(
                        title: const Text('Tìm kiếm'),
                        content: TextField(
                          autofocus: true,
                          decoration: InputDecoration(hintText: hintText),
                          onChanged: (v) => input = v,
                          onSubmitted: (v) => Navigator.of(ctx).pop(v),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(ctx).pop(),
                            child: const Text('Hủy'),
                          ),
                          TextButton(
                            onPressed: () => Navigator.of(ctx).pop(input),
                            child: const Text('Tìm'),
                          ),
                        ],
                      );
                    },
                  );

                  if (value != null && value.trim().isNotEmpty) {
                    try {
                      onSearch!(value.trim());
                    } catch (e, st) {
                      print('[TSearchContainer] onSearch error: $e');
                      print(st);
                    }
                  }
                },
                child: Padding(
                  padding: const EdgeInsets.only(left: 8.0),
                  child: Icon(
                    Iconsax.search_normal,
                    size: 20,
                    color: TColors.darkerGrey,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
