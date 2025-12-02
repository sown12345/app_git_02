import 'package:get/get.dart';
import 'package:flutter_application_1/utils/http/http_client.dart';
import 'package:flutter_application_1/features/shop/services/shop_service.dart';

class HomeController extends GetxController {
  static HomeController get instance => Get.find();

  final carousalCurrentIndex = 0.obs;
  final products = <Map<String, dynamic>>[].obs;
  final isLoading = false.obs;

  // Search & filter state
  final searchQuery = ''.obs;
  final selectedCategoryId = RxnString();

  @override
  void onInit() {
    super.onInit();
    fetchProducts();
  }

  /// Called by promo slider when page changes (keeps slider control working)
  void updatePageIndicator(int index) {
    carousalCurrentIndex.value = index;
  }

  /// Lấy danh sách sản phẩm từ backend.
  /// - Hỗ trợ nhiều dạng response: List, {result: [...]}, {data: [...]}, ...
  Future<void> fetchProducts({int page = 1, int limit = 20}) async {
    isLoading.value = true;
    try {
      final service = ShopService();
      final res = await service.getProducts(
        page: page,
        limit: limit,
        search: searchQuery.value,
        categoryId: selectedCategoryId.value,
      );

      print(
        '[HomeController] GET -> /api/client/products?page=$page&limit=$limit (search=${searchQuery.value}, category=${selectedCategoryId.value})',
      );
      print('[HomeController] Response runtimeType: ${res.runtimeType}');

      // Trường hợp backend trả List trực tiếp
      if (res is List) {
        products.value = List<Map<String, dynamic>>.from(
          res.map(
            (e) =>
                e is Map ? Map<String, dynamic>.from(e) : <String, dynamic>{},
          ),
        );
        return;
      }

      // Trường hợp backend trả Map (phổ biến nhất)
      if (res is Map) {
        // Trường hợp backend wrapper: { ok: true, result: [...] }
        if (res.containsKey('result') && res['result'] is List) {
          products.value = List<Map<String, dynamic>>.from(
            (res['result'] as List).map(
              (e) =>
                  e is Map ? Map<String, dynamic>.from(e) : <String, dynamic>{},
            ),
          );
          return;
        }

        // Trường hợp dữ liệu nằm trong res['data']
        if (res['data'] is List) {
          products.value = List<Map<String, dynamic>>.from(
            (res['data'] as List).map(
              (e) =>
                  e is Map ? Map<String, dynamic>.from(e) : <String, dynamic>{},
            ),
          );
          return;
        }

        // Trường hợp res['data'] là Map chứa 'products'
        if (res['data'] is Map && res['data']['products'] is List) {
          products.value = List<Map<String, dynamic>>.from(
            (res['data']['products'] as List).map(
              (e) =>
                  e is Map ? Map<String, dynamic>.from(e) : <String, dynamic>{},
            ),
          );
          return;
        }
      }

      print("[HomeController] Unexpected response format: $res");
      products.clear();
    } catch (e, st) {
      products.clear();
      print('[HomeController] fetchProducts error: $e');
      print(st);
    } finally {
      isLoading.value = false;
    }
  }

  /// Search: set query and reload
  Future<void> search(String q) async {
    searchQuery.value = q;
    await fetchProducts();
  }

  /// Select category filter
  Future<void> selectCategory(String? categoryId) async {
    selectedCategoryId.value = categoryId;
    await fetchProducts();
  }

  /// Helper để reload trong UI
  Future<void> refresh() async {
    await fetchProducts();
  }
}
