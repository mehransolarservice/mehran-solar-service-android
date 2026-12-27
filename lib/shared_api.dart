import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

/// Shared API client for the Mehran Solar Service WordPress backend.
///
/// The Android app never connects directly to MySQL. Staff access tokens are
/// stored in Android encrypted storage and sent only over HTTPS.
class SharedApiClient {
  SharedApiClient({
    http.Client? httpClient,
    FlutterSecureStorage? secureStorage,
    this.baseUrl = 'https://mehransolarservice.com/wp-json/mss/v1',
  })  : _http = httpClient ?? http.Client(),
        _storage = secureStorage ?? const FlutterSecureStorage();

  final http.Client _http;
  final FlutterSecureStorage _storage;
  final String baseUrl;

  static const _tokenKey = 'mss_shared_api_access_token';

  Uri _uri(String path, [Map<String, String>? query]) {
    final uri = Uri.parse('$baseUrl/$path');
    return query == null ? uri : uri.replace(queryParameters: query);
  }

  Future<Map<String, dynamic>> login({
    required String username,
    required String password,
  }) async {
    final response = await _http
        .post(
          _uri('staff/login'),
          headers: const {'Content-Type': 'application/json', 'Accept': 'application/json'},
          body: jsonEncode({'username': username, 'password': password}),
        )
        .timeout(const Duration(seconds: 20));

    final data = _decode(response);
    if (response.statusCode != 200) {
      throw SharedApiException(_message(data, 'Login nahi ho saka.'), response.statusCode);
    }

    final token = data['access_token']?.toString() ?? '';
    if (token.isEmpty) {
      throw const SharedApiException('Server ne secure session token nahi diya.', 500);
    }

    await _storage.write(key: _tokenKey, value: token);
    final user = data['user'];
    return user is Map<String, dynamic> ? user : <String, dynamic>{};
  }

  Future<Map<String, dynamic>> getStaffProfile() async {
    final data = await _authorizedGet('staff/me');
    final user = data['user'];
    return user is Map<String, dynamic> ? user : <String, dynamic>{};
  }

  Future<SharedApiPage> getCustomerRequests({
    int page = 1,
    int perPage = 20,
    String status = '',
    String search = '',
  }) async {
    final data = await _authorizedGet('manager/customer-requests', {
      'page': '$page',
      'per_page': '$perPage',
      if (status.isNotEmpty) 'status': status,
      if (search.isNotEmpty) 'search': search,
    });
    return SharedApiPage.fromJson(data);
  }

  Future<SharedApiPage> getJobs({
    int page = 1,
    int perPage = 20,
    String status = '',
    String search = '',
  }) async {
    final data = await _authorizedGet('manager/jobs', {
      'page': '$page',
      'per_page': '$perPage',
      if (status.isNotEmpty) 'status': status,
      if (search.isNotEmpty) 'search': search,
    });
    return SharedApiPage.fromJson(data);
  }

  Future<SharedApiPage> getQuotes({
    int page = 1,
    int perPage = 20,
    String status = '',
    String search = '',
  }) async {
    final data = await _authorizedGet('manager/quotes', {
      'page': '$page',
      'per_page': '$perPage',
      if (status.isNotEmpty) 'status': status,
      if (search.isNotEmpty) 'search': search,
    });
    return SharedApiPage.fromJson(data);
  }

  Future<void> logout() async {
    final token = await _storage.read(key: _tokenKey);
    if (token == null || token.isEmpty) return;

    try {
      final response = await _http
          .post(
            _uri('staff/logout'),
            headers: _headers(token),
          )
          .timeout(const Duration(seconds: 15));
      if (response.statusCode == 401 || response.statusCode == 200) {
        await _storage.delete(key: _tokenKey);
        return;
      }
      final data = _decode(response);
      throw SharedApiException(_message(data, 'Logout nahi ho saka.'), response.statusCode);
    } finally {
      // Keep the token only when the server could not confirm revocation.
    }
  }

  Future<bool> hasSession() async {
    final token = await _storage.read(key: _tokenKey);
    return token != null && token.isNotEmpty;
  }

  Future<Map<String, dynamic>> _authorizedGet(
    String path, [
    Map<String, String>? query,
  ]) async {
    final token = await _storage.read(key: _tokenKey);
    if (token == null || token.isEmpty) {
      throw const SharedApiException('Pehle staff login karein.', 401);
    }

    final response = await _http
        .get(_uri(path, query), headers: _headers(token))
        .timeout(const Duration(seconds: 20));
    final data = _decode(response);

    if (response.statusCode == 401) {
      await _storage.delete(key: _tokenKey);
      throw const SharedApiException('Session expire ho gaya. Dobara login karein.', 401);
    }
    if (response.statusCode != 200) {
      throw SharedApiException(_message(data, 'Server se data load nahi ho saka.'), response.statusCode);
    }
    return data;
  }

  Map<String, String> _headers(String token) => {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      };

  Map<String, dynamic> _decode(http.Response response) {
    try {
      final value = jsonDecode(response.body);
      if (value is Map<String, dynamic>) return value;
      return <String, dynamic>{'data': value};
    } catch (_) {
      return <String, dynamic>{};
    }
  }

  String _message(Map<String, dynamic> data, String fallback) {
    return (data['message'] ?? data['error'] ?? fallback).toString();
  }

  void dispose() => _http.close();
}

class SharedApiPage {
  const SharedApiPage({
    required this.items,
    required this.page,
    required this.perPage,
    required this.total,
    required this.totalPages,
  });

  final List<Map<String, dynamic>> items;
  final int page;
  final int perPage;
  final int total;
  final int totalPages;

  factory SharedApiPage.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    final rawPagination = json['pagination'];
    final pagination = rawPagination is Map<String, dynamic>
        ? rawPagination
        : <String, dynamic>{};

    return SharedApiPage(
      items: rawItems is List
          ? rawItems.whereType<Map<String, dynamic>>().toList()
          : const <Map<String, dynamic>>[],
      page: (pagination['page'] as num?)?.toInt() ?? 1,
      perPage: (pagination['per_page'] as num?)?.toInt() ?? 20,
      total: (pagination['total'] as num?)?.toInt() ?? 0,
      totalPages: (pagination['total_pages'] as num?)?.toInt() ?? 0,
    );
  }
}

class SharedApiException implements Exception {
  const SharedApiException(this.message, this.statusCode);

  final String message;
  final int statusCode;

  @override
  String toString() => message;
}
