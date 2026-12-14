import 'widgets/finance_statistics.dart';

import 'package:finmanage/core/currency/currency_symbol_scope.dart';
import 'package:finmanage/core/theme/fino_design_tokens.dart';
import 'package:finmanage/core/theme/fino_theme.dart';
import 'package:finmanage/features/home/providers/home_preview_provider.dart';
import 'package:finmanage/features/statistics/data/statistics_preview_data.dart';
import 'package:finmanage/features/statistics/data/statistics_report_data.dart';
import 'package:finmanage/features/statistics/presentation/widgets/ai_analysis_preview.dart';
import 'package:finmanage/features/statistics/presentation/widgets/ai_analysis_report.dart';
import 'package:finmanage/features/statistics/presentation/widgets/statistics_history.dart';
import 'package:finmanage/features/statistics/presentation/widgets/statistics_overview_widgets.dart';
import 'package:finmanage/features/statistics/providers/statistics_access_provider.dart';
import 'package:finmanage/features/transactions/providers/subscription_provider.dart';
import 'package:finmanage/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

enum _StatisticsTab { overview, ai }

class StatisticsScreen extends ConsumerStatefulWidget {
  const StatisticsScreen({super.key});

  @override
  ConsumerState<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends ConsumerState<StatisticsScreen> {
  _StatisticsTab _tab = _StatisticsTab.overview;
  StatisticsCategoryFilter _categoryFilter = StatisticsCategoryFilter.all;
  bool _calculationExpanded = false;
  int? _selectedDay;
  bool _history = false;
  DateTime? _archiveMonth;
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToTop() {
    if (_scrollController.hasClients) _scrollController.jumpTo(0);
  }

  void _selectPeriod(bool history) {
    if (_history == history && _archiveMonth == null) return;
    setState(() {
      _history = history;
      _archiveMonth = null;
    });
    _scrollToTop();
  }

  bool _canOpenArchive(bool premium, int index) =>
      premium || (_tab == _StatisticsTab.overview && index == 0);

  Future<void> _openPremium({DateTime? month}) async {
    final locale = Localizations.localeOf(context).toString();
    final confirmed = await showStatisticsPremiumSheet(
      context,
      ai: _tab == _StatisticsTab.ai,
      monthLabel: month == null ? null : DateFormat.yMMMM(locale).format(month),
    );
    if (!mounted || confirmed != true) return;
    ref.read(statisticsPremiumDemoProvider.notifier).setEnabled(true);
    if (month != null) setState(() => _archiveMonth = month);
    _scrollToTop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.finoColors;
    final home = ref.watch(homePreviewProvider);
    final preview = StatisticsPreviewData(home);
    final currencySymbol = CurrencySymbolScope.of(context);
    final locale = Localizations.localeOf(context);
    final premium = ref.watch(statisticsPremiumDemoProvider);
    final isAi = _tab == _StatisticsTab.ai;
    final history = _history
        ? StatisticsReportData.history(home.referenceDate)
        : const <StatisticsReportData>[];
    final archive = history.indexed
        .where(
          (item) =>
              item.$2.month == _archiveMonth &&
              _canOpenArchive(premium, item.$1),
        )
        .map((item) => item.$2)
        .firstOrNull;
    final monthLabel = DateFormat.yMMMM(locale.toString())
        .format(home.referenceDate);
    final archiveMonthLabel = archive == null
        ? null
        : DateFormat.yMMMM(locale.toString()).format(archive.month);
    final previousMonth = DateFormat.yMMMM(
      locale.toString(),
    ).format(DateTime(home.referenceDate.year, home.referenceDate.month - 1));

    return Scaffold(
      backgroundColor: colors.bg,
      body: SafeArea(
        bottom: false,
        child: ListView(
          controller: _scrollController,
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 7, 16, 10),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.statsTitle,
                          style: context.finoText.titleLarge?.copyWith(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.4,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          l10n.statsSubtitle(archiveMonthLabel ?? monthLabel),
                          style: context.finoText.labelSmall?.copyWith(
                            color: colors.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: colors.aiBg,
                      borderRadius: FinoRadius.all(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(LucideIcons.sparkles, size: 12, color: colors.ai),
                        const SizedBox(width: 4),
                        Text(
                          l10n.homePro,
                          style: context.finoText.labelSmall?.copyWith(
                            color: colors.ai,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _StatisticsTabs(
                selected: _tab,
                isPremium: premium,
                onChanged: (tab) {
                  if (_tab == tab) return;
                  setState(() => _tab = tab);
                  _scrollToTop();
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: StatisticsPeriodTabs(
                history: _history,
                ai: isAi,
                onChanged: _selectPeriod,
              ),
            ),
            const SizedBox(height: 11),
            if (_history && archive == null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: StatisticsHistory(
                  reports: history,
                  ai: isAi,
                  isPremium: premium,
                  onSelected: (report) {
                    if (!_canOpenArchive(premium, history.indexOf(report))) {
                      _openPremium(month: report.month);
                      return;
                    }
                    setState(() => _archiveMonth = report.month);
                    _scrollToTop();
                  },
                ),
              )
            else if (!isAi && archive == null) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    StatisticsWrappedBanner(sample: !home.isDemo),
                    const SizedBox(height: 12),
                    SafeToSpendCard(
                      home: home,
                      preview: preview,
                      currencySymbol: currencySymbol,
                      expanded: _calculationExpanded,
                      onToggle: () => setState(
                        () => _calculationExpanded = !_calculationExpanded,
                      ),
                    ),
                    const SizedBox(height: 12),
                    StreakOverviewCard(home: home),
                    const SizedBox(height: 12),
                    SavingsRateCard(
                      home: home,
                      preview: preview,
                      currencySymbol: currencySymbol,
                    ),
                    const SizedBox(height: 12),
                    WeeklyPeakCard(
                      home: home,
                      currencySymbol: currencySymbol,
                      selectedDay:
                          _selectedDay ??
                          _highestSpendingDay(home.weeklySpending),
                      onSelectDay: (index) =>
                          setState(() => _selectedDay = index),
                    ),
                    const SizedBox(height: 12),
                    FinanceStatistics(home: home, symbol: currencySymbol),
                    const SizedBox(height: 12),
                    CategoryComparisonCard(
                      preview: preview,
                      currencySymbol: currencySymbol,
                      currentMonth: monthLabel,
                      previousMonth: previousMonth,
                      filter: _categoryFilter,
                      onFilterChanged: (filter) {
                        setState(() => _categoryFilter = filter);
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          if (!mounted || !_scrollController.hasClients) return;
                          _scrollController.animateTo(
                            _scrollController.position.maxScrollExtent,
                            duration: const Duration(milliseconds: 260),
                            curve: Curves.easeOutCubic,
                          );
                        });
                      },
                    ),
                  ],
                ),
              ),
            ] else ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 11,
                  children: [
                    if (archiveMonthLabel != null)
                      StatisticsArchiveBanner(
                        monthLabel: archiveMonthLabel,
                        onChangeMonth: () => _selectPeriod(true),
                      ),
                    if (!isAi && archive != null)
                      ArchivedStatisticsOverview(
                        report: archive,
                        currencySymbol: currencySymbol,
                      )
                    else if (!premium)
                      AiAnalysisPreview(onExplore: () => _openPremium())
                    else
                      AiAnalysisReport(
                        key: ValueKey(archive?.month),
                        report:
                            archive ??
                            StatisticsReportData.current(
                              home,
                              ref.watch(subscriptionProvider),
                            ),
                        archived: archive != null,
                        currencySymbol: currencySymbol,
                        onExitPremium: () {
                          ref
                              .read(statisticsPremiumDemoProvider.notifier)
                              .setEnabled(false);
                          _scrollToTop();
                        },
                      ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

int _highestSpendingDay(List<double?> spending) {
  var peakIndex = 0;
  var peakAmount = 0.0;
  for (var index = 0; index < spending.length; index++) {
    final amount = spending[index] ?? 0;
    if (amount > peakAmount) {
      peakAmount = amount;
      peakIndex = index;
    }
  }
  return peakIndex;
}

class _StatisticsTabs extends StatelessWidget {
  const _StatisticsTabs({
    required this.selected,
    required this.isPremium,
    required this.onChanged,
  });

  final _StatisticsTab selected;
  final bool isPremium;
  final ValueChanged<_StatisticsTab> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.finoColors;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: colors.subtleBg,
        borderRadius: FinoRadius.all(16),
        border: Border.all(color: colors.cardBorder),
      ),
      child: Row(
        children: [
          Expanded(
            child: _TabButton(
              title: l10n.statsOverviewTab,
              selected: selected == _StatisticsTab.overview,
              onTap: () => onChanged(_StatisticsTab.overview),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: _TabButton(
              title: l10n.statsAiTab,
              selected: selected == _StatisticsTab.ai,
              ai: true,
              locked: !isPremium,
              onTap: () => onChanged(_StatisticsTab.ai),
            ),
          ),
        ],
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.title,
    required this.selected,
    required this.onTap,
    this.ai = false,
    this.locked = false,
  });

  final String title;
  final bool selected;
  final bool ai;
  final bool locked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.finoColors;
    final activeGradient = ai ? colors.aiButtonGradient : null;
    return Material(
      color: selected && !ai ? colors.cardBg : Colors.transparent,
      borderRadius: FinoRadius.all(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: FinoRadius.all(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            gradient: selected ? activeGradient : null,
            borderRadius: FinoRadius.all(12),
            boxShadow: selected && !ai
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (ai) ...[
                Icon(
                  LucideIcons.sparkles,
                  size: 13,
                  color: selected ? Colors.white : colors.ai,
                ),
                const SizedBox(width: 4),
              ],
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    title,
                    style: context.finoText.labelMedium?.copyWith(
                      color: selected && ai
                          ? Colors.white
                          : selected
                          ? colors.textPrimary
                          : colors.textSecondary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              if (locked) ...[
                const SizedBox(width: 4),
                Icon(
                  LucideIcons.lockKeyhole,
                  size: 11,
                  color: selected ? Colors.white : colors.textSecondary,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
