import 'package:finmanage/core/formatting/currency_formatter.dart';
import 'package:finmanage/core/currency/currency_symbol_scope.dart';
import 'package:finmanage/core/theme/fino_design_tokens.dart';
import 'package:finmanage/core/theme/fino_theme.dart';
import 'package:finmanage/features/home/data/home_preview_data.dart';
import 'package:finmanage/features/home/presentation/widgets/home_card.dart';
import 'package:finmanage/features/home/presentation/widgets/home_text_action.dart';
import 'package:finmanage/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class SubscriptionsCard extends StatelessWidget {
  const SubscriptionsCard({
    super.key,
    required this.data,
    required this.onManageTap,
  });

  final HomePreviewData data;
  final VoidCallback onManageTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.finoColors;
    final locale = Localizations.localeOf(context);
    final currencySymbol = CurrencySymbolScope.of(context);
    final subscription = data.nextSubscription;

    return HomeCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: colors.aiBg,
              borderRadius: FinoRadius.all(16),
            ),
            child: Icon(LucideIcons.repeat, size: 18, color: colors.ai),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.homeSubscriptionsTitle(
                    CurrencyFormatter.format(
                      data.monthlySubscriptions,
                      locale: locale,
                      symbol: currencySymbol,
                    ),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.finoText.labelLarge?.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.homeSubscriptionUpcoming(
                    subscription.name,
                    subscription.daysUntilRenewal,
                    CurrencyFormatter.format(
                      subscription.amount,
                      locale: locale,
                      symbol: currencySymbol,
                    ),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.finoText.labelSmall?.copyWith(
                    fontSize: 11,
                    color: colors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          HomeTextAction(
            label: l10n.homeManage,
            color: colors.textPrimary,
            backgroundColor: colors.subtleBg,
            icon: LucideIcons.chevronRight,
            onTap: onManageTap,
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
          ),
        ],
      ),
    );
  }
}
