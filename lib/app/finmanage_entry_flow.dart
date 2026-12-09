import 'package:finmanage/core/theme/fino_theme.dart';
import 'package:finmanage/features/entry/presentation/entry_auth_screen.dart';
import 'package:finmanage/features/entry/presentation/entry_salary_screen.dart';
import 'package:finmanage/features/entry/presentation/onboarding_screen.dart';
import 'package:finmanage/features/entry/presentation/widgets/demo_mode_banner.dart';
import 'package:finmanage/features/home/data/home_preview_data.dart';
import 'package:finmanage/features/home/providers/home_preview_provider.dart';
import 'package:finmanage/features/statistics/providers/statistics_access_provider.dart';
import 'package:finmanage/features/transactions/providers/subscription_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'finmanage_shell.dart';

enum _EntryPage { onboarding, signIn, signUp, salary, workspace }

class FinmanageEntryFlow extends StatefulWidget {
  const FinmanageEntryFlow({super.key});

  @override
  State<FinmanageEntryFlow> createState() => _FinmanageEntryFlowState();
}

class _FinmanageEntryFlowState extends State<FinmanageEntryFlow> {
  static const _demoProfile = EntryAccountDraft(
    name: 'Mert Aydın',
    email: 'mert.aydin@example.com',
  );

  final _workspaceNavigator = GlobalKey<NavigatorState>();
  _EntryPage _page = _EntryPage.onboarding;
  _EntryPage _demoReturnPage = _EntryPage.onboarding;
  EntryAccountDraft? _draft;
  _WorkspaceSession? _session;

  void _goTo(_EntryPage page) {
    FocusManager.instance.primaryFocus?.unfocus();
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    setState(() => _page = page);
  }

  void _openDemo() {
    _demoReturnPage = _page;
    _session = _WorkspaceSession(
      profile: _demoProfile,
      home: HomePreviewData.prototype,
      isDemo: true,
    );
    _goTo(_EntryPage.workspace);
  }

  void _beginRegistration(EntryAccountDraft draft) {
    _draft = draft;
    _goTo(_EntryPage.salary);
  }

  void _finishRegistration(double salary) {
    final draft = _draft;
    if (draft == null) return;
    final sample = HomePreviewData.prototype;
    _session = _WorkspaceSession(
      profile: draft,
      home: sample.copyWith(
        firstName: draft.name.split(RegExp(r'\s+')).first,
        monthlySalary: salary,
        monthlyIncome: sample.monthlyIncome - sample.monthlySalary + salary,
      ),
      isDemo: false,
    );
    _draft = null;
    _goTo(_EntryPage.workspace);
  }

  void _leaveWorkspace({bool createAccount = false}) {
    final returnPage = switch ((createAccount, _session?.isDemo)) {
      (true, _) => _EntryPage.signUp,
      (false, true) => _demoReturnPage,
      _ => _EntryPage.signIn,
    };
    _session = null;
    _draft = null;
    _goTo(returnPage);
  }

  Future<void> _back() async {
    switch (_page) {
      case _EntryPage.workspace:
        final navigator = _workspaceNavigator.currentState;
        if (navigator != null && navigator.canPop()) {
          await navigator.maybePop();
        } else {
          _leaveWorkspace();
        }
      case _EntryPage.salary:
        _draft = null;
        _goTo(_EntryPage.signUp);
      case _EntryPage.signIn:
      case _EntryPage.signUp:
        _goTo(_EntryPage.onboarding);
      case _EntryPage.onboarding:
        break;
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: _page == _EntryPage.onboarding,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) _back();
    },
    child: switch (_page) {
      _EntryPage.onboarding => OnboardingScreen(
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
        onCreate: _beginRegistration,
      ),
      _EntryPage.salary => EntrySalaryScreen(
        onBack: _back,
        onContinue: _finishRegistration,
      ),
      _EntryPage.workspace => _EntryWorkspace(
        session: _session!,
        navigatorKey: _workspaceNavigator,
        onExit: () => _leaveWorkspace(),
        onCreateAccount: () => _leaveWorkspace(createAccount: true),
      ),
    },
  );
}

class _WorkspaceSession {
  const _WorkspaceSession({
    required this.profile,
    required this.home,
    required this.isDemo,
  });

  final EntryAccountDraft profile;
  final HomePreviewData home;
  final bool isDemo;
}

class _EntryWorkspace extends StatelessWidget {
  const _EntryWorkspace({
    required this.session,
    required this.navigatorKey,
    required this.onExit,
    required this.onCreateAccount,
  });

  final _WorkspaceSession session;
  final GlobalKey<NavigatorState> navigatorKey;
  final VoidCallback onExit;
  final VoidCallback onCreateAccount;

  @override
  Widget build(BuildContext context) {
    final navigator = Navigator(
      key: navigatorKey,
      onGenerateRoute: (settings) => MaterialPageRoute<void>(
        settings: settings,
        builder: (_) => FinmanageShell(
          onSignOut: onExit,
          profileName: session.profile.name,
          profileEmail: session.profile.email,
        ),
      ),
    );
    // The nested navigator keeps pages and sheets in the same provider scope.
    // Leaving this workspace disposes the sample state with it.
    return ProviderScope(
      overrides: [
        homePreviewProvider.overrideWith(
          () => HomePreviewController(session.home),
        ),
        subscriptionProvider.overrideWith(SubscriptionController.new),
        statisticsPremiumDemoProvider.overrideWith(StatisticsPremiumDemo.new),
      ],
      child: session.isDemo
          ? Material(
              color: context.finoColors.bg,
              child: SafeArea(
                bottom: false,
                child: Column(
                  children: [
                    DemoModeBanner(
                      onExit: onExit,
                      onCreateAccount: onCreateAccount,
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
