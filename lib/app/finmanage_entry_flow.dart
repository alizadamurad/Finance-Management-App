import 'dart:async';

import 'package:uuid/uuid.dart';
import 'package:finmanage/features/finance/data/finance_repository.dart';

import 'package:finmanage/core/currency/currency_provider.dart';
import 'package:finmanage/core/theme/fino_theme.dart';
import 'package:finmanage/features/auth/data/auth_links.dart';
import 'package:finmanage/features/auth/data/auth_repository.dart';
import 'package:finmanage/features/auth/data/auth_session.dart';
import 'package:finmanage/features/auth/presentation/auth_failure_message.dart';
import 'package:finmanage/features/auth/presentation/new_password_screen.dart';
import 'package:finmanage/features/auth/providers/auth_session_provider.dart';
import 'package:finmanage/features/entry/presentation/entry_auth_screen.dart';
import 'package:finmanage/features/entry/presentation/entry_salary_screen.dart';
import 'package:finmanage/features/entry/presentation/onboarding_screen.dart';
import 'package:finmanage/features/entry/presentation/widgets/demo_mode_banner.dart';
import 'package:finmanage/features/home/data/home_preview_data.dart';
import 'package:finmanage/features/home/providers/home_preview_provider.dart';
import 'package:finmanage/features/profile/data/current_user.dart';
import 'package:finmanage/features/profile/providers/current_user_provider.dart';
import 'package:finmanage/features/statistics/providers/statistics_access_provider.dart';
import 'package:finmanage/features/transactions/providers/subscription_provider.dart';
import 'package:finmanage/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'finmanage_shell.dart';

enum _EntryPage { onboarding, signIn, signUp, demo }

class FinmanageEntryFlow extends ConsumerStatefulWidget {
  const FinmanageEntryFlow({super.key});

  @override
  ConsumerState<FinmanageEntryFlow> createState() => _FinmanageEntryFlowState();
}

class _FinmanageEntryFlowState extends ConsumerState<FinmanageEntryFlow> {
  final _workspaceNavigator = GlobalKey<NavigatorState>();
  _EntryPage _page = _EntryPage.onboarding;
  _EntryPage _demoReturnPage = _EntryPage.onboarding;
  String? _verificationEmail;
  String? _recoveredEmail;
  Object? _linkError;
  bool _handlingLink = false;
  late final StreamSubscription<Uri> _linkSubscription;

  @override
  void initState() {
    super.initState();
    _linkSubscription = ref
        .read(authLinkStreamProvider)
        .listen(_completeAuthLink);
  }

  @override
  void dispose() {
    unawaited(_linkSubscription.cancel());
    super.dispose();
  }

  void _goTo(_EntryPage page, {Object? linkError}) {
    FocusManager.instance.primaryFocus?.unfocus();
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    setState(() {
      _page = page;
      _linkError = linkError;
    });
  }

