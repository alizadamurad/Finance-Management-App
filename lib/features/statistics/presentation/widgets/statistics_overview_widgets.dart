import 'package:finmanage/core/currency/currency_symbol_scope.dart';
import 'package:finmanage/core/formatting/currency_formatter.dart';
import 'package:finmanage/core/theme/fino_colors.dart';
import 'package:finmanage/core/theme/fino_design_tokens.dart';
import 'package:finmanage/core/theme/fino_theme.dart';
import 'package:finmanage/features/home/data/home_preview_data.dart';
import 'package:finmanage/features/home/presentation/home_preview_localizations.dart';
import 'package:finmanage/features/statistics/data/statistics_preview_data.dart';
import 'package:finmanage/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

part 'category_comparison_card.dart';

class StatisticsWrappedBanner extends StatelessWidget {
  const StatisticsWrappedBanner({super.key, this.sample = false});
  final bool sample;
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.finoColors;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: colors.wrappedGradient,
        borderRadius: FinoRadius.all(FinoRadius.wrappedCard),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.16),
                    borderRadius: FinoRadius.all(FinoRadius.pill),
                  ),
                  child: Text(
                    sample ? l10n.statsSampleTitle : l10n.statsWrappedLabel,
                    style: context.finoText.labelSmall?.copyWith(
                      color: const Color(0xFFE0E7FF),
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  sample ? l10n.statsSampleBody : l10n.statsWrappedHeadline,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.finoText.bodyMedium?.copyWith(
                    color: Colors.white,
                    fontSize: 13,
                    height: 1.25,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.16),
              borderRadius: FinoRadius.all(12),
            ),
            child: const Icon(
              LucideIcons.chevronRight,
              size: 17,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class SafeToSpendCard extends StatelessWidget {
  const SafeToSpendCard({
    super.key,
    required this.home,
    required this.preview,
    required this.currencySymbol,
    required this.expanded,
    required this.onToggle,
  });

  final HomePreviewData home;
  final StatisticsPreviewData preview;
  final String currencySymbol;
  final bool expanded;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.finoColors;
    final income = home.monthlyIncome;
    final expenses = home.monthlyExpenses;
    final upcoming = home.monthlySubscriptions;
    final safeToSpend = home.monthlyBalance - preview.plannedSavings;
    final spentPercent = preview.monthlyBudget <= 0
        ? 0
        : (home.monthlyExpenseTotal / preview.monthlyBudget * 100).round();
    final healthyPace = preview.calendarElapsedPercent >= spentPercent;
    final paceDelta = (preview.calendarElapsedPercent - spentPercent).abs();
    final locale = Localizations.localeOf(context);
    String money(double value) =>
        CurrencyFormatter.format(value, locale: locale, symbol: currencySymbol);

    return _StatisticsCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.statsSafeToSpend,
                        style: context.finoText.labelMedium?.copyWith(
                          color: colors.textSecondary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    _StatusBadge(
                      label: safeToSpend >= 0
                          ? l10n.statsNetSafe
                          : l10n.statsBudgetExceeded,
                      color: safeToSpend >= 0 ? colors.safe : colors.danger,
                      background: safeToSpend >= 0
                          ? colors.safeBg
                          : colors.dangerBg,
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Text(
                        money(safeToSpend),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.finoText.headlineMedium?.copyWith(
                          color: safeToSpend >= 0
                              ? colors.textPrimary
                              : colors.danger,
                          fontSize: 30,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.6,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          l10n.statsDays(preview.remainingDays),
                          style: context.finoText.labelSmall?.copyWith(
                            fontSize: 10,
                            color: colors.textSecondary,
                          ),
                        ),
                        Text(
                          '${money((safeToSpend / (preview.remainingDays == 0 ? 1 : preview.remainingDays)).clamp(0, double.infinity))}${l10n.statsPerDaySuffix}',
                          style: context.finoText.labelMedium?.copyWith(
                            color: colors.safe,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(11),
                  decoration: BoxDecoration(
                    color: colors.subtleBg,
                    borderRadius: FinoRadius.all(14),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              l10n.statsCashBurn,
                              style: context.finoText.labelMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          Flexible(
                            flex: 2,
                            child: _StatusBadge(
                              label: preview.monthlyBudget <= 0
                                  ? "—"
                                  : healthyPace
                                  ? l10n.statsControlledPace(paceDelta)
                                  : l10n.statsFastPace(paceDelta),
                              color: healthyPace ? colors.safe : colors.danger,
                              background: healthyPace
                                  ? colors.safeBg
                                  : colors.dangerBg,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      _PaceBar(
                        label: l10n.statsCalendarElapsed(
                          preview.calendarElapsedPercent,
                        ),
                        percent: preview.calendarElapsedPercent,
                        color: colors.textSecondary,
                      ),
                      const SizedBox(height: 8),
                      _PaceBar(
                        label: l10n.statsBudgetUsed(spentPercent),
                        percent: spentPercent,
                        color: healthyPace ? colors.safe : colors.danger,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: colors.cardBorder),
          InkWell(
            splashColor: Colors.transparent,
            onTap: onToggle,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
              child: Row(
                children: [
                  Icon(LucideIcons.calculator, size: 15, color: colors.safe),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Text(
                      l10n.statsCalculationBreakdown,
                      style: context.finoText.labelMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Text(
                    expanded ? l10n.statsHide : l10n.statsViewDetails,
                    style: context.finoText.labelSmall?.copyWith(
                      color: colors.safe,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    expanded ? LucideIcons.chevronUp : LucideIcons.chevronDown,
                    size: 14,
                    color: colors.safe,
                  ),
                ],
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeInOutCubic,
            alignment: Alignment.topCenter,
            child: expanded
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(16, 3, 16, 14),
                    child: Column(
                      children: [
                        _BreakdownLine(
                          label: l10n.statsMonthlyIncome,
                          amount: money(income),
                          color: colors.safe,
                        ),
                        _BreakdownLine(
                          label: l10n.statsCarry,
                          amount: money(home.carryover),
                        ),
                        _BreakdownLine(
                          label: l10n.statsCurrentExpenses,
                          amount: '−${money(expenses)}',
                        ),
                        _BreakdownLine(
                          label: l10n.transactionsSubscriptions,
                          amount: '−${money(upcoming)}',
                        ),
                        _BreakdownLine(
                          label: l10n.goalActivity,
                          amount: money(home.withdrawn - home.deposited),
                        ),
                        _BreakdownLine(
                          label: l10n.statsPayments,
                          amount: '−${money(home.repayments)}',
                        ),
                        _BreakdownLine(
                          label: l10n.statsCollected,
                          amount: money(home.collections),
                        ),
                        _BreakdownLine(
                          label: l10n.statsPlannedSavings,
                          amount: '−${money(preview.plannedSavings)}',
                          color: colors.ai,
                        ),
                        Divider(color: colors.cardBorder),
                        _BreakdownLine(
                          label: l10n.statsNetAvailable,
                          amount: money(safeToSpend),
                          bold: true,
                        ),
                      ],
                    ),
                  )
                : const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }
}

class _PaceBar extends StatelessWidget {
  const _PaceBar({
    required this.label,
    required this.percent,
    required this.color,
  });
  final String label;
  final int percent;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final colors = context.finoColors;
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: context.finoText.labelSmall?.copyWith(
                  color: colors.textSecondary,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Text(
              '$percent%',
              style: context.finoText.labelSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: color,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: FinoRadius.all(FinoRadius.pill),
          child: LinearProgressIndicator(
            value: (percent / 100).clamp(0, 1),
            minHeight: 6,
            backgroundColor: colors.cardBorder,
            valueColor: AlwaysStoppedAnimation(color),
          ),
        ),
      ],
    );
  }
}

class _BreakdownLine extends StatelessWidget {
  const _BreakdownLine({
    required this.label,
    required this.amount,
    this.color,
    this.bold = false,
  });
  final String label;
  final String amount;
  final Color? color;
  final bool bold;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: context.finoText.labelSmall?.copyWith(
              color: bold
                  ? context.finoColors.textPrimary
                  : context.finoColors.textSecondary,
              fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
            ),
          ),
        ),
        Text(
          amount,
          style: context.finoText.labelSmall?.copyWith(
            color: color,
            fontWeight: FontWeight.w800,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    ),
  );
}

class StreakOverviewCard extends StatelessWidget {
  const StreakOverviewCard({super.key, required this.home});
  final HomePreviewData home;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.finoColors;
    final underLimit =
        home.dailyLimit > 0 && home.todaySpent <= home.dailyLimit;
    final streak = underLimit ? home.dailyStreakBeforeToday + 1 : 0;
    final passed = home.dailyLimit <= 0
        ? 0
        : List.generate(
            30,
            (i) => home.referenceDate.subtract(Duration(days: i)),
          ).where((date) => home.spendingOn(date) <= home.dailyLimit).length;
    final percent = (passed / 30 * 100).round();
    final days = home.weeklySpending;
    return _StatisticsCard(
      child: Column(
        children: [
          Row(
            children: [
              _IconTile(
                icon: underLimit ? LucideIcons.flame : LucideIcons.shield,
                color: underLimit ? colors.warn : colors.danger,
                background: underLimit ? colors.warnBg : colors.dangerBg,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      home.dailyLimit <= 0
                          ? l10n.homeLimitNotSet
                          : underLimit
                          ? l10n.statsDailyStreak(streak)
                          : l10n.statsStreakBroken,
                      style: context.finoText.titleSmall?.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      l10n.statsZeroSpendDays,
                      style: context.finoText.labelSmall?.copyWith(
                        fontSize: 10.5,
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              _StatusBadge(
                label: l10n.statsBestStreak(
                  home.bestDailyStreak > streak ? home.bestDailyStreak : streak,
                ),
                color: colors.safe,
                background: colors.safeBg,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: List.generate(7, (index) {
              final date = home.weekStartDate.add(Duration(days: index));
              final amount = days[index];
              final today = DateUtils.isSameDay(
                date,
                DateUtils.dateOnly(home.referenceDate),
              );
              final future = amount == null;
              final noSpend = amount == 0;
              final withinLimit =
                  amount != null &&
                  amount > 0 &&
                  (home.dailyLimit <= 0 || amount <= home.dailyLimit);
              final over =
                  amount != null &&
                  home.dailyLimit > 0 &&
                  amount > home.dailyLimit;
              final bg = noSpend
                  ? colors.aiBg
                  : withinLimit
                  ? colors.safeBg
                  : over
                  ? colors.dangerBg
                  : colors.subtleBg;
              final border = noSpend
                  ? colors.ai.withValues(alpha: 0.3)
                  : withinLimit
                  ? colors.safe.withValues(alpha: 0.3)
                  : over
                  ? colors.danger.withValues(alpha: 0.3)
                  : colors.cardBorder;
              return Expanded(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  padding: const EdgeInsets.symmetric(
                    vertical: 7,
                    horizontal: 1,
                  ),
                  decoration: BoxDecoration(
                    color: bg,
                    borderRadius: FinoRadius.all(11),
                    border: Border.all(
                      color: today ? colors.textPrimary : border,
                      width: today ? 1.5 : 1,
                    ),
                  ),
                  child: Column(
                    children: [
                      SizedBox(
                        width: double.infinity,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            today
                                ? l10n.homeTodayShort
                                : _weekdayLabel(l10n, index + 1),
                            style: context.finoText.labelSmall?.copyWith(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 5),
                      if (noSpend)
                        Text(
                          '0',
                          style: context.finoText.labelMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: colors.ai,
                          ),
                        )
                      else
                        Icon(
                          noSpend
                              ? LucideIcons.sparkles
                              : withinLimit
                              ? LucideIcons.check
                              : over
                              ? LucideIcons.x
                              : LucideIcons.minus,
                          size: 13,
                          color: noSpend
                              ? colors.ai
                              : withinLimit
                              ? colors.safe
                              : over
                              ? colors.danger
                              : colors.textSecondary,
                        ),
                      const SizedBox(height: 3),
                      Text(
                        future
                            ? l10n.statsWaiting
                            : noSpend
                            ? CurrencySymbolScope.of(context)
                            : withinLimit
                            ? today
                                  ? l10n.statsWithinLimit
                                  : _moneyCompact(amount, context)
                            : l10n.statsOverLimitShort,
                        maxLines: 1,
                        overflow: TextOverflow.clip,
                        style: context.finoText.labelSmall?.copyWith(
                          fontSize: 8,
                          fontWeight: FontWeight.w700,
                          color: noSpend
                              ? colors.ai
                              : withinLimit
                              ? colors.safe
                              : over
                              ? colors.danger
                              : colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: colors.subtleBg,
              borderRadius: FinoRadius.all(12),
            ),
            child: Text(
              home.dailyLimit <= 0
                  ? l10n.homeLimitNotSet
                  : l10n.statsStreakCompliance(
                      passed,
                      _moneyCompact(home.dailyLimit, context),
                      percent,
                    ),
              style: context.finoText.labelSmall?.copyWith(
                color: colors.textSecondary,
                fontSize: 10.5,
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class SavingsRateCard extends StatelessWidget {
  const SavingsRateCard({
    super.key,
    required this.home,
    required this.preview,
    required this.currencySymbol,
  });
  final HomePreviewData home;
  final StatisticsPreviewData preview;
  final String currencySymbol;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.finoColors;
    final variable = home.monthlyExpenses - preview.fixedBills;
    final fixed =
        home.monthlySubscriptions + preview.fixedBills + home.repayments;
    final saved = (home.monthlyIncome - fixed - variable)
        .clamp(0, double.infinity)
        .toDouble();
    final base = fixed + variable + saved;
    final income = base > 0 ? base : 1.0;
    final fixedPercent = (fixed / income * 100).round().clamp(0, 100);
    final variablePercent = (variable / income * 100).round().clamp(
      0,
      100 - fixedPercent,
    );
    final savedPercent = base == 0
        ? 0
        : (100 - fixedPercent - variablePercent).clamp(0, 100);
    final locale = Localizations.localeOf(context);
    String money(double amount) => CurrencyFormatter.format(
      amount,
      locale: locale,
      symbol: currencySymbol,
    );
    return _StatisticsCard(
      child: AnimatedSize(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeInOutCubic,
        alignment: Alignment.topCenter,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.statsSavingsBalance,
                    style: context.finoText.titleSmall?.copyWith(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                _StatusBadge(
                  label: savedPercent >= 20
                      ? l10n.statsAboveRule
                      : l10n.statsBalanced,
                  color: savedPercent >= 20 ? colors.safe : colors.warn,
                  background: savedPercent >= 20
                      ? colors.safeBg
                      : colors.warnBg,
                ),
              ],
            ),
            const SizedBox(height: 7),
            Text(
              fixed + variable > home.monthlyIncome
                  ? l10n.statsOverspent
                  : l10n.statsAllocationHint,
              style: context.finoText.labelSmall?.copyWith(
                color: colors.textSecondary,
                height: 1.3,
              ),
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: FinoRadius.all(FinoRadius.pill),
              child: SizedBox(
                height: 13,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      flex: fixedPercent,
                      child: ColoredBox(color: colors.ai),
                    ),
                    const SizedBox(width: 2),
                    Expanded(
                      flex: variablePercent,
                      child: ColoredBox(color: colors.warn),
                    ),
                    const SizedBox(width: 2),
                    Expanded(
                      flex: savedPercent,
                      child: ColoredBox(color: colors.safe),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _AllocationLegend(
                    label: l10n.statsFixedLoad,
                    percent: fixedPercent,
                    amount: money(fixed),
                    color: colors.ai,
                  ),
                ),
                const SizedBox(width: 5),
                Expanded(
                  child: _AllocationLegend(
                    label: l10n.statsVariableExpenses,
                    percent: variablePercent,
                    amount: money(variable),
                    color: colors.warn,
                  ),
                ),
                const SizedBox(width: 5),
                Expanded(
                  child: _AllocationLegend(
                    label: l10n.statsSavings,
                    percent: savedPercent,
                    amount: money(saved),
                    color: colors.safe,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _AllocationLegend extends StatelessWidget {
  const _AllocationLegend({
    required this.label,
    required this.percent,
    required this.amount,
    required this.color,
  });
  final String label;
  final int percent;
  final String amount;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final colors = context.finoColors;
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: colors.subtleBg,
        borderRadius: FinoRadius.all(11),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.finoText.labelSmall?.copyWith(
                    fontSize: 9,
                    color: colors.textSecondary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '$percent% · $amount',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.finoText.labelSmall?.copyWith(
              fontSize: 9,
              fontWeight: FontWeight.w800,
              color: color,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class WeeklyPeakCard extends StatelessWidget {
  const WeeklyPeakCard({
    super.key,
    required this.home,
    required this.currencySymbol,
    required this.selectedDay,
    required this.onSelectDay,
  });
  final HomePreviewData home;
  final String currencySymbol;
  final int selectedDay;
  final ValueChanged<int> onSelectDay;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.finoColors;
    final spends = home.weeklySpending;
    final maxSpend = spends.whereType<double>().fold<double>(
      home.dailyLimit,
      (a, b) => a > b ? a : b,
    );
    final selected = spends[selectedDay] ?? 0;
    final date = home.weekStartDate.add(Duration(days: selectedDay));
    TransactionPreview? peak;
    for (final t in home.transactions) {
      if (t.isExpense &&
          DateUtils.isSameDay(t.date, date) &&
          t.amount > (peak?.amount ?? 0)) {
        peak = t;
      }
    }
    final detail = peak == null
        ? (spends[selectedDay] == null ? l10n.statsWaiting : l10n.statsNoSpend)
        : '${transactionCategoryLabel(l10n, peak.category)} (${CurrencyFormatter.format(peak.amount, locale: Localizations.localeOf(context), symbol: currencySymbol)})';
    final peakSpend = spends.whereType<double>().fold<double>(
      0,
      (a, b) => a > b ? a : b,
    );
    final locale = Localizations.localeOf(context);
    String money(double amount) => CurrencyFormatter.format(
      amount,
      locale: locale,
      symbol: currencySymbol,
    );
    return _StatisticsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.statsWeeklyPeak,
                  style: context.finoText.titleSmall?.copyWith(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Text(
                '${l10n.statsLimitLabel}: ${money(home.dailyLimit)}',
                style: context.finoText.labelSmall?.copyWith(
                  color: colors.textSecondary,
                  fontSize: 10.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 128,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: List.generate(7, (index) {
                final amount = spends[index];
                final isSelected = selectedDay == index;
                final isToday = DateUtils.isSameDay(
                  home.weekStartDate.add(Duration(days: index)),
                  DateUtils.dateOnly(home.referenceDate),
                );
                final maxHeight = (amount == null || amount == 0)
                    ? 6.0
                    : (amount / maxSpend * 76).clamp(14.0, 76.0);
                final isPeak =
                    amount != null && amount == peakSpend && peakSpend > 0;
                final barColor = isPeak
                    ? colors.danger
                    : amount == null
                    ? colors.cardBorder
                    : home.dailyLimit > 0 && amount > home.dailyLimit
                    ? colors.danger
                    : colors.safe;
                return Expanded(
                  child: InkWell(
                    onTap: () => onSelectDay(index),
                    borderRadius: FinoRadius.all(10),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          SizedBox(
                            height: 22,
                            child: isPeak
                                ? Center(
                                    child: _StatusBadge(
                                      label: l10n.statsPeak,
                                      color: colors.danger,
                                      background: colors.dangerBg,
                                    ),
                                  )
                                : Center(
                                    child: Text(
                                      amount == null ? '' : money(amount),
                                      maxLines: 1,
                                      overflow: TextOverflow.clip,
                                      style: context.finoText.labelSmall
                                          ?.copyWith(
                                            fontSize: 8,
                                            color: colors.textSecondary,
                                          ),
                                    ),
                                  ),
                          ),
                          const Spacer(),
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            width: 25,
                            height: maxHeight,
                            decoration: BoxDecoration(
                              color: barColor.withValues(
                                alpha: isSelected ? 1 : 0.68,
                              ),
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(9),
                              ),
                              border: isSelected
                                  ? Border.all(
                                      color: colors.textPrimary,
                                      width: 1.5,
                                    )
                                  : null,
                            ),
                          ),
                          const SizedBox(height: 5),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              isToday
                                  ? l10n.homeTodayShort
                                  : _weekdayLabel(l10n, index + 1),
                              style: context.finoText.labelSmall?.copyWith(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w700,
                                color: isToday
                                    ? colors.safe
                                    : isSelected
                                    ? colors.textPrimary
                                    : colors.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: 7),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: colors.subtleBg,
              borderRadius: FinoRadius.all(11),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '${_weekdayLabel(l10n, selectedDay + 1)} · $detail',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.finoText.labelSmall?.copyWith(
                      color: colors.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Text(
                  money(selected),
                  style: context.finoText.labelMedium?.copyWith(
                    color:
                        selected == peakSpend && peakSpend > 0 ||
                            home.dailyLimit > 0 && selected > home.dailyLimit
                        ? colors.danger
                        : colors.safe,
                    fontWeight: FontWeight.w800,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({
    required this.label,
    required this.color,
    required this.background,
  });
  final String label;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
    decoration: BoxDecoration(
      color: background,
      borderRadius: FinoRadius.all(FinoRadius.pill),
    ),
    child: Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: context.finoText.labelSmall?.copyWith(
        fontSize: 9.5,
        color: color,
        fontWeight: FontWeight.w800,
      ),
    ),
  );
}

class _IconTile extends StatelessWidget {
  const _IconTile({
    required this.icon,
    required this.color,
    required this.background,
  });
  final IconData icon;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) => Container(
    width: 38,
    height: 38,
    decoration: BoxDecoration(
      color: background,
      borderRadius: FinoRadius.all(14),
    ),
    child: Icon(icon, size: 19, color: color),
  );
}

class _StatisticsCard extends StatelessWidget {
  const _StatisticsCard({
    required this.child,
    this.padding = const EdgeInsets.all(15),
  });
  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final colors = context.finoColors;
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: colors.cardBg,
        borderRadius: FinoRadius.all(FinoRadius.card),
        border: Border.all(color: colors.cardBorder),
      ),
      child: child,
    );
  }
}

String _weekdayLabel(AppLocalizations l10n, int weekday) => switch (weekday) {
  DateTime.monday => l10n.weekdayMondayShort,
  DateTime.tuesday => l10n.weekdayTuesdayShort,
  DateTime.wednesday => l10n.weekdayWednesdayShort,
  DateTime.thursday => l10n.weekdayThursdayShort,
  DateTime.friday => l10n.weekdayFridayShort,
  DateTime.saturday => l10n.weekdaySaturdayShort,
  _ => l10n.weekdaySundayShort,
};

String _moneyCompact(double amount, BuildContext context) =>
    CurrencyFormatter.format(
      amount,
      locale: Localizations.localeOf(context),
      symbol: CurrencySymbolScope.of(context),
    );
