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
  @override
  Future<AuthSession?> build() async {
    final repository = ref.watch(authRepositoryProvider);
    final key = repository.storageKey;
    if (kIsWeb || key == null) return null;

    final token = await useAuthStorage(() => authStorage.read(key: key));
    if (token == null || !ref.mounted) return null;
    try {
      final session = await repository.refresh(token);
      if (ref.mounted) {
        await useAuthStorage(
          () => authStorage.write(key: key, value: session.refreshToken),
        );
      }
      return session;
    } on AuthFailure catch (error) {
      if (error.statusCode != 401) rethrow;
      if (ref.mounted) {
        await useAuthStorage(() => authStorage.delete(key: key));
      }
      return null;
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

      final renewed = await ref
          .read(authRepositoryProvider)
          .refresh(session.refreshToken);
      if (!ref.mounted ||
          renewed.account.id != session.account.id ||
          !identical(state.value, session)) {
        rethrow;
      }
      await _saveSession(renewed);
      return operation(renewed.accessToken);
    }
  }

  Future<void> signOut() async {
    final session = state.value;
    final repository = ref.read(authRepositoryProvider);
    final key = repository.storageKey;
    if (!kIsWeb && key != null) {
      await useAuthStorage(() => authStorage.delete(key: key));
    }
    if (ref.mounted) state = const AsyncData(null);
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
    final key = ref.read(authRepositoryProvider).storageKey;
    if (!kIsWeb && key != null) {
      await useAuthStorage(
        () => authStorage.write(key: key, value: session.refreshToken),
      );
    }
    if (ref.mounted) state = AsyncData(session);
  }
}
