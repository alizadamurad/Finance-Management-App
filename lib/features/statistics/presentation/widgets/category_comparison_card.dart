part of 'statistics_overview_widgets.dart';

enum StatisticsCategoryFilter {
  all,
  increasing,
  decreasing;

  bool matches(MonthlyCategoryPreview item) => switch (this) {
    all => true,
    increasing => item.change > 0,
    decreasing => item.change < 0,
  };
}

class CategoryComparisonCard extends StatelessWidget {
  const CategoryComparisonCard({
    super.key,
    required this.preview,
    required this.currencySymbol,
    required this.currentMonth,
    required this.previousMonth,
    required this.filter,
    required this.onFilterChanged,
  });

  final StatisticsPreviewData preview;
  final String currencySymbol;
  final String currentMonth;
  final String previousMonth;
  final StatisticsCategoryFilter filter;
  final ValueChanged<StatisticsCategoryFilter> onFilterChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.finoColors;
    final categories = preview.categories.where(filter.matches).toList();
    final compact = MediaQuery.sizeOf(context).width <= 360;
    final hint = context.finoText.labelSmall?.copyWith(
      fontSize: 11,
      height: 1.5,
      color: colors.textSecondary,
      fontWeight: FontWeight.w600,
    );
    return _StatisticsCard(
      padding: EdgeInsets.all(compact ? 11 : 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          Text(
            l10n.statsCategoryChanges,
            style: context.finoText.titleSmall?.copyWith(
              fontSize: compact ? 12 : 13.5,
              fontWeight: FontWeight.w800,
              height: 1.4,
              letterSpacing: -.4,
            ),
          ),
          Text(
            l10n.statsCompareMonths(currentMonth, previousMonth),
            style: hint,
          ),
          Row(
            spacing: compact ? 6 : 8,
            children: [
              for (final (option, label) in [
                (StatisticsCategoryFilter.all, l10n.statsFilterAll),
                (
                  StatisticsCategoryFilter.increasing,
                  l10n.statsFilterIncreasing,
                ),
                (
                  StatisticsCategoryFilter.decreasing,
                  l10n.statsFilterDecreasing,
                ),
              ])
                Expanded(
                  child: _FilterButton(
                    label: label,
                    selected: filter == option,
                    compact: compact,
                    onTap: () => onFilterChanged(option),
                  ),
                ),
            ],
          ),
          if (categories.isEmpty)
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: colors.subtleBg,
                borderRadius: FinoRadius.all(12),
              ),
              child: Text(l10n.statsCategoryEmpty, style: hint),
            ),
          for (final item in categories)
            _CategoryComparisonRow(
              key: ValueKey((filter, item.category)),
              item: item,
              currentMonth: currentMonth,
              previousMonth: previousMonth,
              currencySymbol: currencySymbol,
            ),
        ],
      ),
    );
  }
}

