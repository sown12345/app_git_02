import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/widgets/image_text_widgets/vertical_image_text.dart';
import 'package:flutter_application_1/utils/constants/image_strings.dart';
import 'package:flutter_application_1/utils/http/http_client.dart';

class THomeCategories extends StatefulWidget {
  final void Function(String id, String title)? onCategoryTap;
  const THomeCategories({super.key, this.onCategoryTap});

  @override
  State<THomeCategories> createState() => _THomeCategoriesState();
}

class _THomeCategoriesState extends State<THomeCategories> {
  List<Map<String, dynamic>> _categories = [];
  bool _isLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final res = await THttpHelper.get('/api/client/categories');
      // Backend may return { ok: true, result: [...] } or a plain list
      List data = [];
      if (res is List) {
        data = res;
      } else if (res is Map &&
          res.containsKey('result') &&
          res['result'] is List) {
        data = res['result'];
      } else if (res is Map && res['data'] is List) {
        data = res['data'];
      } else {
        // unexpected format
        data = [];
      }
      _categories = data.map<Map<String, dynamic>>((e) {
        if (e is Map) return Map<String, dynamic>.from(e);
        return <String, dynamic>{};
      }).toList();
    } catch (e, st) {
      _error = e.toString();
      _categories = [];
      // print to console for debug
      print('[THomeCategories] load error: $e');
      print(st);
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const SizedBox(
        height: 80,
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (_error != null) {
      // fallback: show a simple horizontal list with default categories
      return SizedBox(
        height: 80,
        child: ListView(
          shrinkWrap: true,
          scrollDirection: Axis.horizontal,
          children: const [
            // keep previous static items as fallback
            TVerticalImageText(
              image: TImages.shoeIcon,
              title: 'Shoes',
              onTap: null,
            ),
            TVerticalImageText(
              image: TImages.shoeIcon,
              title: 'Cloths',
              onTap: null,
            ),
            TVerticalImageText(
              image: TImages.shoeIcon,
              title: 'Bags',
              onTap: null,
            ),
            TVerticalImageText(
              image: TImages.shoeIcon,
              title: 'Electronics',
              onTap: null,
            ),
          ],
        ),
      );
    }

    return SizedBox(
      height: 80,
      child: ListView.builder(
        shrinkWrap: true,
        itemCount: _categories.length,
        scrollDirection: Axis.horizontal,
        itemBuilder: (_, index) {
          final cat = _categories[index];
          final id =
              cat['id']?.toString() ?? cat['_id']?.toString() ?? 'cat_$index';
          final title =
              cat['name']?.toString() ?? cat['title']?.toString() ?? 'Category';
          return TVerticalImageText(
            image: TImages.shoeIcon,
            title: title,
            onTap: () {
              if (widget.onCategoryTap != null)
                widget.onCategoryTap!(id, title);
            },
          );
        },
      ),
    );
  }
}
