// lib/utils/http/http_client.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_application_1/utils/constants/api_constants.dart';
import 'package:flutter_application_1/utils/local_storage/local_utility.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  ApiException(this.message, {this.statusCode});
  @override
  String toString() => 'ApiException(status:$statusCode, message:$message)';
}

class THttpHelper {
  THttpHelper._();

  static String _baseUrl = ApiConstants.baseUrl;

  // Nếu bạn lưu token với key khác, đổi tên ở đây
  static Future<String?> _getToken() async {
    try {
      final storage = TLocalStorage();
      // mặc định tôi dùng 'access_token' — nếu project của bạn dùng key khác, đổi tên
      final token = storage.readData<String>('access_token');
      return token;
    } catch (_) {
      return null;
    }
  }

  static Future<Map<String, String>> _defaultHeaders() async {
    final token = await _getToken();
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  static Uri _uri(String path, [Map<String, String>? query]) {
    final full = '$_baseUrl$path';
    if (query == null || query.isEmpty) return Uri.parse(full);
    return Uri.parse(full).replace(queryParameters: query);
  }

  static Future<dynamic> get(String path, {Map<String, String>? query}) async {
    final headers = await _defaultHeaders();
    final uri = _uri(path, query);
    final resp = await http.get(uri, headers: headers);
    return _processResponse(resp);
  }

  static Future<dynamic> post(String path, {Map<String, dynamic>? body}) async {
    final headers = await _defaultHeaders();
    final uri = _uri(path);
    final resp = await http.post(
      uri,
      headers: headers,
      body: jsonEncode(body ?? {}),
    );
    return _processResponse(resp);
  }

  static Future<dynamic> put(String path, {Map<String, dynamic>? body}) async {
    final headers = await _defaultHeaders();
    final uri = _uri(path);
    final resp = await http.put(
      uri,
      headers: headers,
      body: jsonEncode(body ?? {}),
    );
    return _processResponse(resp);
  }

  // Note: some servers disallow body in DELETE; this method supports body.
  static Future<dynamic> delete(
    String path, {
    Map<String, dynamic>? body,
  }) async {
    final headers = await _defaultHeaders();
    final uri = _uri(path);
    // http package supports body on delete by passing it explicitly
    final resp = await http.Request('DELETE', uri)
      ..headers.addAll(headers)
      ..body = jsonEncode(body ?? {});
    final streamed = await resp.send();
    final response = await http.Response.fromStream(streamed);
    return _processResponse(response);
  }

  static dynamic _processResponse(http.Response resp) {
    final status = resp.statusCode;
    final body = resp.body ?? '';

    if (status >= 200 && status < 300) {
      if (body.isEmpty) return null;
      try {
        return jsonDecode(body);
      } catch (_) {
        return body;
      }
    }

    // handle error bodies (try parse json message)
    String message = 'Server error';
    try {
      final parsed = jsonDecode(body);
      if (parsed is Map) {
        if (parsed['message'] != null) {
          message = parsed['message'].toString();
        } else if (parsed['error'] != null) {
          message = parsed['error'].toString();
        } else {
          message = parsed.toString();
        }
      } else {
        message = parsed.toString();
      }
    } catch (_) {
      message = body.isNotEmpty ? body : 'Status code: $status';
    }

    throw ApiException(message, statusCode: status);
  }
}
