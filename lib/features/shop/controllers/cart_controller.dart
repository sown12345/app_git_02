import 'package:get/get.dart';
import '../services/cart_service.dart';

class CartController extends GetxController {
  final CartService _service = CartService();

  var items = [].obs;
  var loading = false.obs;

  Future<void> loadCart() async {
    try {
      loading.value = true;
      final resp = await _service.getCart();
      items.value = resp['items'] ?? [];
    } finally {
      loading.value = false;
    }
  }

  Future<void> addToCart(String productId, {String? productItemId}) async {
    await _service.addToCart(
      productId: productId,
      productItemId: productItemId,
      quantity: 1,
    );
    await loadCart();
  }

  Future<void> updateQuantity(String cartItemId, int qty) async {
    await _service.updateCartItem(cartItemId: cartItemId, quantity: qty);
    await loadCart();
  }

  Future<void> removeItem(String cartItemId) async {
    await _service.removeCartItem(cartItemId);
    await loadCart();
  }
}
