import '../../../utils/http/http_client.dart';

class CartService {
  final _http = THttpHelper.instance;

  Future<dynamic> getCart() async {
    return await _http.get('/api/client/cart');
  }

  Future<dynamic> addToCart({
    required String productId,
    String? productItemId,
    required int quantity,
  }) async {
    return await _http.post('/api/client/cart', {
      'productId': productId,
      if (productItemId != null) 'productItemId': productItemId,
      'quantity': quantity,
    });
  }

  Future<dynamic> updateCartItem({
    required String cartItemId,
    required int quantity,
  }) async {
    return await _http.put('/api/client/cart/$cartItemId', {
      'quantity': quantity,
    });
  }

  Future<dynamic> removeCartItem(String cartItemId) async {
    return await _http.delete('/api/client/cart/$cartItemId');
  }
}
