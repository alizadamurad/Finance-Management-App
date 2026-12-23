import 'package:finmanage/core/presentation/fino_bottom_sheet.dart';
import 'package:finmanage/core/formatting/currency_formatter.dart';
import 'package:finmanage/core/theme/fino_design_tokens.dart';
import 'package:finmanage/core/theme/fino_theme.dart';
import 'package:finmanage/features/home/presentation/home_preview_localizations.dart';
import 'package:finmanage/features/statistics/data/statistics_report_data.dart';
import 'package:finmanage/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'ai_analysis_components.dart';

class StatisticsPeriodTabs extends StatelessWidget {
  const StatisticsPeriodTabs({
    super.key,
    required this.history,
    required this.ai,
    required this.onChanged,
  });

  final bool history;
  final bool ai;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.finoColors;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: colors.cardBorder)),
      ),
      child: Row(
        spacing: 14,
        children: [
          for (final (label, isHistory) in [
            (l10n.statsPeriodCurrent, false),
            (l10n.statsPeriodHistory, true),
          ])
            Semantics(
              selected: history == isHistory,
              child: InkWell(
                onTap: () => onChanged(isHistory),
                borderRadius: FinoRadius.all(5),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 43),
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 3,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        width: 2,
                        color: history == isHistory
                            ? (ai ? colors.ai : colors.safe)
                            : Colors.transparent,
                      ),
                    ),
                  ),
                  child: Text(
                    label,
                    style: context.finoText.labelMedium?.copyWith(
                      color: history == isHistory
                          ? colors.textPrimary
                          : colors.textSecondary,
                      fontWeight: history == isHistory
                          ? FontWeight.w800
                          : FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class StatisticsHistory extends StatelessWidget {
  const StatisticsHistory({
    super.key,
    required this.reports,
    required this.ai,
    required this.isPremium,
    required this.onSelected,
  });

  final List<StatisticsReportData> reports;
  final bool ai;
  final bool isPremium;
  final ValueChanged<StatisticsReportData> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.finoColors;
    final formatter = DateFormat.yMMMM(
      Localizations.localeOf(context).toString(),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        Text(
          '${l10n.statsHistoryTitle} · ${l10n.statsHistorySample}',
          style: context.finoText.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        Text(
          ai && !isPremium ? l10n.statsHistoryAiRule : l10n.statsHistorySelect,
          style: context.finoText.bodySmall?.copyWith(
            color: colors.textSecondary,
          ),
        ),
        for (final (index, report) in reports.indexed)
          _HistoryMonthTile(
            month: formatter.format(report.month),
            locked: !isPremium && (ai || index != 0),
            onTap: () => onSelected(report),
          ),
        if (!isPremium && !ai)
          Text(
            l10n.statsHistoryFreeRule,
            textAlign: TextAlign.center,
            style: context.finoText.labelSmall?.copyWith(
              color: colors.textSecondary,
            ),
          ),
      ],
    );
  }
}

class _HistoryMonthTile extends StatelessWidget {
  const _HistoryMonthTile({
    required this.month,
    required this.locked,
    required this.onTap,
  });

  final String month;
  final bool locked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.finoColors;
    return Material(
      color: colors.cardBg,
      shape: RoundedRectangleBorder(
        borderRadius: FinoRadius.all(16),
        side: BorderSide(color: colors.cardBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            spacing: 9,
            children: [
              AiCardIcon(
                locked ? LucideIcons.lockKeyhole : LucideIcons.calendar,
                tone: locked ? AiCardTone.purple : AiCardTone.mint,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    Text(
                      month,
                      style: context.finoText.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      locked ? l10n.statsHistoryLocked : l10n.statsHistoryOpen,
                      style: context.finoText.labelSmall?.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                locked ? LucideIcons.lockKeyhole : LucideIcons.chevronRight,
                size: 15,
                color: locked ? colors.ai : colors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class StatisticsArchiveBanner extends StatelessWidget {
  const StatisticsArchiveBanner({
    super.key,
    required this.monthLabel,
    required this.onChangeMonth,
  });

  final String monthLabel;
  final VoidCallback onChangeMonth;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.finoColors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: colors.aiBg,
        borderRadius: FinoRadius.all(13),
        border: Border.all(color: colors.cardBorder),
      ),
      child: Row(
        spacing: 7,
        children: [
          const AiCardIcon(LucideIcons.calendar),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(
                  '${l10n.statsHistoryViewing} · ${l10n.statsHistorySample}',
                  style: context.finoText.labelSmall?.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
                Text(
                  monthLabel,
                  style: context.finoText.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 5),
              foregroundColor: colors.ai,
            ),
            onPressed: onChangeMonth,
            child: Text(l10n.statsHistoryChange, textAlign: TextAlign.end),
          ),
        ],
      ),
    );
  }
}

class ArchivedStatisticsOverview extends StatelessWidget {
  const ArchivedStatisticsOverview({
    super.key,
    required this.report,
    required this.currencySymbol,
  });

  final StatisticsReportData report;
  final String currencySymbol;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.finoColors;
    final text = context.finoText;
    final locale = Localizations.localeOf(context);
    final numbers = NumberFormat.decimalPattern(locale.toString());
    String money(num value) =>
        CurrencyFormatter.format(value, locale: locale, symbol: currencySymbol);
    final weeks = report.weeks;
    final max = weeks.fold(
      1.0,
      (peak, week) => week.amount > peak ? week.amount : peak,
    );
    final categories = report.categoryTotals.entries.toList()
      ..sort((first, second) => second.value.compareTo(first.value));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        AiReportCard(
          children: [
            Text(
              l10n.statsHistoryNet,
              style: text.titleSmall?.copyWith(fontWeight: FontWeight.w800),
            ),
            Text(
              money(report.income - report.spending - report.subscriptionTotal),
              style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
            ),
            AiMeasurePair(
              first: (l10n.statsMonthlyIncome, Text(money(report.income))),
              second: (l10n.homeExpense, Text(money(report.spending))),
            ),
            Text(
              l10n.homeSubscriptionsTitle(money(report.subscriptionTotal)),
              style: text.labelMedium?.copyWith(color: colors.textSecondary),
            ),
          ],
        ),
        AiReportCard(
          children: [
            Text(
              l10n.statsHistoryWeekly,
              style: text.titleSmall?.copyWith(fontWeight: FontWeight.w800),
            ),
            SizedBox(
              height: 123,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                spacing: 5,
                children: [
                  for (final week in weeks)
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        spacing: 4,
                        children: [
                          SizedBox(
                            height: 16,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                numbers.format(week.amount),
                                style: text.labelSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                          Container(
                            width: 24,
                            height: week.amount / max * 82,
                            decoration: BoxDecoration(
                              color: colors.safe,
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(8),
                              ),
                            ),
                          ),
                          SizedBox(
                            height: 16,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                '${week.start}–${week.end}',
                                style: text.labelSmall?.copyWith(
                                  color: colors.textSecondary,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
        AiReportCard(
          children: [
            Text(
              l10n.transactionCategoryLabel,
              style: text.titleSmall?.copyWith(fontWeight: FontWeight.w800),
            ),
            for (final entry in categories)
              Column(
                spacing: 5,
                children: [
                  Row(
                    spacing: 7,
                    children: [
                      Icon(
                        entry.key.icon,
                        size: 15,
                        color: transactionCategoryColor(context, entry.key),
                      ),
                      Expanded(
                        child: Text(transactionCategoryLabel(l10n, entry.key)),
                      ),
                      Text(
                        money(entry.value),
                        style: text.labelMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  LinearProgressIndicator(
                    value: entry.value / report.spending,
                    minHeight: 5,
                    borderRadius: FinoRadius.all(FinoRadius.pill),
                    color: transactionCategoryColor(context, entry.key),
                    backgroundColor: colors.subtleBg,
                  ),
                ],
              ),
          ],
        ),
        Text(
          l10n.statsHistorySample,
          textAlign: TextAlign.center,
          style: text.labelSmall?.copyWith(color: colors.textSecondary),
        ),
      ],
    );
  }
}

Future<bool?> showStatisticsPremiumSheet(
  BuildContext context, {
  required bool ai,
  String? monthLabel,
}) => showFinoBottomSheet<bool>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  showDragHandle: true,
  backgroundColor: context.finoColors.cardBg,
  builder: (context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.finoColors;
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: [
            AiCardHeading(
              icon: LucideIcons.lockKeyhole,
              label: l10n.statsPremiumBrand,
              title: monthLabel ?? l10n.statsAiTab,
            ),
            Text(ai ? l10n.statsPremiumAiBody : l10n.statsHistoryFreeRule),
            Text(
              l10n.statsPremiumDemo,
              style: context.finoText.bodySmall?.copyWith(
                color: colors.textSecondary,
              ),
            ),
            FilledButton.icon(
              onPressed: () => Navigator.of(context).pop(true),
              style: FilledButton.styleFrom(
                backgroundColor: colors.aiDark2,
                foregroundColor: Colors.white,
              ),
              icon: const Icon(LucideIcons.sparkles, size: 15),
              label: Text(l10n.statsPremiumTry),
            ),
          ],
        ),
      ),
    );
  },
);
