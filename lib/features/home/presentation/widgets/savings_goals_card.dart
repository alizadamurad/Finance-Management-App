import 'package:finmanage/core/formatting/currency_formatter.dart';
import 'package:finmanage/core/currency/currency_symbol_scope.dart';
import 'package:finmanage/core/theme/fino_design_tokens.dart';
import 'package:finmanage/core/theme/fino_theme.dart';
import 'package:finmanage/features/home/data/home_preview_data.dart';
import 'package:finmanage/features/home/presentation/home_preview_localizations.dart';
import 'package:finmanage/features/home/presentation/widgets/home_card.dart';
import 'package:finmanage/features/home/presentation/widgets/home_text_action.dart';
import 'package:finmanage/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class SavingsGoalsCard extends StatelessWidget {
  const SavingsGoalsCard({
    super.key,
    required this.data,
    required this.onCreateTap,
    required this.onSeeAllTap,
    required this.onGoalTap,
  });

  final HomePreviewData data;
  final VoidCallback onCreateTap;
  final VoidCallback onSeeAllTap;
  final ValueChanged<SavingsGoalPreview> onGoalTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.finoColors;
    final locale = Localizations.localeOf(context);
    final currencySymbol = CurrencySymbolScope.of(context);
    final goals = data.savingsGoals.take(2).toList(growable: false);

    return HomeCard(
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.homeSavingsGoals,
                      style: context.finoText.titleSmall?.copyWith(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.homeGoalsTotal(
                        CurrencyFormatter.format(
                          data.totalSavings,
                          locale: locale,
                          symbol: currencySymbol,
                        ),
                        data.savingsGoals.length,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.finoText.labelSmall?.copyWith(
                        fontSize: 11,
                        color: colors.textSecondary,
                        fontWeight: FontWeight.w600,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              HomeTextAction(
                label: l10n.homeNew,
                color: colors.safe,
                backgroundColor: colors.safeBg,
                onTap: onCreateTap,
              ),
              const SizedBox(width: 6),
              HomeTextAction(
                label: l10n.homeSeeAll,
                color: colors.textSecondary,
                icon: LucideIcons.chevronRight,
                onTap: onSeeAllTap,
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (var index = 0; index < goals.length; index++) ...[
            _SavingsGoalTile(
              goal: goals[index],
              onTap: () => onGoalTap(goals[index]),
            ),
            if (index < goals.length - 1) const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}

class _SavingsGoalTile extends StatelessWidget {
  const _SavingsGoalTile({required this.goal, required this.onTap});

  final SavingsGoalPreview goal;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.finoColors;
    final locale = Localizations.localeOf(context);
    final currencySymbol = CurrencySymbolScope.of(context);
    final radius = FinoRadius.all(16);

    return Material(
      color: colors.subtleBg,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: goal.color.withValues(alpha: 0.12),
                      borderRadius: FinoRadius.all(11),
                    ),
                    child: Icon(goal.icon, size: 14, color: goal.color),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      savingsGoalLabel(l10n, goal.kind),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.finoText.labelLarge?.copyWith(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    CurrencyFormatter.formatPercent(
                      goal.progressPercent,
                      locale: locale,
                    ),
                    style: context.finoText.labelMedium?.copyWith(
                      fontSize: 11.5,
                      color: colors.safe,
                      fontWeight: FontWeight.w800,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: FinoRadius.all(FinoRadius.pill),
                child: LinearProgressIndicator(
                  borderRadius: FinoRadius.all(FinoRadius.pill),
                  value: goal.progress,
                  minHeight: 6,
                  backgroundColor: colors.cardBorder,
                  valueColor: AlwaysStoppedAnimation(goal.color),
                ),
              ),
              const SizedBox(height: 5),
              Row(
                children: [
                  Text(
                    CurrencyFormatter.format(
                      goal.saved,
                      locale: locale,
                      symbol: currencySymbol,
                    ),
                    style: context.finoText.labelSmall?.copyWith(
                      fontSize: 10.5,
                      color: colors.textSecondary,
                      fontWeight: FontWeight.w600,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  const Spacer(),
                  Text(
                    l10n.homeTargetAmount(
                      CurrencyFormatter.format(
                        goal.target,
                        locale: locale,
                        symbol: currencySymbol,
                      ),
                    ),
                    style: context.finoText.labelSmall?.copyWith(
                      fontSize: 10.5,
                      color: colors.textSecondary,
                      fontWeight: FontWeight.w600,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
