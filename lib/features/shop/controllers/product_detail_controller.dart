import 'package:get/get.dart';
import 'package:flutter/foundation.dart';
import '../services/shop_service.dart';

class ProductDetailController extends GetxController {
  static ProductDetailController get to => Get.find();

  final RxBool isLoading = false.obs;
  final Rxn<Map<String, dynamic>> product = Rxn<Map<String, dynamic>>();
  final RxList<Map<String, dynamic>> variants = <Map<String, dynamic>>[].obs;
  final RxList<Map<String, dynamic>> assets = <Map<String, dynamic>>[].obs;
  final RxnString error = RxnString();

  final ShopService _shopService = ShopService();

  Future<void> init({
    Map<String, dynamic>? initialProduct,
    String? productId,
    bool forceRefresh = false,
  }) async {
    // Nếu có initial product và không bắt buộc fetch lại -> dùng luôn
    if (initialProduct != null && initialProduct.isNotEmpty && !forceRefresh) {
      final Map<String, dynamic> prod = Map<String, dynamic>.from(
        initialProduct,
      );
      if (prod.containsKey('_id') && !prod.containsKey('id')) {
        prod['id'] = prod['_id'].toString();
      }
      product.value = prod;

      // Nếu không có productId (UI chỉ truyền object) -> dừng
      if (productId == null) return;

      // Nếu ids khớp và không forceRefresh -> dừng
      final currentId = (prod['id'] ?? prod['_id'])?.toString();
      if (currentId != null && currentId == productId && !forceRefresh) {
        return;
      }
    }

    // Xác định id để fetch
    final idToFetch =
        productId ??
        product.value?['id']?.toString() ??
        product.value?['_id']?.toString();
    if (idToFetch == null || idToFetch.isEmpty) {
      error.value = 'productId không được để trống';
      return;
    }

    isLoading.value = true;
    error.value = null;

    try {
      final Map<String, dynamic> resp = await _shopService.getProductDetail(
        idToFetch,
      );

      if (resp.isEmpty) {
        error.value = 'Không nhận được dữ liệu từ server';
        product.value = null;
        variants.clear();
        assets.clear();
        return;
      }

      // resp có thể là: { product: {...}, variants: [...], assets: [...] }
      // hoặc trực tiếp object product
      Map<String, dynamic> prod = <String, dynamic>{};

      if (resp.containsKey('product')) {
        final p = resp['product'];
        if (p is Map<String, dynamic>) {
          prod = Map<String, dynamic>.from(p);
        } else if (p is Map) {
          // p is Map<dynamic, dynamic>
          prod = Map<String, dynamic>.from(p);
        } else {
          // không phải map -> fallback: convert resp itself
          prod = Map<String, dynamic>.from(resp);
        }
      } else {
        // backend trả trực tiếp object product
        prod = Map<String, dynamic>.from(resp);
      }

      // normalize id
      if (prod.containsKey('_id') && !prod.containsKey('id')) {
        prod['id'] = prod['_id'].toString();
      }

      product.value = prod;

      // Parse variants (nếu có)
      variants.clear();
      final rawVariants = resp['variants'];
      if (rawVariants is List) {
        for (final v in rawVariants) {
          if (v is Map<String, dynamic>) {
            variants.add(Map<String, dynamic>.from(v));
          } else if (v is Map) {
            variants.add(Map<String, dynamic>.from(v));
          }
        }
      }

      // Parse assets (nếu có)
      assets.clear();
      final rawAssets = resp['assets'];
      if (rawAssets is List) {
        for (final a in rawAssets) {
          if (a is Map<String, dynamic>) {
            assets.add(Map<String, dynamic>.from(a));
          } else if (a is Map) {
            assets.add(Map<String, dynamic>.from(a));
          }
        }
      }

      // Nếu không có assets riêng, thử lấy từ product
      if (assets.isEmpty) {
        final dynamic pAssets =
            prod['assets'] ?? prod['images'] ?? prod['imagesData'];
        if (pAssets is List) {
          for (final a in pAssets) {
            if (a is Map<String, dynamic>) {
              assets.add(Map<String, dynamic>.from(a));
            } else if (a is Map) {
              assets.add(Map<String, dynamic>.from(a));
            }
          }
        }
      }
    } catch (e, st) {
      // 'e' là Object, gọi toString() là hợp lệ
      error.value = e.toString();
      if (kDebugMode) {
        print('[ProductDetailController] error: ${e.toString()}');
        print(st);
      }

      product.value = null;
      variants.clear();
      assets.clear();
    } finally {
      isLoading.value = false;
    }
  }

  /// Helper: giá hiển thị
  double? get displayPrice {
    final prod = product.value;
    if (prod == null) return null;

    final dynamic price =
        prod['price'] ?? prod['sellPrice'] ?? prod['defaultPrice'];
    if (price == null) return null;

    return double.tryParse(price.toString());
  }
}