  Future<void> _completeAuthLink(Uri uri) async {
    final kind = AuthLinkKind.fromUri(uri);
    if (kind == null || _handlingLink) return;
    final links = ref.read(authLinksProvider);
    setState(() => _handlingLink = true);
    try {
      final session = await ref
          .read(authSessionProvider.future)
          .onError((_, _) => null);
      if (!mounted) return;

      if (kind == AuthLinkKind.emailConfirmed) {
        if (session != null) return;
        _verificationEmail = null;
        _recoveredEmail = null;
        _goTo(_EntryPage.signIn);
      } else {
        final recovery = await links.completePasswordReset(uri);
        if (!mounted) return;
        final updated =
            await Navigator.of(context).push<bool>(
              MaterialPageRoute(
                builder: (context) => NewPasswordScreen(
                  recovery: recovery,
                  onCancel: () => Navigator.of(context).pop(false),
                  onUpdated: () => Navigator.of(context).pop(true),
                ),
              ),
            ) ??
            false;
        await _finishRecovery(recovery, updated: updated);
      }
    } on Exception catch (error) {
      if (!mounted) return;
      if (ref.read(authSessionProvider).value == null) {
        _goTo(_EntryPage.signIn, linkError: error);
      } else {
        final l10n = AppLocalizations.of(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(authFailureMessage(l10n, error))),
        );
      }
    } finally {
      if (mounted) setState(() => _handlingLink = false);
    }
  }

  Future<void> _finishRecovery(
    PasswordRecovery recovery, {
    required bool updated,
  }) async {
    if (!mounted) return;
    if (!updated) {
      unawaited(_revokeRecovery(recovery));
    } else if (ref.read(authSessionProvider).value?.account.id ==
        recovery.accountId) {
      await ref.read(authSessionProvider.notifier).signOut();
    }
    if (!mounted || ref.read(authSessionProvider).value != null) return;
    _verificationEmail = null;
    _recoveredEmail = updated ? recovery.email : null;
    _goTo(_EntryPage.signIn);
  }

  Future<void> _revokeRecovery(PasswordRecovery recovery) async {
    try {
      await ref.read(authRepositoryProvider).signOut(recovery.accessToken);
    } on AuthFailure {
      // The recovery token is discarded locally even when the API is offline.
    }
  }

  void _openDemo() {
    _demoReturnPage = _page;
    _goTo(_EntryPage.demo);
  }

  void _verificationRequired(String email) {
    _recoveredEmail = null;
    _verificationEmail = email;
    _goTo(_EntryPage.signIn);
  }

  Future<void> _backFromDemo() async {
    final navigator = _workspaceNavigator.currentState;
    if (navigator != null && navigator.canPop()) {
      await navigator.maybePop();
    } else {
      _goTo(_demoReturnPage);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authSessionProvider);
    ref.listen(authSessionProvider, (previous, next) {
      if (previous?.value != null && next.hasValue && next.value == null) {
        _verificationEmail = null;
        _recoveredEmail = null;
        _goTo(_EntryPage.signIn);
      }
    });
    if (auth.value case final session?) {
      return _AuthenticatedEntry(key: ValueKey(session.account.id));
    }
    if (_handlingLink || (auth.isLoading && _page != _EntryPage.demo)) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return switch (_page) {
      _EntryPage.onboarding => OnboardingScreen(
        sessionRestoreFailed: auth.hasError,
        onSignUp: () => _goTo(_EntryPage.signUp),
        onSignIn: () => _goTo(_EntryPage.signIn),
        onDemo: _openDemo,
      ),
      _EntryPage.signIn || _EntryPage.signUp => EntryAuthScreen(
        key: ValueKey(_page),
        isSignUp: _page == _EntryPage.signUp,
        onBack: () => _goTo(_EntryPage.onboarding),
        onSwitch: () => _goTo(
          _page == _EntryPage.signUp ? _EntryPage.signIn : _EntryPage.signUp,
        ),
        onDemo: _openDemo,
        onVerificationRequired: _verificationRequired,
        linkError: _page == _EntryPage.signIn ? _linkError : null,
        recoveredEmail: _page == _EntryPage.signIn ? _recoveredEmail : null,
        verificationEmail: _page == _EntryPage.signIn
            ? _verificationEmail
            : null,
      ),
      _EntryPage.demo => PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _backFromDemo();
        },
        child: _EntryWorkspace(
          profileName: 'Mert Aydın',
          profileEmail: 'mert.aydin@example.com',
          home: HomePreviewData.prototype,
          navigatorKey: _workspaceNavigator,
          onExit: () => _goTo(_demoReturnPage),
          onCreateAccount: () => _goTo(_EntryPage.signUp),
        ),
      ),
    };
  }
}

class _AuthenticatedEntry extends ConsumerStatefulWidget {
  const _AuthenticatedEntry({super.key});

  @override
  ConsumerState<_AuthenticatedEntry> createState() =>
      _AuthenticatedEntryState();
}

class _AuthenticatedEntryState extends ConsumerState<_AuthenticatedEntry> {
  final _navigatorKey = GlobalKey<NavigatorState>();
  HomePreviewData? _home;
  bool _savingSetup = false;
  bool _signingOut = false;

  final _setupId = const Uuid().v4();
  Future<void> _finishSetup(
    double salary,
    int day,
    double openingBalance,
  ) async {
    if (_savingSetup || _signingOut) return;
    setState(() => _savingSetup = true);
    try {
      await ref
          .read(currentUserProvider.notifier)
          .setup(
            _setupId,
            SalarySettings(
              amountMinor: (salary * 100).round(),
              payday: day,
              currency: ref.read(finoCurrencyProvider),
            ),
            (openingBalance * 100).round(),
          );
    } on Exception catch (error) {
      _showFailure(error);
    } finally {
      if (mounted) setState(() => _savingSetup = false);
    }
  }

