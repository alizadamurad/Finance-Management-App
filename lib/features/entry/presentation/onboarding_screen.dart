import 'dart:async';

import 'package:finmanage/core/theme/fino_theme.dart';
import 'package:finmanage/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'widgets/entry_components.dart';
import 'widgets/onboarding_example.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    super.key,
    required this.onSignUp,
    required this.onSignIn,
    required this.onDemo,
    this.sessionRestoreFailed = false,
  });

  final VoidCallback onSignUp;
  final VoidCallback onSignIn;
  final VoidCallback onDemo;
  final bool sessionRestoreFailed;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const _interval = Duration(seconds: 5);

  late final AppLifecycleListener _lifecycleListener;
  Timer? _rotation;
  var _example = EntryExample.budget;
  bool? _paused;
  bool _active = true;

  @override
  void initState() {
    super.initState();
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    _active = lifecycle == null || lifecycle == AppLifecycleState.resumed;
    _lifecycleListener = AppLifecycleListener(
      onStateChange: (state) {
        _active = state == AppLifecycleState.resumed;
        _scheduleRotation();
      },
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _paused ??= MediaQuery.disableAnimationsOf(context);
    _scheduleRotation();
  }

  void _scheduleRotation() {
    _rotation?.cancel();
    _rotation = null;
    if (_paused != false || !_active) return;

    _rotation = Timer.periodic(_interval, (_) {
      if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
      _advance();
    });
  }

  void _advance() {
    setState(() {
      _example = EntryExample
          .values[(_example.index + 1) % EntryExample.values.length];
    });
  }

  @override
  void dispose() {
    _rotation?.cancel();
    _lifecycleListener.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.finoColors;
    final text = context.finoText;
    final headline = text.headlineMedium?.copyWith(
      fontSize: 34,
      fontWeight: FontWeight.w800,
      letterSpacing: -1.3,
      height: 1.06,
    );
    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.topRight,
            radius: 1.3,
            colors: [colors.safeBg, colors.bg],
            stops: const [0, .75],
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(18, 12, 18, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const EntryHeader(),
                            if (widget.sessionRestoreFailed) ...[
                              const SizedBox(height: 12),
                              EntryNotice(message: l10n.authRestoreFailed),
                            ],
                            const SizedBox(height: 15),
                            Text.rich(
                              TextSpan(
                                style: headline,
                                children: [
                                  TextSpan(text: l10n.entryWelcomeTitle),
                                  const TextSpan(text: ' '),
                                  TextSpan(
                                    text: l10n.entryWelcomeAccent,
                                    style: TextStyle(color: colors.safe),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              l10n.entryWelcomeIntro,
                              style: text.bodyMedium?.copyWith(
                                color: colors.textSecondary,
                                height: 1.45,
                              ),
                            ),
                            const SizedBox(height: 15),
                            AnimatedSwitcher(
                              duration: MediaQuery.disableAnimationsOf(context)
                                  ? Duration.zero
                                  : const Duration(milliseconds: 240),
                              child: OnboardingExample(
                                key: ValueKey(_example),
                                example: _example,
                              ),
                            ),
                            Row(
                              children: [
                                Semantics(
                                  label: l10n.entryExampleProgress(
                                    (_example.index + 1).toString(),
                                    EntryExample.values.length.toString(),
                                  ),
                                  child: Row(
                                    spacing: 4,
                                    children: [
                                      for (final example in EntryExample.values)
                                        AnimatedContainer(
                                          duration:
                                              MediaQuery.disableAnimationsOf(
                                                context,
                                              )
                                              ? Duration.zero
                                              : const Duration(
                                                  milliseconds: 180,
                                                ),
                                          height: 5,
                                          width: example == _example ? 20 : 7,
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(
                                              9,
                                            ),
                                            color: example == _example
                                                ? colors.safe
                                                : colors.cardBorder,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                const Spacer(),
                                TextButton(
                                  onPressed: () {
                                    setState(
                                      () => _paused = !(_paused ?? false),
                                    );
                                    _scheduleRotation();
                                  },
                                  child: Text(
                                    _paused == true
                                        ? l10n.entryResume
                                        : l10n.entryPause,
                                    style: TextStyle(
                                      color: colors.textSecondary,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                                TextButton(
                                  onPressed: () {
                                    _advance();
                                    _scheduleRotation();
                                  },
                                  child: Text(
                                    l10n.entryNext,
                                    style: TextStyle(
                                      color: colors.textSecondary,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: 14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            spacing: 7,
                            children: [
                              EntryPrimaryButton(
                                label: l10n.entryCreateFree,
                                onPressed: widget.onSignUp,
                              ),
                              OutlinedButton.icon(
                                onPressed: widget.onDemo,
                                icon: Icon(
                                  LucideIcons.eye,
                                  size: 16,
                                  color: colors.safe,
                                ),
                                label: Text(
                                  l10n.entryExploreWithoutAccount,
                                  textAlign: TextAlign.center,
                                ),
                                style: OutlinedButton.styleFrom(
                                  minimumSize: const Size.fromHeight(46),
                                  backgroundColor: colors.cardBg,
                                  foregroundColor: colors.textPrimary,
                                  side: BorderSide(color: colors.cardBorder),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(13),
                                  ),
                                ),
                              ),
                              Wrap(
                                alignment: WrapAlignment.center,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text(
                                    l10n.entryHaveAccount,
                                    style: text.labelSmall?.copyWith(
                                      color: colors.textSecondary,
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: widget.onSignIn,
                                    child: Text(l10n.entrySignIn),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
