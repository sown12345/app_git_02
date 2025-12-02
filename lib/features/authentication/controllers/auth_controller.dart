import 'package:get/get.dart';
import '../services/auth_service.dart';

class AuthController extends GetxController {
  final AuthService _service = AuthService();

  var isLoading = false.obs;
  var user = Rxn<Map<String, dynamic>>();

  Future<void> loadStoredToken() async {
    await _service.loadTokenFromStorage();
  }

  Future<void> register(String fullName, String email, String password) async {
    isLoading.value = true;
    try {
      final res = await _service.register(
        fullName: fullName,
        email: email,
        password: password,
      );

      if (res.containsKey('customer')) {
        user.value = Map<String, dynamic>.from(res['customer']);
      } else {
        user.value = res;
      }
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> login(String email, String password) async {
    isLoading.value = true;
    try {
      final res = await _service.login(email: email, password: password);

      if (res.containsKey('customer')) {
        user.value = Map<String, dynamic>.from(res['customer']);
      } else {
        user.value = res;
      }
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout() async {
    await _service.logout();
    user.value = null;
  }
}
