import 'package:finmanage/core/settings/shared_preferences_provider.dart';
import 'package:finmanage/core/theme/fino_theme.dart';
import 'package:finmanage/features/auth/data/auth_session.dart';
import 'package:finmanage/features/auth/presentation/auth_failure_message.dart';
import 'package:finmanage/features/auth/providers/auth_session_provider.dart';
import 'package:finmanage/features/entry/presentation/entry_auth_screen.dart';
import 'package:finmanage/features/entry/presentation/entry_salary_screen.dart';
import 'package:finmanage/features/entry/presentation/onboarding_screen.dart';
import 'package:finmanage/features/entry/presentation/widgets/demo_mode_banner.dart';
import 'package:finmanage/features/home/data/home_preview_data.dart';
import 'package:finmanage/features/home/providers/home_preview_provider.dart';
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

  void _goTo(_EntryPage page) {
    FocusManager.instance.primaryFocus?.unfocus();
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    setState(() => _page = page);
  }

  void _openDemo() {
    _demoReturnPage = _page;
    _goTo(_EntryPage.demo);
  }

  void _verificationRequired(String email) {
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
        _goTo(_EntryPage.signIn);
      }
    });
    if (auth.value case final session?) {
      return _AuthenticatedEntry(
        key: ValueKey(session.account.id),
        account: session.account,
      );
    }
    if (auth.isLoading && _page != _EntryPage.demo) {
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
  const _AuthenticatedEntry({super.key, required this.account});

  final AuthAccount account;

  @override
  ConsumerState<_AuthenticatedEntry> createState() =>
      _AuthenticatedEntryState();
}

class _AuthenticatedEntryState extends ConsumerState<_AuthenticatedEntry> {
  final _navigatorKey = GlobalKey<NavigatorState>();
  late final String _salarySetupKey = 'entry.salarySetup.${widget.account.id}';
  late HomePreviewData? _home =
      ref.read(sharedPreferencesProvider).getBool(_salarySetupKey) == true
      ? _initialHome()
      : null;
  bool _savingSetup = false;
  bool _signingOut = false;

  HomePreviewData _initialHome({double salary = 0}) => HomePreviewData.empty(
    firstName: widget.account.displayName.split(RegExp(r'\s+')).first,
    monthlySalary: salary,
  );

  Future<void> _finishSetup(double salary) async {
    if (_savingSetup || _signingOut) return;
    _savingSetup = true;
    try {
      await ref.read(sharedPreferencesProvider).setBool(_salarySetupKey, true);
      if (mounted) setState(() => _home = _initialHome(salary: salary));
    } on Exception catch (error) {
      _showFailure(error);
    } finally {
      _savingSetup = false;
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
    final home = _home;
    if (home == null) {
      return PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _signOut();
        },
        child: EntrySalaryScreen(onBack: _signOut, onContinue: _finishSetup),
      );
    }
    return NavigatorPopHandler<void>(
      onPopWithResult: (_) => _navigatorKey.currentState?.maybePop(),
      child: _EntryWorkspace(
        profileName: widget.account.displayName,
        profileEmail: widget.account.email,
        home: home,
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
  });

  final String profileName;
  final String profileEmail;
  final HomePreviewData home;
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
        homePreviewProvider.overrideWith(() => HomePreviewController(home)),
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
