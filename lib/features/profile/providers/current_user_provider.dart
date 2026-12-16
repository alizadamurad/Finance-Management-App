import 'package:finmanage/features/finance/data/finance_repository.dart';
import 'package:finmanage/features/auth/data/auth_repository.dart';
import 'package:finmanage/features/auth/providers/auth_session_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/current_user.dart';

final currentUserProvider =
    AsyncNotifierProvider.autoDispose<CurrentUserController, CurrentUser>(
      CurrentUserController.new,
      retry: (_, _) => null,
    );

class CurrentUserController extends AsyncNotifier<CurrentUser> {
  @override
  Future<CurrentUser> build() async {
    final accountId = ref.watch(
      authSessionProvider.select((session) => session.value?.account.id),
    );
    if (accountId == null) throw const AuthFailure('session_expired');

    return _fetch(ref.watch(authRepositoryProvider), accountId);
  }

  Future<CurrentUser> _fetch(
    AuthRepository repository,
    String accountId,
  ) async {
    final user = await ref
        .read(authSessionProvider.notifier)
        .withAccessToken(repository.getCurrentUser);
    if (!ref.mounted ||
        user.id != accountId ||
        ref.read(authSessionProvider).value?.account.id != accountId) {
      throw const AuthFailure('session_expired');
    }
    return user;
  }

  // Keep the current profile visible until the complete refresh succeeds.
  Future<CurrentUser> fetchLatest() {
    final user = state.requireValue;
    return _fetch(ref.read(authRepositoryProvider), user.id);
  }

  void applyLatest(CurrentUser user) {
    _activeUser(user.id);
    state = AsyncData(user);
  }

  Future<void> setup(String id, SalarySettings salary, int openingMinor) async {
    final user = state.value;
    if (user == null) throw const AuthFailure('session_expired');
    final saved = await ref
        .read(financeRepositoryProvider)
        .setup(id, salary, openingMinor);
    state = AsyncData(_activeUser(user.id).copyWith(salary: saved));
  }

  Future<SalarySettings> saveSalary(SalarySettings salary) async {
    final user = state.value;
    if (user == null) throw const AuthFailure('session_expired');
    final repository = ref.read(authRepositoryProvider);
    final saved = await ref
        .read(authSessionProvider.notifier)
        .withAccessToken((token) => repository.saveSalary(token, salary));
    state = AsyncData(_activeUser(user.id).copyWith(salary: saved));
    return saved;
  }

  Future<void> saveName(String name) async {
    final user = state.value;
    if (user == null) throw const AuthFailure('session_expired');
    final repository = ref.read(authRepositoryProvider);
    final saved = await ref
        .read(authSessionProvider.notifier)
        .withAccessToken((token) => repository.saveName(token, name));
    state = AsyncData(_activeUser(user.id).copyWith(name: saved));
  }

  CurrentUser _activeUser(String id) {
    if (!ref.mounted || ref.read(authSessionProvider).value?.account.id != id) {
      throw const AuthFailure('session_expired');
    }
    final user = state.value;
    if (user == null || user.id != id) {
      throw const AuthFailure('session_expired');
    }
    return user;
  }
}
