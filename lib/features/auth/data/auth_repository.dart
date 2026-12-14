import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../../profile/data/current_user.dart';
import 'auth_session.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  const configuredUrl = String.fromEnvironment('API_BASE_URL');
  final localHost = !kIsWeb && defaultTargetPlatform == TargetPlatform.android
      ? '10.0.2.2'
      : '127.0.0.1';
  final url = configuredUrl.isEmpty && kDebugMode
      ? 'http://$localHost:3000'
      : configuredUrl;
  return AuthRepository(client, Uri.tryParse(url));
});

class AuthFailure implements Exception {
  const AuthFailure(this.code, {this.statusCode});

  final String code;
  final int? statusCode;
}

class AuthRepository {
  const AuthRepository(this._client, this._baseUrl);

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

  Future<AuthSession?> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final response = await _post(
      'register',
      body: {'name': name, 'email': email, 'password': password},
    );
    if (response.statusCode == 202) return null;
    return _readSession(response);
  }

  Future<AuthSession> signIn({
    required String email,
    required String password,
  }) async => _readSession(
    await _post('login', body: {'email': email, 'password': password}),
  );

  Future<AuthSession> refresh(String refreshToken) async => _readSession(
    await _post('refresh', body: {'refreshToken': refreshToken}),
  );

  Future<AuthSession> signInWithGoogle({
    required String idToken,
    required String accessToken,
  }) async => _readSession(
    await _post(
      'google/sign-in',
      body: {'idToken': idToken, 'accessToken': accessToken},
    ),
  );

  Future<void> requestPasswordReset(String email, String challenge) async {
    await _post(
      'password-reset/request',
      body: {'email': email, 'challenge': challenge},
    );
  }

  Future<PasswordRecovery> exchangePasswordReset(
    String code,
    String verifier,
  ) async {
    final response = await _post(
      'password-reset/exchange',
      body: {'code': code, 'verifier': verifier},
    );
    if (_decode(response)
        case {
          'accountId': final String accountId,
          'email': final String email,
          'accessToken': final String accessToken,
        }
        when accountId.isNotEmpty &&
            email.isNotEmpty &&
            accessToken.isNotEmpty) {
      return PasswordRecovery(
        accountId: accountId,
        email: email,
        accessToken: accessToken,
      );
    }
    throw const AuthFailure('auth_unavailable');
  }

  Future<void> updatePassword(
    PasswordRecovery recovery,
    String password,
  ) async {
    await _post(
      'password-reset/complete',
      body: {'password': password},
      accessToken: recovery.accessToken,
    );
  }

  Future<void> signOut(String accessToken) async {
    await _post('logout', accessToken: accessToken);
  }

  Future<CurrentUser> getCurrentUser(String accessToken) async {
    final response = await _request(
      'GET',
      '/api/v1/me',
      accessToken: accessToken,
    );
    try {
      return CurrentUser.fromJson(_decode(response));
    } on FormatException {
      throw const AuthFailure('auth_unavailable');
    }
  }

  Future<SalarySettings> saveSalary(
    String accessToken,
    SalarySettings salary,
  ) async {
    final response = await _request(
      'PUT',
      '/api/v1/me/salary',
      accessToken: accessToken,
      body: salary.toJson(),
    );
    try {
      return SalarySettings.fromJson(_decode(response));
    } on FormatException {
      throw const AuthFailure('auth_unavailable');
    }
  }

  Future<String> saveName(String accessToken, String name) async {
    final response = await _request(
      'PUT',
      '/api/v1/me/name',
      accessToken: accessToken,
      body: {'name': name},
    );
    if (_decode(response) case {'name': final String saved}
        when saved.isNotEmpty) {
      return saved;
    }
    throw const AuthFailure('auth_unavailable');
  }

  Future<http.Response> _post(
    String route, {
    Map<String, String>? body,
    String? accessToken,
  }) => _request(
    'POST',
    '/api/v1/auth/$route',
    body: body,
    accessToken: accessToken,
  );

  Future<http.Response> _request(
    String method,
    String path, {
    Map<String, Object>? body,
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
    final json = _decode(response);
    final code = json is Map<String, dynamic> ? json['error'] : null;
    throw AuthFailure(
      code is String ? code : 'auth_unavailable',
      statusCode: response.statusCode,
    );
  }

  AuthSession _readSession(http.Response response) {
    try {
      return AuthSession.fromJson(_decode(response));
    } on FormatException {
      throw const AuthFailure('auth_unavailable');
    }
  }

  Object? _decode(http.Response response) {
    try {
      return jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      return null;
    }
  }
}
