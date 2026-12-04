import 'package:finmanage/core/formatting/currency_formatter.dart';
import 'package:finmanage/core/currency/currency_symbol_scope.dart';
import 'package:finmanage/core/theme/fino_colors.dart';
import 'package:finmanage/core/theme/fino_design_tokens.dart';
import 'package:finmanage/core/theme/fino_theme.dart';
import 'package:finmanage/features/home/data/home_preview_data.dart';
import 'package:finmanage/features/home/presentation/widgets/home_card.dart';
import 'package:finmanage/features/home/presentation/widgets/daily_streak_strip.dart';
import 'package:finmanage/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class DailyLimitCard extends StatelessWidget {
  const DailyLimitCard({
    super.key,
    required this.data,
    required this.onAdjustTap,
    required this.onStatisticsTap,
  });

  final HomePreviewData data;
  final VoidCallback onAdjustTap;
  final VoidCallback onStatisticsTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.finoColors;
    final locale = Localizations.localeOf(context);
    final currencySymbol = CurrencySymbolScope.of(context);
    final hasLimit = data.dailyLimit > 0;
    final ratio = hasLimit ? data.dailyLimitRatio : 0.0;
    final isOverLimit = hasLimit && ratio >= 1;
    final statusColor = hasLimit
        ? colors.limitStatusColor(ratio)
        : colors.textSecondary;
    final statusBackground = hasLimit
        ? colors.limitStatusBg(ratio)
        : colors.subtleBg;
    final remaining = data.remainingDailyAmount;
    final statusLabel = !hasLimit
        ? l10n.homeLimitNotSet
        : isOverLimit
        ? l10n.homeOverLimit
        : ratio >= 0.75
        ? l10n.homeNearLimit
        : l10n.homeSafeZone;
    final amountLabel = hasLimit
        ? CurrencyFormatter.format(
            remaining.abs(),
            locale: locale,
            symbol: currencySymbol,
          )
        : '—';
    final spentAndLimitLabel = hasLimit
        ? l10n.homeDailyLimitSummary(
            CurrencyFormatter.format(
              data.todaySpent,
              locale: locale,
              symbol: currencySymbol,
            ),
            CurrencyFormatter.format(
              data.dailyLimit,
              locale: locale,
              symbol: currencySymbol,
            ),
          )
        : l10n.homeSpentWithoutLimit(
            CurrencyFormatter.format(
              data.todaySpent,
              locale: locale,
              symbol: currencySymbol,
            ),
          );

    return HomeCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: Text(
                              l10n.homeDailyLimitTitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.finoText.labelLarge?.copyWith(
                                fontSize: 12,
                                color: colors.textSecondary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: statusBackground,
                                borderRadius: FinoRadius.all(FinoRadius.pill),
                              ),
                              child: Text(
                                statusLabel,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: context.finoText.labelSmall?.copyWith(
                                  fontSize: 11,
                                  color: statusColor,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                          // const SizedBox(width: 6),
                        ],
                      ),
                    ),

                    _AdjustLimitButton(
                      colors: colors,
                      label: l10n.homeAdjust,
                      onTap: onAdjustTap,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            !hasLimit
                                ? l10n.homeLimitNotSet
                                : isOverLimit
                                ? l10n.homeDailyLimitExceeded
                                : l10n.homeRemainingSafeAmount,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.finoText.labelSmall?.copyWith(
                              fontSize: 12,
                              color: colors.textSecondary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 1),
                          Text(
                            amountLabel,
                            maxLines: 1,
                            style: context.finoText.headlineMedium?.copyWith(
                              fontSize: 28,
                              height: 1.15,
                              letterSpacing: -0.6,
                              color: isOverLimit ? statusColor : null,
                              fontWeight: FontWeight.w800,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          hasLimit
                              ? CurrencyFormatter.formatPercent(
                                  ratio * 100,
                                  locale: locale,
                                )
                              : '—',
                          style: context.finoText.titleSmall?.copyWith(
                            color: statusColor,
                            fontWeight: FontWeight.w800,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          spentAndLimitLabel,
                          style: context.finoText.labelSmall?.copyWith(
                            fontSize: 12,
                            color: colors.textSecondary,
                            fontWeight: FontWeight.w600,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: FinoRadius.all(FinoRadius.pill),
                  child: LinearProgressIndicator(
                    borderRadius: FinoRadius.all(FinoRadius.pill),

                    value: hasLimit ? ratio.clamp(0, 1).toDouble() : 0,
                    minHeight: 10,
                    backgroundColor: colors.subtleBg,
                    valueColor: AlwaysStoppedAnimation(statusColor),
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, thickness: 1, color: colors.cardBorder),
          DailyStreakStrip(data: data, onTap: onStatisticsTap),
        ],
      ),
    );
  }
}

class _AdjustLimitButton extends StatelessWidget {
  const _AdjustLimitButton({
    required this.colors,
    required this.label,
    required this.onTap,
  });

  final FinoColors colors;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: colors.subtleBg,
      borderRadius: FinoRadius.all(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: FinoRadius.all(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                LucideIcons.slidersHorizontal,
                size: 12,
                color: colors.textPrimary,
              ),
              const SizedBox(width: 4),
              Text(
                label,
                style: context.finoText.labelMedium?.copyWith(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
