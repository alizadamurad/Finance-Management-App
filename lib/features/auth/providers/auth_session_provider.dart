import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/auth_repository.dart';
import '../data/auth_session.dart';
import '../data/auth_storage.dart';
import '../data/google_authentication.dart';

final authSessionProvider =
    AsyncNotifierProvider<AuthSessionController, AuthSession?>(
      AuthSessionController.new,
      retry: (_, _) => null,
    );

class AuthSessionController extends AsyncNotifier<AuthSession?> {
  Future<AuthSession>? _renewal;

  @override
  Future<AuthSession?> build() async {
    final repository = ref.watch(authRepositoryProvider);
    final key = repository.storageKey;
    if (kIsWeb || key == null) return null;

    final saved = await useAuthStorage(() => authStorage.read(key: key));
    if (saved == null || !ref.mounted) return null;

    // /me validates the cached access token before the workspace opens.
    if (saved.startsWith('{')) return AuthSession.fromJson(jsonDecode(saved));

    // Older installations stored only the refresh token.
    try {
      final session = await repository.refresh(saved);
      if (ref.mounted) await _persist(session);
      return session;
    } on AuthFailure catch (error) {
      if (error.sessionExpired && ref.mounted) {
        await useAuthStorage(() => authStorage.delete(key: key));
      }
      rethrow;
    }
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final session = await ref
        .read(authRepositoryProvider)
        .register(name: name, email: email, password: password);
    if (session == null) return false;
    await _saveSession(session);
    return true;
  }

  Future<void> signIn({required String email, required String password}) async {
    final session = await ref
        .read(authRepositoryProvider)
        .signIn(email: email, password: password);
    await _saveSession(session);
  }

  Future<void> signInWithGoogle() async {
    final tokens = await ref.read(googleAuthenticationProvider)();
    if (tokens == null || !ref.mounted) return;
    final session = await ref
        .read(authRepositoryProvider)
        .signInWithGoogle(
          idToken: tokens.idToken,
          accessToken: tokens.accessToken,
        );
    await _saveSession(session);
  }

  Future<T> withAccessToken<T>(Future<T> Function(String) operation) async {
    final session = state.value;
    if (session == null) throw const AuthFailure('session_expired');
    try {
      return await operation(session.accessToken);
    } on AuthFailure catch (error) {
      if (error.statusCode != 401 || !ref.mounted) rethrow;
      final current = state.value;
      if (current == null || current.account.id != session.account.id) rethrow;
      if (!identical(current, session)) return operation(current.accessToken);

      // Parallel requests can all receive 401 for the same access token.
      final renewed = await (_renewal ??= _renew(session));
      if (!ref.mounted || !identical(state.value, renewed)) rethrow;
      return operation(renewed.accessToken);
    }
  }

  Future<AuthSession> _renew(AuthSession session) async {
    final repository = ref.read(authRepositoryProvider);
    try {
      final renewed = await repository.refresh(session.refreshToken);
      if (!ref.mounted ||
          !identical(state.value, session) ||
          renewed.account.id != session.account.id) {
        throw const AuthFailure('session_expired');
      }
      await _saveSession(renewed);
      return renewed;
    } on AuthFailure catch (error) {
      if (error.sessionExpired &&
          ref.mounted &&
          identical(state.value, session)) {
        await _clearSession(repository.storageKey);
      }
      rethrow;
    } finally {
      _renewal = null;
    }
  }

  Future<void> _clearSession(String? key) async {
    if (!kIsWeb && key != null) {
      await useAuthStorage(() => authStorage.delete(key: key));
    }
    if (ref.mounted) state = const AsyncData(null);
  }

  Future<void> signOut() async {
    final session = state.value;
    final repository = ref.read(authRepositoryProvider);
    await _clearSession(repository.storageKey);
    if (session == null) return;

    try {
      try {
        await repository.signOut(session.accessToken);
      } on AuthFailure catch (error) {
        if (error.statusCode != 401) rethrow;
        final renewed = await repository.refresh(session.refreshToken);
        await repository.signOut(renewed.accessToken);
      }
    } on AuthFailure {
      // Local sign-out also works when the device has no network connection.
    }
  }

  Future<void> _saveSession(AuthSession session) async {
    if (!ref.mounted) return;
    await _persist(session);
    if (ref.mounted) state = AsyncData(session);
  }

  Future<void> _persist(AuthSession session) async {
    final key = ref.read(authRepositoryProvider).storageKey;
    if (!kIsWeb && key != null) {
      await useAuthStorage(
        () => authStorage.write(key: key, value: jsonEncode(session.toJson())),
      );
    }
  }
}
