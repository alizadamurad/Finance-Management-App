import 'dart:math' as math;

import 'package:finmanage/core/theme/fino_design_tokens.dart';
import 'package:finmanage/core/theme/fino_theme.dart';
import 'package:finmanage/features/home/data/home_preview_data.dart';
import 'package:finmanage/features/statistics/data/statistics_report_data.dart';
import 'package:finmanage/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'ai_analysis_components.dart';

// Synthetic income share bands for the feature preview.
const sampleGroceriesBenchmark = SampleBenchmark(
  TransactionCategory.market,
  0.05,
  0.065,
  0.08,
);
const sampleDiningBenchmark = SampleBenchmark(
  TransactionCategory.dining,
  0.02,
  0.028,
  0.035,
);

class SampleBenchmark {
  const SampleBenchmark(this.category, this.low, this.average, this.high);

  final TransactionCategory category;
  final double low;
  final double average;
  final double high;

  bool above(StatisticsReportData report) =>
      (report.incomeShare(category) ?? 0) > high;
}

class AiAnalysisBenchmarkCard extends StatefulWidget {
  const AiAnalysisBenchmarkCard({super.key, required this.report});

  final StatisticsReportData report;

  @override
  State<AiAnalysisBenchmarkCard> createState() =>
      _AiAnalysisBenchmarkCardState();
}

class _AiAnalysisBenchmarkCardState extends State<AiAnalysisBenchmarkCard> {
  SampleBenchmark _selected = sampleDiningBenchmark;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.finoColors;
    final locale = Localizations.localeOf(context).toString();
    final percent = NumberFormat.decimalPercentPattern(
      locale: locale,
      decimalDigits: 1,
    );
    final decimal = NumberFormat.decimalPatternDigits(
      locale: locale,
      decimalDigits: 1,
    );
    final share = widget.report.incomeShare(_selected.category);
    final difference = share == null ? 0.0 : share - _selected.average;
    final delta = decimal.format(difference.abs() * 100);
    final summary = switch (share) {
      null => l10n.statsAiNoIncome,
      _ when difference.abs() < 0.0005 => l10n.statsAiBenchmarkEqual,
      _ when difference > 0 => l10n.statsAiBenchmarkHigher(delta),
      _ => l10n.statsAiBenchmarkLower(delta),
    };
    final advice = switch (share) {
      null => l10n.statsAiAdviceNoIncome,
      _ when share > _selected.high =>
        _selected == sampleGroceriesBenchmark
            ? l10n.statsAiAdviceMarket
            : l10n.statsAiAdviceDining,
      _ when share < _selected.low => l10n.statsAiAdviceBelow,
      _ => l10n.statsAiAdviceInBand,
    };

    return AiReportCard(
      children: [
        AiCardHeading(
          icon: LucideIcons.globe,
          label: l10n.statsAiCrossMarket,
          title: l10n.statsAiCompareTitle,
        ),
        AiOptionRow(
          value: _selected,
          options: {
            sampleGroceriesBenchmark: l10n.homeCategoryMarket,
            sampleDiningBenchmark: l10n.statsAiDining,
          },
          onChanged: (value) => setState(() => _selected = value),
        ),
        AiMeasurePair(
          first: (
            l10n.statsAiIncomeShare,
            Text(share == null ? '—' : percent.format(share)),
          ),
          second: (
            l10n.statsAiDemoAverage,
            Text(percent.format(_selected.average)),
          ),
        ),
        if (share != null) ...[
          _BenchmarkRange(band: _selected, share: share),
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.statsAiYourShare,
                  style: context.finoText.labelSmall?.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  l10n.statsAiBand(
                    percent.format(_selected.low),
                    percent.format(_selected.high),
                  ),
                  textAlign: TextAlign.end,
                  style: context.finoText.labelSmall?.copyWith(
                    color: colors.ai,
                  ),
                ),
              ),
            ],
          ),
        ],
        Text(
          summary,
          style: context.finoText.bodySmall?.copyWith(
            color: colors.textSecondary,
          ),
        ),
        Semantics(
          liveRegion: true,
          child: AiAdviceBox(title: l10n.statsAiAdviceTitle, body: advice),
        ),
        AiReportDetails(
          title: l10n.statsAiBenchmarkDetails,
          children: [
            Text(
              l10n.statsAiBenchmarkMethod(
                DateFormat.yMMMd(locale).format(widget.report.asOf),
              ),
              style: context.finoText.bodySmall?.copyWith(
                color: colors.textSecondary,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _BenchmarkRange extends StatelessWidget {
  const _BenchmarkRange({required this.band, required this.share});

  final SampleBenchmark band;
  final double share;

  @override
  Widget build(BuildContext context) {
    final colors = context.finoColors;
    return ExcludeSemantics(
      child: SizedBox(
        height: 17,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final scale = math.max(band.high, share) * 1.12;
            double x(double fraction) =>
                fraction / scale * constraints.maxWidth;
            return Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  top: 4,
                  bottom: 4,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors.cardBorder,
                      borderRadius: FinoRadius.all(6),
                    ),
                  ),
                ),
                Positioned(
                  left: x(band.low),
                  width: x(band.high - band.low),
                  top: 4,
                  bottom: 4,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors.ai.withValues(alpha: 0.60),
                      borderRadius: FinoRadius.all(5),
                    ),
                  ),
                ),
                Positioned(
                  left: math.max(0, x(share) - 3),
                  width: 6,
                  top: 1,
                  bottom: 1,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors.textPrimary,
                      borderRadius: FinoRadius.all(4),
                      border: Border.all(color: colors.cardBg),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