class _FilterButton extends StatelessWidget {
  const _FilterButton({
    required this.label,
    required this.selected,
    required this.compact,
    required this.onTap,
  });
  final String label;
  final bool selected, compact;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final colors = context.finoColors;
    final foreground = selected ? Colors.white : colors.textPrimary;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? colors.safe : colors.subtleBg,
        borderRadius: FinoRadius.all(12),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 36),
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 9),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 5,
                children: [
                  if (selected)
                    const Icon(
                      LucideIcons.check,
                      size: 13,
                      color: Colors.white,
                    ),
                  Text(
                    label,
                    style: context.finoText.labelMedium?.copyWith(
                      fontSize: compact ? 10 : 11.5,
                      height: 1.3,
                      color: foreground,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoryComparisonRow extends StatefulWidget {
  const _CategoryComparisonRow({
    super.key,
    required this.item,
    required this.currentMonth,
    required this.previousMonth,
    required this.currencySymbol,
  });
  final MonthlyCategoryPreview item;
  final String currentMonth, previousMonth, currencySymbol;

  @override
  State<_CategoryComparisonRow> createState() => _CategoryComparisonRowState();
}

class _CategoryComparisonRowState extends State<_CategoryComparisonRow> {
  bool _expanded = false;
  static const _duration = Duration(milliseconds: 220);

  void _revealDetails() {
    if (!_expanded || !mounted) return;
    Scrollable.ensureVisible(
      context,
      alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
      duration: _duration,
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.finoColors;
    final item = widget.item;
    final locale = Localizations.localeOf(context);
    String money(double amount) => CurrencyFormatter.format(
      amount,
      locale: locale,
      symbol: widget.currencySymbol,
    );
    final before = money(item.previousAmount);
    final now = money(item.currentAmount);
    final changeColor = item.change > 0 ? colors.danger : colors.safe;
    final sign = item.change > 0
        ? '+'
        : item.change < 0
        ? '-'
        : '';
    final change = item.previousAmount == 0
        ? l10n.statsCategoryNew
        : '$sign${CurrencyFormatter.formatPercent(item.changePercent.abs(), locale: locale)}';
    final (icon, accent) = switch (item.category) {
      TransactionCategory.market => (
        item.category.icon,
        FinoCategoryColors.market,
      ),
      TransactionCategory.dining => (
        item.category.icon,
        FinoCategoryColors.yemeIcme,
      ),
      TransactionCategory.shopping => (
        item.category.icon,
        FinoCategoryColors.alisveris,
      ),
      TransactionCategory.bills => (LucideIcons.zap, FinoCategoryColors.fatura),
      TransactionCategory.coffee => (
        item.category.icon,
        FinoCategoryColors.kahve,
      ),
      TransactionCategory.transport => (
        item.category.icon,
        FinoCategoryColors.ulasim,
      ),
      _ => (LucideIcons.layers, FinoCategoryColors.diger),
    };
    final title = context.finoText.labelMedium?.copyWith(
      fontSize: 11.5,
      fontWeight: FontWeight.w800,
      height: 1.48,
    );
    final maxAmount = item.previousAmount > item.currentAmount
        ? item.previousAmount
        : item.currentAmount;
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : _duration;
    return Semantics(
      button: true,
      expanded: _expanded,
      child: Material(
        color: colors.subtleBg,
        borderRadius: FinoRadius.all(13),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => setState(() => _expanded = !_expanded),
          child: Padding(
            padding: const EdgeInsets.all(11),
            child: AnimatedSize(
              duration: duration,
              alignment: Alignment.topCenter,
              curve: Curves.easeOutCubic,
              onEnd: _revealDetails,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    spacing: 7,
                    children: [
                      Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: accent.withValues(alpha: .12),
                          borderRadius: FinoRadius.all(12),
                        ),
                        child: Icon(icon, size: 16, color: accent),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              transactionCategoryLabel(l10n, item.category),
                              style: title,
                            ),
                            if (!_expanded)
                              Text(
                                '${widget.previousMonth} $before → ${widget.currentMonth} $now',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: context.finoText.labelSmall?.copyWith(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  height: 1.5,
                                  color: colors.textSecondary,
                                ),
                              ),
                          ],
                        ),
                      ),
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: MediaQuery.sizeOf(context).width * .24,
                        ),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            change,
                            style: title?.copyWith(color: changeColor),
                          ),
                        ),
                      ),
                      AnimatedRotation(
                        turns: _expanded ? 0.25 : 0,
                        duration: duration,
                        child: Icon(
                          LucideIcons.chevronRight,
                          size: 14,
                          color: colors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  if (_expanded)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: 1),
                        duration: duration,
                        curve: Curves.easeOut,
                        builder: (_, value, child) => Opacity(
                          opacity: .45 + .55 * value,
                          child: Transform.translate(
                            offset: Offset(0, 3 * (1 - value)),
                            child: child,
                          ),
                        ),
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: colors.cardBg,
                            borderRadius: FinoRadius.all(10),
                          ),
                          child: Column(
                            spacing: 7,
                            children: [
                              _DetailLine(
                                label: widget.previousMonth,
                                amount: before,
                              ),
                              _ComparisonBar(
                                value: item.previousAmount / maxAmount,
                                color: colors.textSecondary,
                              ),
                              _DetailLine(
                                label: widget.currentMonth,
                                amount: now,
                              ),
                              _ComparisonBar(
                                value: item.currentAmount / maxAmount,
                                color: changeColor,
                              ),
                              _DetailLine(
                                label: item.limit == null
                                    ? ''
                                    : l10n.statsCapLabel(money(item.limit!)),
                                amount: '$sign${money(item.change.abs())}',
                                color: changeColor,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DetailLine extends StatelessWidget {
  const _DetailLine({required this.label, required this.amount, this.color});
  final String label, amount;
  final Color? color;
  @override
  Widget build(BuildContext context) {
    final style = context.finoText.labelSmall?.copyWith(
      fontSize: 11,
      height: 1.48,
      fontWeight: FontWeight.w600,
    );
    return Row(
      spacing: 8,
      children: [
        Expanded(child: Text(label, style: style)),
        Flexible(
          child: Align(
            alignment: Alignment.centerRight,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                amount,
                style: style?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ComparisonBar extends StatelessWidget {
  const _ComparisonBar({required this.value, required this.color});
  final double value;
  final Color color;
  @override
  Widget build(BuildContext context) => LinearProgressIndicator(
    value: value,
    minHeight: 5,
    borderRadius: FinoRadius.all(20),
    color: color,
    backgroundColor: context.finoColors.subtleBg,
    stopIndicatorRadius: 0,
    trackGap: 0,
  );
}
