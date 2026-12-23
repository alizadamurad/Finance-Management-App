import 'package:finmanage/core/theme/fino_theme.dart';
import 'package:finmanage/features/finance/data/finance_repository.dart';
import 'package:finmanage/features/finance/presentation/finance_components.dart';
import 'package:finmanage/features/profile/data/current_user.dart';
import 'package:finmanage/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

import 'home_card.dart';
import 'home_header.dart';
import 'monthly_summary_strip.dart';
import 'next_salary_card.dart';

/// No account values are displayed until the session is verified by /me.
class HomeSkeleton extends StatefulWidget {
  const HomeSkeleton({
    super.key,
    this.user,
    this.account,
    this.onRetry,
    this.onSignOut,
  });

  final CurrentUser? user;
  final FinanceAccount? account;
  final VoidCallback? onRetry;
  final VoidCallback? onSignOut;

  @override
  State<HomeSkeleton> createState() => _HomeSkeletonState();
}

class _HomeSkeletonState extends State<HomeSkeleton>
    with SingleTickerProviderStateMixin {
  late final _pulse = AnimationController(
    vsync: this,
    lowerBound: .42,
    duration: const Duration(milliseconds: 850),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncAnimation();
  }

  @override
  void didUpdateWidget(covariant HomeSkeleton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if ((oldWidget.onRetry == null) != (widget.onRetry == null)) {
      _syncAnimation();
    }
  }

  void _syncAnimation() {
    if (widget.onRetry == null && !MediaQuery.disableAnimationsOf(context)) {
      if (!_pulse.isAnimating) _pulse.repeat(reverse: true);
    } else {
      _pulse.stop();
      _pulse.value = 1;
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.finoColors;
    final l = AppLocalizations.of(context);
    final user = widget.user;
    final salary = user?.salary;
    final account = widget.account;
    final retry = widget.onRetry;

    Widget bar(double width, [double height = 12]) => FadeTransition(
      opacity: _pulse,
      child: FractionallySizedBox(
        widthFactor: width,
        child: Container(
          height: height,
          decoration: BoxDecoration(
            color: colors.textSecondary.withValues(alpha: .20),
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
    );

    Widget panel() => HomeCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 14,
        children: [bar(.44), bar(.92, 16), bar(.64)],
      ),
    );

    Widget summary(String title) =>
        MonthlySummaryCard.loading(label: title, placeholder: bar(.74, 14));

    final today = DateTime.now();
    return Scaffold(
      backgroundColor: colors.bg,
      body: SafeArea(
        bottom: false,
        child: Semantics(
          liveRegion: true,
          label: retry == null ? l.homeLoading : null,
          child: ListView(
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            children: [
              if (user == null)
                SizedBox(
                  height: 45,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [bar(.26, 10), bar(.48, 21)],
                  ),
                )
              else
                HomeHeader(firstName: user.firstName, date: today),
              const SizedBox(height: 14),
              if (retry != null)
                HomeCard(
                  child: Column(
                    children: [
                      Text(l.financeLoadFailed, textAlign: TextAlign.center),
                      const SizedBox(height: 8),
                      Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 8,
                        children: [
                          FilledButton(
                            onPressed: retry,
                            child: Text(l.entryProfileRetry),
                          ),
                          TextButton(
                            onPressed: widget.onSignOut,
                            child: Text(l.profileLogout),
                          ),
                        ],
                      ),
                    ],
                  ),
                )
              else
                HomeCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 15,
                    children: [bar(.48, 18), bar(.75, 34), bar(1, 10)],
                  ),
                ),
              const SizedBox(height: 14),
              Row(
                spacing: 8,
                children: [
                  Expanded(flex: 5, child: summary(l.homeIncome)),
                  Expanded(flex: 5, child: summary(l.homeExpense)),
                  Expanded(
                    flex: 6,
                    child: account == null
                        ? summary(l.balanceTitle)
                        : MonthlySummaryCard(
                            label: l.balanceTitle,
                            value: cashLabel(
                              context,
                              account.balanceMinor / 100,
                              account.currency.symbol,
                            ),
                            valueColor: account.balanceMinor < 0
                                ? colors.danger
                                : null,
                          ),
                  ),
                ],
              ),
              if (salary == null || salary.repeatsMonthly) ...[
                const SizedBox(height: 14),
                if (salary == null)
                  HomeCard(
                    child: SizedBox(
                      height: 36,
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: bar(.68, 16),
                      ),
                    ),
                  )
                else
                  NextSalaryCard(
                    amount: salary.amount,
                    day: salary.payday,
                    nextDueOn: salary.nextDueOn,
                    date: today,
                    symbol: (account?.currency ?? salary.currency).symbol,
                  ),
              ],
              for (var i = 0; i < 4; i++) ...[
                const SizedBox(height: 14),
                panel(),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
