import 'package:finmanage/core/formatting/currency_formatter.dart';
import 'package:finmanage/core/theme/fino_theme.dart';
import 'package:finmanage/features/home/data/home_preview_data.dart';
import 'package:finmanage/features/home/presentation/home_preview_localizations.dart';
import 'package:finmanage/features/statistics/data/statistics_report_data.dart';
import 'package:finmanage/features/transactions/data/subscription_entry.dart';
import 'package:finmanage/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'ai_analysis_components.dart';
import 'ai_analysis_benchmark.dart';

enum _SubscriptionUsage { unknown, regular, unused }

enum _ReportQuestion { smallPurchases, recurringPurchase, priority }

class AiAnalysisReport extends StatefulWidget {
  const AiAnalysisReport({
    super.key,
    required this.report,
    required this.currencySymbol,
    required this.archived,
    required this.onExitPremium,
  });

  final StatisticsReportData report;
  final String currencySymbol;
  final bool archived;
  final VoidCallback onExitPremium;

  @override
  State<AiAnalysisReport> createState() => _AiAnalysisReportState();
}

class _AiAnalysisReportState extends State<AiAnalysisReport> {
  String? _subscriptionId;
  final _usageBySubscription = <String, _SubscriptionUsage>{};
  _ReportQuestion? _question;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.finoColors;
    final report = widget.report;
    final locale = Localizations.localeOf(context);
    final localeName = locale.toString();
    final percent = NumberFormat.decimalPercentPattern(
      locale: localeName,
      decimalDigits: 1,
    );
    final numbers = NumberFormat.decimalPattern(localeName);
    final date = DateFormat.MMMd(localeName);
    String money(num value) => CurrencyFormatter.format(
      value,
      locale: locale,
      symbol: widget.currencySymbol,
    );
    String title(TransactionPreview item) => transactionTitleLabel(
      l10n,
      item.title,
      item.category,
      item.customTitle,
    );

    final subscription =
        report.subscriptions
            .where((entry) => entry.id == _subscriptionId)
            .firstOrNull ??
        report.subscriptions.firstOrNull;
    final usage =
        _usageBySubscription[subscription?.id] ?? _SubscriptionUsage.unknown;
    final largest = report.largestPurchase;
    final diningAbove = sampleDiningBenchmark.above(report);
    final groceriesAbove = sampleGroceriesBenchmark.above(report);
    final questions = {
      _ReportQuestion.smallPurchases: l10n.statsAiQuestionSmall,
      _ReportQuestion.recurringPurchase: l10n.statsAiQuestionRoutine,
      _ReportQuestion.priority: l10n.statsAiQuestionPriority,
    };
    final answer = switch (_question) {
      _ReportQuestion.smallPurchases =>
        report.hasCoffeePattern
            ? l10n.statsAiAnswerSmall(
                money(report.coffeeTotal),
                numbers.format(report.coffeeExpenses.length),
                money(report.coffeeTotal / report.coffeeExpenses.length),
              )
            : l10n.statsAiAnswerSmallMissing,
      _ReportQuestion.recurringPurchase =>
        largest == null
            ? l10n.statsAiAnswerRoutineMissing
            : l10n.statsAiAnswerRoutine(title(largest), money(largest.amount)),
      _ReportQuestion.priority =>
        subscription != null && usage == _SubscriptionUsage.unused
            ? l10n.statsAiAnswerPriority(subscription.name)
            : diningAbove
            ? l10n.statsAiAdviceDining
            : l10n.statsAiAnswerPriorityDefault,
      null => null,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        AiReportHero(
          icon: LucideIcons.sparkles,
          label: l10n.statsAiBrand,
          badge: widget.archived ? l10n.statsHistorySample : l10n.statsAiSample,
          title: diningAbove
              ? l10n.statsAiHeroDining
              : groceriesAbove
              ? l10n.statsAiHeroMarket
              : l10n.statsAiHeroGeneric,
          body: l10n.statsAiHeroBody,
        ),
        AiAnalysisBenchmarkCard(report: report),
        _SubscriptionReviewCard(
          report: report,
          subscription: subscription,
          usage: usage,
          onSubscriptionChanged: (id) => setState(() => _subscriptionId = id),
          onUsageChanged: (value) {
            if (subscription != null) {
              setState(() => _usageBySubscription[subscription.id] = value);
            }
          },
          money: money,
          percent: percent,
        ),
        if (report.hasWeekendSignal)
          AiReportCard(
            children: [
              AiCardHeading(
                icon: LucideIcons.calendar,
                tone: AiCardTone.amber,
                label: l10n.statsAiHabitLabel,
                title: l10n.statsAiHabitTitle,
              ),
              Text(
                l10n.statsAiHabitSummary(
                  percent.format(report.weekendShare),
                  numbers.format(report.weekendDays),
                ),
                style: context.finoText.bodySmall?.copyWith(
                  color: colors.textSecondary,
                  height: 1.45,
                ),
              ),
              AiReportDetails(
                title: l10n.statsAiHabitEvidence,
                children: [
                  for (final expense in report.weekendExpenses.take(2))
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        spacing: 7,
                        children: [
                          Expanded(
                            child: Text(
                              '${date.format(expense.date)} · ${title(expense)}',
                            ),
                          ),
                          Text(
                            money(expense.amount),
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              AiAdviceBox(
                title: l10n.statsAiHabitTry,
                body: l10n.statsAiHabitAction,
              ),
            ],
          ),
        if (largest != null)
          AiReportCard(
            children: [
              AiCardHeading(
                icon: LucideIcons.layers,
                label: l10n.statsAiContext,
                title: l10n.statsAiLargeTitle,
              ),
              Text(
                l10n.statsAiLargeSummary(
                  title(largest),
                  percent.format(report.largestPurchaseShare),
                ),
                style: context.finoText.bodySmall?.copyWith(
                  color: colors.textSecondary,
                  height: 1.45,
                ),
              ),
              AiMeasurePair(
                first: (l10n.statsAiRecorded, Text(money(report.spending))),
                second: (
                  l10n.statsAiWithoutPurchase,
                  Text(money(report.spending - largest.amount)),
                ),
              ),
              AiAdviceBox(
                title: l10n.statsAiNextReport,
                body: l10n.statsAiLargeAdvice,
              ),
            ],
          ),
        AiReportCard(
          children: [
            AiCardHeading(
              icon: LucideIcons.messageCircle,
              tone: AiCardTone.mint,
              label: l10n.statsAiAsk,
              title: l10n.statsAiAskTitle,
            ),
            Text(
              l10n.statsAiAskBody,
              style: context.finoText.bodySmall?.copyWith(
                color: colors.textSecondary,
              ),
            ),
            for (final entry in questions.entries)
              Semantics(
                selected: entry.key == _question,
                child: OutlinedButton(
                  onPressed: () => setState(() => _question = entry.key),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: colors.textPrimary,
                    backgroundColor: entry.key == _question
                        ? colors.aiBg
                        : colors.cardBg,
                    side: BorderSide(
                      color: entry.key == _question
                          ? colors.ai
                          : colors.cardBorder,
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(9),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(child: Text(entry.value)),
                      Icon(
                        LucideIcons.chevronRight,
                        size: 15,
                        color: colors.ai,
                      ),
                    ],
                  ),
                ),
              ),
            if (answer != null)
              Semantics(
                liveRegion: true,
                child: AiAdviceBox(
                  title: questions[_question]!,
                  body: answer,
                  mint: true,
                ),
              ),
          ],
        ),
        Text(
          l10n.statsAiDataNote,
          textAlign: TextAlign.center,
          style: context.finoText.labelSmall?.copyWith(
            color: colors.textSecondary,
          ),
        ),
        TextButton(
          onPressed: widget.onExitPremium,
          child: Text(l10n.statsPremiumEnd),
        ),
      ],
    );
  }
}

class _SubscriptionReviewCard extends StatelessWidget {
  const _SubscriptionReviewCard({
    required this.report,
    required this.subscription,
    required this.usage,
    required this.onSubscriptionChanged,
    required this.onUsageChanged,
    required this.money,
    required this.percent,
  });

