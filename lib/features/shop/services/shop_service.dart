import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_application_1/utils/http/http_client.dart';

class ShopService {
  ShopService();

  /// Lấy danh sách products
  Future<dynamic> getProducts({
    int page = 1,
    int limit = 20,
    String? search,
    String? categoryId,
  }) async {
    final qp = StringBuffer();
    qp.write('?page=$page&limit=$limit');
    if (search != null && search.isNotEmpty) {
      qp.write('&search=${Uri.encodeQueryComponent(search)}');
    }
    if (categoryId != null && categoryId.isNotEmpty) {
      qp.write('&categoryId=${Uri.encodeQueryComponent(categoryId)}');
    }
    final res = await THttpHelper.get('/api/client/products' + qp.toString());
    return res;
  }

  Future<Map<String, dynamic>> getProductDetail(String productId) async {
    if (productId.isEmpty) {
      throw ArgumentError('productId must not be empty');
    }

    final raw = await THttpHelper.get('/api/client/products/$productId');

    if (raw == null) {
      throw Exception('Empty response from server');
    }

    if (raw is Map<String, dynamic>) {
      return raw;
    }

    // Nếu raw là String (JSON), decode
    if (raw is String) {
      try {
        final decoded = json.decode(raw);
        if (decoded is Map<String, dynamic>) {
          return decoded;
        }
      } catch (e) {
        if (kDebugMode) print('[ShopService] Failed to decode JSON: $e');
        throw Exception('Invalid JSON response');
      }
    }

    // Nếu raw là List hoặc dạng khác, bọc lại
    return {'product': raw};
  }
}