  Future<void> _signOut() async {
    if (_signingOut || _savingSetup) return;
    _signingOut = true;
    try {
      await ref.read(authSessionProvider.notifier).signOut();
    } on Exception catch (error) {
      _showFailure(error);
    } finally {
      _signingOut = false;
    }
  }

  void _showFailure(Object error) {
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(authFailureMessage(l10n, error))));
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = ref.watch(currentUserProvider);
    final user = currentUser.value;
    if (user == null) {
      if (currentUser case AsyncError(:final error)) {
        final l10n = AppLocalizations.of(context);
        return Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    authFailureMessage(l10n, error),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () => ref.invalidate(currentUserProvider),
                    child: Text(l10n.entryProfileRetry),
                  ),
                  TextButton(
                    onPressed: _signOut,
                    child: Text(l10n.profileLogout),
                  ),
                ],
              ),
            ),
          ),
        );
      }
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final salary = user.salary;
    if (salary == null) {
      return PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _signOut();
        },
        child: EntrySalaryScreen(
          onBack: _signOut,
          onContinue: _finishSetup,
          isSaving: _savingSetup,
        ),
      );
    }
    final provider = financeSnapshotProvider(user.id);
    final finance = ref.watch(provider);
    final snapshot = finance.value;
    if (snapshot == null) {
      final l10n = AppLocalizations.of(context);
      return Scaffold(
        body: Center(
          child: finance.hasError
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(l10n.financeLoadFailed),
                    FilledButton(
                      onPressed: () => ref.invalidate(provider),
                      child: Text(l10n.entryProfileRetry),
                    ),
                    TextButton(
                      onPressed: _signOut,
                      child: Text(l10n.profileLogout),
                    ),
                  ],
                )
              : const CircularProgressIndicator(),
        ),
      );
    }
    final home = _home ??= snapshot.toHome(user);
    return NavigatorPopHandler<void>(
      onPopWithResult: (_) => _navigatorKey.currentState?.maybePop(),
      child: _EntryWorkspace(
        profileName: user.name,
        profileEmail: user.email,
        home: home,
        repository: ref.watch(financeRepositoryProvider),
        cursor: snapshot.history.cursor,
        navigatorKey: _navigatorKey,
        onExit: _signOut,
      ),
    );
  }
}

class _EntryWorkspace extends StatelessWidget {
  const _EntryWorkspace({
    required this.profileName,
    required this.profileEmail,
    required this.home,
    required this.navigatorKey,
    required this.onExit,
    this.onCreateAccount,
    this.repository,
    this.cursor,
  });

  final String profileName;
  final String profileEmail;
  final HomePreviewData home;
  final FinanceRepository? repository;
  final String? cursor;
  final GlobalKey<NavigatorState> navigatorKey;
  final VoidCallback onExit;
  final VoidCallback? onCreateAccount;

  @override
  Widget build(BuildContext context) {
    final createAccount = onCreateAccount;
    final navigator = Navigator(
      key: navigatorKey,
      onGenerateRoute: (settings) => MaterialPageRoute<void>(
        settings: settings,
        builder: (_) => FinmanageShell(
          onSignOut: onExit,
          profileName: profileName,
          profileEmail: profileEmail,
        ),
      ),
    );
    return ProviderScope(
      overrides: [
        homePreviewProvider.overrideWith(
          () => HomePreviewController(home, repository, cursor),
        ),
        subscriptionProvider.overrideWith(
          () => createAccount == null
              ? SubscriptionController(const [])
              : SubscriptionController(),
        ),
        statisticsPremiumDemoProvider.overrideWith(StatisticsPremiumDemo.new),
      ],
      child: createAccount != null
          ? Material(
              color: context.finoColors.bg,
              child: SafeArea(
                bottom: false,
                child: Column(
                  children: [
                    DemoModeBanner(
                      onExit: onExit,
                      onCreateAccount: createAccount,
                    ),
                    Expanded(child: navigator),
                  ],
                ),
              ),
            )
          : navigator,
    );
  }
}
