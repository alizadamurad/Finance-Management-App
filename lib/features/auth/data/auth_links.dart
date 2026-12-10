import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'auth_repository.dart';
import 'auth_storage.dart';

bool get supportsAuthLinks =>
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS);

final authLinkStreamProvider = Provider<Stream<Uri>>(
  (ref) => const Stream.empty(),
);
final authLinksProvider = Provider<AuthLinks>(
  (ref) => AuthLinks(ref.watch(authRepositoryProvider)),
);

enum AuthLinkKind {
  google,
  reset,
  emailConfirmed;

  static AuthLinkKind? fromUri(Uri uri) {
    if (uri.scheme != 'com.example.finmanage' ||
        uri.host != 'auth' ||
        uri.userInfo.isNotEmpty ||
        uri.hasPort) {
      return null;
    }
    return switch (uri.path) {
      '/google' => AuthLinkKind.google,
      '/reset' => AuthLinkKind.reset,
      '/email-confirmed' => AuthLinkKind.emailConfirmed,
      _ => null,
    };
  }
}

class AuthLinks {
  AuthLinks(this._repository);

  final AuthRepository _repository;
  final _random = Random.secure();

  Future<Uri> startGoogleSignIn() =>
      _start(AuthLinkKind.google, _repository.startGoogleSignIn);

  Future<void> requestPasswordReset(String email) => _start(
    AuthLinkKind.reset,
    (challenge) => _repository.requestPasswordReset(email, challenge),
  );

  Future<T> complete<T>(
    AuthLinkKind kind,
    Uri link,
    Future<T> Function(String code, String verifier) exchange,
  ) async {
    final key = _key(kind);
    final code = link.queryParameters['code'];
    if (code == null || code.isEmpty) {
      throw const AuthFailure('invalid_auth_link');
    }
    final verifier = await useAuthStorage(() => authStorage.read(key: key));
    if (verifier == null || verifier.isEmpty) {
      throw const AuthFailure('invalid_auth_link');
    }
    final result = await exchange(code, verifier);
    try {
      final pending = await useAuthStorage(() => authStorage.read(key: key));
      if (pending == verifier) {
        await useAuthStorage(() => authStorage.delete(key: key));
      }
    } on AuthFailure {
      // Supabase has already consumed the one-time code.
    }
    return result;
  }

  Future<T> _start<T>(
    AuthLinkKind kind,
    Future<T> Function(String challenge) request,
  ) async {
    final key = _key(kind);
    final verifier = base64Url
        .encode(List<int>.generate(32, (_) => _random.nextInt(256)))
        .replaceAll('=', '');
    final challenge = base64Url
        .encode(sha256.convert(ascii.encode(verifier)).bytes)
        .replaceAll('=', '');
    final previous = await useAuthStorage(() => authStorage.read(key: key));
    await useAuthStorage(() => authStorage.write(key: key, value: verifier));
    try {
      return await request(challenge);
    } on AuthFailure catch (error) {
      final status = error.statusCode;
      if (status != null && status >= 400 && status < 500) {
        await useAuthStorage(
          () => authStorage.write(key: key, value: previous),
        );
      }
      rethrow;
    }
  }

  String _key(AuthLinkKind kind) {
    final apiKey = _repository.storageKey;
    if (apiKey == null) throw const AuthFailure('api_not_configured');
    return '$apiKey.link.${kind.name}';
  }
}
