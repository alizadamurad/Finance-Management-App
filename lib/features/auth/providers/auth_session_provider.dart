import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../data/auth_repository.dart';
import '../data/auth_session.dart';

final authSessionProvider =
    AsyncNotifierProvider<AuthSessionController, AuthSession?>(
      AuthSessionController.new,
      retry: (_, _) => null,
    );

class AuthSessionController extends AsyncNotifier<AuthSession?> {
  static const _storage = FlutterSecureStorage(
    mOptions: MacOsOptions(usesDataProtectionKeychain: false),
  );

  @override
  Future<AuthSession?> build() async {
    final repository = ref.watch(authRepositoryProvider);
    final key = repository.storageKey;
    if (kIsWeb || key == null) return null;

    final token = await _useSecureStorage(() => _storage.read(key: key));
    if (token == null || !ref.mounted) return null;
    try {
      final session = await repository.refresh(token);
      if (ref.mounted) {
        await _useSecureStorage(
          () => _storage.write(key: key, value: session.refreshToken),
        );
      }
      return session;
    } on AuthFailure catch (error) {
      if (error.statusCode != 401) rethrow;
      if (ref.mounted) {
        await _useSecureStorage(() => _storage.delete(key: key));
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

  Future<void> signOut() async {
    final session = state.value;
    final repository = ref.read(authRepositoryProvider);
    final key = repository.storageKey;
    if (!kIsWeb && key != null) {
      await _useSecureStorage(() => _storage.delete(key: key));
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
      await _useSecureStorage(
        () => _storage.write(key: key, value: session.refreshToken),
      );
    }
    if (ref.mounted) state = AsyncData(session);
  }

  Future<T> _useSecureStorage<T>(Future<T> Function() operation) async {
    try {
      return await operation();
    } on PlatformException catch (error) {
      if (kDebugMode) {
        debugPrint('Finmanage secure storage error: ${error.code}');
      }
      throw const AuthFailure('secure_storage_unavailable');
    } on MissingPluginException {
      if (kDebugMode) {
        debugPrint('Finmanage secure storage plugin is unavailable.');
      }
      throw const AuthFailure('secure_storage_unavailable');
    }
  }
}
