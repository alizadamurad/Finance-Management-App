import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class AuthFailure implements Exception {
  const AuthFailure(this.code, {this.statusCode});

  final String code;
  final int? statusCode;

  bool get sessionExpired => statusCode == 401 && code == 'session_expired';
}

class ApiClient {
  const ApiClient(this._client, this._baseUrl);

  static const _readDelays = [
    Duration(milliseconds: 300),
    Duration(milliseconds: 900),
  ];
  static const _transientStatuses = {408, 502, 503, 504};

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

    // A free Render service may need about a minute to wake up after inactivity.
    final timeout = baseUrl.host.endsWith('.onrender.com')
        ? const Duration(seconds: 90)
        : const Duration(seconds: 12);
    final url = baseUrl.resolve(path);
    final elapsed = Stopwatch()..start();
    // All attempts share one deadline. Never replay writes or refresh tokens.
    for (var attempt = 0; ; attempt++) {
      final remaining = timeout - elapsed.elapsed;
      if (remaining <= Duration.zero) {
        throw const AuthFailure('auth_unavailable');
      }
      try {
        return await _send(method, url, remaining, body, accessToken);
      } on AuthFailure catch (error) {
        final status = error.statusCode;
        if (method != 'GET') rethrow;
        if (kDebugMode) {
          debugPrint(
            'Finmanage GET ${url.path} attempt ${attempt + 1}: '
            '${status ?? 'connection error'}',
          );
        }
        if (status != null && !_transientStatuses.contains(status)) rethrow;
        if (attempt >= _readDelays.length ||
            elapsed.elapsed + _readDelays[attempt] >= timeout) {
          rethrow;
        }
        await Future<void>.delayed(_readDelays[attempt]);
      }
    }
  }

  Future<http.Response> _send(
    String method,
    Uri url,
    Duration timeout,
    Map<String, Object?>? body,
    String? accessToken,
  ) async {
    final request = http.Request(method, url)
      ..followRedirects = false
      ..headers['Accept'] = 'application/json';
    if (body != null) {
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode(body);
    }
    if (accessToken != null) {
      request.headers['Authorization'] = 'Bearer $accessToken';
    }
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
