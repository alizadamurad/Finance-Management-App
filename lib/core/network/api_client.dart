import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class AuthFailure implements Exception {
  const AuthFailure(this.code, {this.statusCode});

  final String code;
  final int? statusCode;
}

class ApiClient {
  const ApiClient(this._client, this._baseUrl);

  final http.Client _client;
  final Uri? _baseUrl;

  Uri? get _apiUrl {
    final url = _baseUrl;
    if (url == null ||
        !url.hasAuthority ||
        url.host.isEmpty ||
        url.userInfo.isNotEmpty) {
      return null;
    }
    return url.scheme == 'https' || (kDebugMode && url.scheme == 'http')
        ? url
        : null;
  }

  String? get storageKey {
    final url = _apiUrl;
    return url == null ? null : 'finmanage.refreshToken.${url.origin}';
  }

  Future<http.Response> request(
    String method,
    String path, {
    Map<String, Object?>? body,
    String? accessToken,
  }) async {
    final baseUrl = _apiUrl;
    if (baseUrl == null) throw const AuthFailure('api_not_configured');

    final request = http.Request(method, baseUrl.resolve(path))
      ..followRedirects = false
      ..headers['Accept'] = 'application/json';
    if (body != null) {
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode(body);
    }
    if (accessToken != null) {
      request.headers['Authorization'] = 'Bearer $accessToken';
    }

    // A free Render service may need about a minute to wake up after inactivity.
    final timeout = baseUrl.host.endsWith('.onrender.com')
        ? const Duration(seconds: 90)
        : const Duration(seconds: 12);
    final http.Response response;
    try {
      response = await _client
          .send(request)
          .then(http.Response.fromStream)
          .timeout(timeout);
    } on TimeoutException {
      throw const AuthFailure('auth_unavailable');
    } on http.ClientException {
      throw const AuthFailure('auth_unavailable');
    }
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return response;
    }
    final json = decode(response);
    final code = json is Map<String, dynamic> ? json['error'] : null;
    throw AuthFailure(
      code is String ? code : 'auth_unavailable',
      statusCode: response.statusCode,
    );
  }

  Object? decode(http.Response response) {
    try {
      return jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      return null;
    }
  }
}
