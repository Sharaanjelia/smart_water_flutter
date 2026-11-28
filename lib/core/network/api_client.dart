import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'api_config.dart';
import 'api_exception.dart';
import '../storage/token_storage.dart';
import '../routes/app_routes.dart';

class ApiClient {
  static final ApiClient _instance = ApiClient._internal();
  factory ApiClient() => _instance;
  ApiClient._internal();

  final http.Client _httpClient = http.Client();
  final TokenStorage _tokenStorage = TokenStorage();

  Uri _buildUri(String path, [Map<String, dynamic>? queryParams]) {
    final cleanPath = path.startsWith('/') ? path : '/$path';
    final fullUrl = '${ApiConfig.baseUrl}$cleanPath';

    final uri = Uri.parse(fullUrl);
    if (queryParams != null && queryParams.isNotEmpty) {
      final stringParams = queryParams.map(
        (key, value) => MapEntry(key, value?.toString() ?? ''),
      );
      return uri.replace(queryParameters: {
        ...uri.queryParameters,
        ...stringParams,
      });
    }
    return uri;
  }

  Future<Map<String, String>> _buildHeaders({
    bool requiresAuth = true,
    Map<String, String>? extraHeaders,
  }) async {
    final headers = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };

    if (requiresAuth) {
      final token = await _tokenStorage.getToken();
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
    }

    if (extraHeaders != null) {
      headers.addAll(extraHeaders);
    }

    return headers;
  }

  dynamic _processResponse(http.Response response) {
    dynamic responseData;
    try {
      if (response.body.isNotEmpty) {
        responseData = jsonDecode(response.body);
      }
    } catch (_) {
      // Body bukan format JSON valid
    }

    final statusCode = response.statusCode;

    if (statusCode >= 200 && statusCode < 300) {
      return responseData ?? <String, dynamic>{'ok': true};
    }

    String? serverMessage;
    Map<String, dynamic>? errors;

    if (responseData is Map<String, dynamic>) {
      if (responseData['message'] != null) {
        serverMessage = responseData['message'].toString();
      } else if (responseData['error'] != null) {
        serverMessage = responseData['error'].toString();
      }

      if (responseData['errors'] is Map<String, dynamic>) {
        errors = responseData['errors'] as Map<String, dynamic>;
      }
    }

    if (statusCode == 401) {
      // Sesi kedaluwarsa atau token tidak valid: bersihkan token secara aman
      _tokenStorage.clearAuth();
      try {
        final nav = AppRoutes.navigatorKey.currentState;
        if (nav != null) {
          nav.pushNamedAndRemoveUntil(AppRoutes.login, (route) => false);
        }
      } catch (_) {}
    }

    throw ApiException.fromStatusCode(
      statusCode,
      serverMessage: serverMessage,
      errors: errors,
    );
  }

  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? queryParams,
    bool requiresAuth = true,
    Map<String, String>? extraHeaders,
  }) async {
    final uri = _buildUri(path, queryParams);
    final headers = await _buildHeaders(
      requiresAuth: requiresAuth,
      extraHeaders: extraHeaders,
    );

    try {
      final response = await _httpClient
          .get(uri, headers: headers)
          .timeout(ApiConfig.timeoutDuration);
      return _processResponse(response);
    } on SocketException {
      throw ApiException.connectionError();
    } on TimeoutException {
      throw ApiException.timeout();
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: 'Gagal memproses permintaan: ${e.toString()}');
    }
  }

  Future<dynamic> post(
    String path, {
    dynamic body,
    bool requiresAuth = true,
    Map<String, String>? extraHeaders,
  }) async {
    final uri = _buildUri(path);
    final headers = await _buildHeaders(
      requiresAuth: requiresAuth,
      extraHeaders: extraHeaders,
    );

    try {
      final encodedBody = body != null ? jsonEncode(body) : null;
      final response = await _httpClient
          .post(uri, headers: headers, body: encodedBody)
          .timeout(ApiConfig.timeoutDuration);
      return _processResponse(response);
    } on SocketException {
      throw ApiException.connectionError();
    } on TimeoutException {
      throw ApiException.timeout();
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: 'Gagal memproses data: ${e.toString()}');
    }
  }

  Future<dynamic> put(
    String path, {
    dynamic body,
    bool requiresAuth = true,
    Map<String, String>? extraHeaders,
  }) async {
    final uri = _buildUri(path);
    final headers = await _buildHeaders(
      requiresAuth: requiresAuth,
      extraHeaders: extraHeaders,
    );

    try {
      final encodedBody = body != null ? jsonEncode(body) : null;
      final response = await _httpClient
          .put(uri, headers: headers, body: encodedBody)
          .timeout(ApiConfig.timeoutDuration);
      return _processResponse(response);
    } on SocketException {
      throw ApiException.connectionError();
    } on TimeoutException {
      throw ApiException.timeout();
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: 'Gagal memperbarui data: ${e.toString()}');
    }
  }

  Future<dynamic> delete(
    String path, {
    bool requiresAuth = true,
    Map<String, String>? extraHeaders,
  }) async {
    final uri = _buildUri(path);
    final headers = await _buildHeaders(
      requiresAuth: requiresAuth,
      extraHeaders: extraHeaders,
    );

    try {
      final response = await _httpClient
          .delete(uri, headers: headers)
          .timeout(ApiConfig.timeoutDuration);
      return _processResponse(response);
    } on SocketException {
      throw ApiException.connectionError();
    } on TimeoutException {
      throw ApiException.timeout();
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: 'Gagal menghapus data: ${e.toString()}');
    }
  }
}
