import 'package:finmanage/core/currency/currency_symbol_scope.dart';
import 'package:finmanage/core/theme/fino_design_tokens.dart';
import 'package:finmanage/core/theme/fino_theme.dart';
import 'package:finmanage/features/home/providers/home_preview_provider.dart';
import 'package:finmanage/features/statistics/data/statistics_preview_data.dart';
import 'package:finmanage/features/statistics/presentation/widgets/statistics_overview_widgets.dart';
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
  int _selectedDay = 5;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.finoColors;
    final home = ref.watch(homePreviewProvider);
    final preview = StatisticsPreviewData.prototype;
    final currencySymbol = CurrencySymbolScope.of(context);
    final locale = Localizations.localeOf(context);
    final monthLabel = DateFormat.yMMMM(locale.toString())
        .format(home.referenceDate);
    final previousMonth = DateFormat.yMMMM(
      locale.toString(),
    ).format(DateTime(home.referenceDate.year, home.referenceDate.month - 1));

    return Scaffold(
      backgroundColor: colors.bg,
      body: SafeArea(
        bottom: false,
        child: Column(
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
                          l10n.statsSubtitle(monthLabel),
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
                onChanged: (tab) => setState(() => _tab = tab),
              ),
            ),
            const SizedBox(height: 11),
            Expanded(
              child: _tab == _StatisticsTab.ai
                  ? const SizedBox.expand()
                  : ListView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                      children: [
                        const StatisticsWrappedBanner(),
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
                          selectedDay: _selectedDay,
                          onSelectDay: (index) =>
                              setState(() => _selectedDay = index),
                        ),
                        const SizedBox(height: 12),
                        CategoryComparisonCard(
                          preview: preview,
                          currencySymbol: currencySymbol,
                          currentMonth: monthLabel,
                          previousMonth: previousMonth,
                          filter: _categoryFilter,
                          onFilterChanged: (filter) =>
                              setState(() => _categoryFilter = filter),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatisticsTabs extends StatelessWidget {
  const _StatisticsTabs({required this.selected, required this.onChanged});

  final _StatisticsTab selected;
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
  });

  final String title;
  final bool selected;
  final bool ai;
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
              Text(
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
              if (ai) ...[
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
