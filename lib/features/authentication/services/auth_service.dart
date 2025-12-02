import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../../utils/http/http_client.dart';

class AuthService {
  final _storage = const FlutterSecureStorage();
  static const _kTokenKey = 'auth_token';

  Future<Map<String, dynamic>> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final payload = {
      'fullName': fullName,
      'email': email,
      'password': password,
    };

    // <-- thêm '/api' vào endpoint
    final res = await THttpHelper.post(
      '/api/client/auth/register',
      body: payload,
    );

    final Map<String, dynamic> map;
    if (res is Map) {
      map = Map<String, dynamic>.from(res);
    } else {
      map = <String, dynamic>{};
    }

    if (map['token'] != null) {
      final token = map['token'] as String;
      await _storage.write(key: _kTokenKey, value: token);
      THttpHelper.setBearerToken(token);
    }

    return map;
  }

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final payload = {'email': email, 'password': password};

    final res = await THttpHelper.post('/api/client/auth/login', body: payload);

    final Map<String, dynamic> map;
    if (res is Map) {
      map = Map<String, dynamic>.from(res);
    } else {
      map = <String, dynamic>{};
    }

    if (map['token'] != null) {
      final token = map['token'] as String;
      await _storage.write(key: _kTokenKey, value: token);
      THttpHelper.setBearerToken(token);
    }

    return map;
  }

  Future<void> loadTokenFromStorage() async {
    final token = await _storage.read(key: _kTokenKey);
    if (token != null) {
      THttpHelper.setBearerToken(token);
    }
  }

  Future<void> logout() async {
    await _storage.delete(key: _kTokenKey);
    THttpHelper.setBearerToken(null);
  }
}
