import 'package:finmanage/core/network/api_client.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../../profile/data/current_user.dart';
import 'auth_session.dart';

export 'package:finmanage/core/network/api_client.dart' show AuthFailure;

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  const url = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://finmanage-api.onrender.com',
  );
  return AuthRepository(client, Uri.tryParse(url));
});

class AuthRepository {
  AuthRepository(http.Client client, Uri? baseUrl)
    : api = ApiClient(client, baseUrl);
  final ApiClient api;
  String? get storageKey => api.storageKey;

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
    if (api.decode(response)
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
    final response = await api.request(
      'GET',
      '/api/v1/me',
      accessToken: accessToken,
    );
    try {
      return CurrentUser.fromJson(api.decode(response));
    } on FormatException {
      throw const AuthFailure('auth_unavailable');
    }
  }

  Future<SalarySettings> saveSalary(
    String accessToken,
    SalarySettings salary,
  ) async {
    final response = await api.request(
      'PUT',
      '/api/v1/me/salary',
      accessToken: accessToken,
      body: salary.toJson(),
    );
    try {
      return SalarySettings.fromJson(api.decode(response));
    } on FormatException {
      throw const AuthFailure('auth_unavailable');
    }
  }

  Future<String> saveName(String accessToken, String name) async {
    final response = await api.request(
      'PUT',
      '/api/v1/me/name',
      accessToken: accessToken,
      body: {'name': name},
    );
    if (api.decode(response) case {'name': final String saved}
        when saved.isNotEmpty) {
      return saved;
    }
    throw const AuthFailure('auth_unavailable');
  }

  Future<http.Response> _post(
    String route, {
    Map<String, String>? body,
    String? accessToken,
  }) => api.request(
    'POST',
    '/api/v1/auth/$route',
    body: body,
    accessToken: accessToken,
  );

  AuthSession _readSession(http.Response response) {
    try {
      return AuthSession.fromJson(api.decode(response));
    } on FormatException {
      throw const AuthFailure('auth_unavailable');
    }
  }
}