  final StatisticsReportData report;
  final SubscriptionEntry? subscription;
  final _SubscriptionUsage usage;
  final ValueChanged<String?> onSubscriptionChanged;
  final ValueChanged<_SubscriptionUsage> onUsageChanged;
  final String Function(num) money;
  final NumberFormat percent;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.finoColors;
    final item = subscription;
    final (adviceTitle, adviceBody) = switch ((item, usage)) {
      (null, _) => ('', ''),
      (final entry?, _SubscriptionUsage.unknown) => (
        l10n.statsAiSubscriptionInitial,
        l10n.statsAiSubscriptionShare(
          percent.format(entry.monthlyEquivalent / report.subscriptionTotal),
        ),
      ),
      (_, _SubscriptionUsage.regular) => (
        l10n.statsAiSubscriptionPlans,
        l10n.statsAiSubscriptionRegular,
      ),
      (final entry?, _SubscriptionUsage.unused) => (
        l10n.statsAiSubscriptionRenewal,
        l10n.statsAiSubscriptionUnused(money(entry.monthlyEquivalent * 12)),
      ),
    };
    return AiReportCard(
      children: [
        AiCardHeading(
          icon: LucideIcons.repeat,
          tone: AiCardTone.mint,
          label: l10n.statsAiSubscriptionLabel,
          title: l10n.statsAiSubscriptionTitle,
        ),
        if (item == null)
          Text(
            l10n.statsAiSubscriptionNone,
            style: context.finoText.bodySmall?.copyWith(
              color: colors.textSecondary,
            ),
          )
        else ...[
          Text(
            l10n.statsAiSubscriptionPick,
            style: context.finoText.labelMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          InputDecorator(
            decoration: InputDecoration(
              filled: true,
              fillColor: colors.subtleBg,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 4,
              ),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: item.id,
                isExpanded: true,
                items: [
                  for (final entry in report.subscriptions)
                    DropdownMenuItem(
                      value: entry.id,
                      child: Text(entry.name, overflow: TextOverflow.ellipsis),
                    ),
                ],
                onChanged: onSubscriptionChanged,
              ),
            ),
          ),
          Text(
            l10n.statsAiSubscriptionUsage(item.name),
            style: context.finoText.bodySmall?.copyWith(
              color: colors.textSecondary,
            ),
          ),
          AiOptionRow(
            value: usage,
            options: {
              _SubscriptionUsage.unknown: l10n.statsAiUsageUnknown,
              _SubscriptionUsage.regular: l10n.statsAiUsageOften,
              _SubscriptionUsage.unused: l10n.statsAiUsageNever,
            },
            onChanged: onUsageChanged,
          ),
          Semantics(
            liveRegion: true,
            child: AiAdviceBox(
              title: adviceTitle,
              body: adviceBody,
              mint: true,
            ),
          ),
        ],
      ],
    );
  }
}
