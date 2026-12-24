import 'dart:convert';

import 'package:http/http.dart' as http;

import '../session/session_service.dart';

class PartnerApi {
  PartnerApi._();

  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://restaurant-partner.onrender.com',
  );

  static const Duration timeout = Duration(seconds: 60);

  static Uri _uri(String path) => Uri.parse('$baseUrl$path');

  static Future<PartnerResponse> post(
    String path,
    Map<String, dynamic> body, {
    bool requireAuth = false,
  }) async {
    final headers = {'Content-Type': 'application/json'};
    if (requireAuth) {
      final token = await SessionService.token();
      if (token == null) {
        throw PartnerApiException('UNAUTHENTICATED', 'Missing session token');
      }
      headers['Authorization'] = 'Bearer $token';
    }
    final response = await http
        .post(_uri(path), headers: headers, body: jsonEncode(body))
        .timeout(timeout);
    return PartnerResponse.fromHttp(response);
  }

  static Future<PartnerResponse> get(
    String path, {
    bool requireAuth = true,
  }) async {
    final headers = <String, String>{'Content-Type': 'application/json'};
    if (requireAuth) {
      final token = await SessionService.token();
      if (token == null) {
        throw PartnerApiException('UNAUTHENTICATED', 'Missing session token');
      }
      headers['Authorization'] = 'Bearer $token';
    }
    final response = await http
        .get(_uri(path), headers: headers)
        .timeout(timeout);
    return PartnerResponse.fromHttp(response);
  }

  static Future<PartnerResponse> patch(
    String path,
    Map<String, dynamic> body, {
    bool requireAuth = true,
  }) async {
    final headers = <String, String>{'Content-Type': 'application/json'};
    if (requireAuth) {
      final token = await SessionService.token();
      if (token == null) {
        throw PartnerApiException('UNAUTHENTICATED', 'Missing session token');
      }
      headers['Authorization'] = 'Bearer $token';
    }
    final response = await http
        .patch(_uri(path), headers: headers, body: jsonEncode(body))
        .timeout(timeout);
    return PartnerResponse.fromHttp(response);
  }

  static Future<PartnerResponse> put(
    String path,
    Map<String, dynamic> body, {
    bool requireAuth = true,
  }) async {
    final headers = <String, String>{'Content-Type': 'application/json'};
    if (requireAuth) {
      final token = await SessionService.token();
      if (token == null) {
        throw PartnerApiException('UNAUTHENTICATED', 'Missing session token');
      }
      headers['Authorization'] = 'Bearer $token';
    }
    final response = await http
        .put(_uri(path), headers: headers, body: jsonEncode(body))
        .timeout(timeout);
    return PartnerResponse.fromHttp(response);
  }
}

class PartnerResponse {
  PartnerResponse({required this.statusCode, required this.body});

  final int statusCode;
  final Map<String, dynamic> body;

  factory PartnerResponse.fromHttp(http.Response response) {
    Map<String, dynamic> parsed = {};
    if (response.body.isNotEmpty) {
      try {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) parsed = decoded;
      } catch (_) {}
    }
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return PartnerResponse(statusCode: response.statusCode, body: parsed);
    }
    final message = parsed['error'] is String
        ? parsed['error'] as String
        : (parsed['error'] is Map &&
              (parsed['error'] as Map)['message'] is String)
        ? (parsed['error'] as Map)['message'] as String
        : 'Request failed (${response.statusCode})';
    throw PartnerApiException('HTTP_${response.statusCode}', message);
  }
}

class PartnerApiException implements Exception {
  PartnerApiException(this.code, this.message);

  final String code;
  final String message;

  @override
  String toString() => message;
}
