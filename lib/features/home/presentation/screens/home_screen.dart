import 'package:finmanage/core/theme/fino_theme.dart';
import 'package:finmanage/core/currency/currency_symbol_scope.dart';
import 'package:finmanage/features/finance/presentation/sheets/transaction_detail_sheet.dart';
import 'package:finmanage/features/home/providers/home_preview_provider.dart';
import 'package:finmanage/features/notifications/presentation/notifications_screen.dart';
import 'package:finmanage/features/finance/presentation/sheets/daily_limit_sheet.dart';
import 'package:finmanage/features/home/presentation/widgets/daily_limit_card.dart';
import 'package:finmanage/features/home/presentation/widgets/home_header.dart';
import 'package:finmanage/features/home/presentation/widgets/monthly_summary_strip.dart';
import 'package:finmanage/features/home/presentation/widgets/recent_transactions_section.dart';
import 'package:finmanage/features/home/presentation/widgets/savings_goals_card.dart';
import 'package:finmanage/features/savings/presentation/screens/savings_screen.dart';
import 'package:finmanage/features/home/presentation/widgets/subscriptions_card.dart';
import 'package:finmanage/features/transactions/providers/subscription_provider.dart';
import 'package:finmanage/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({
    super.key,
    required this.onManageSubscriptionsTap,
    required this.onStatisticsTap,
    required this.onTransactionsTap,
  });

  final VoidCallback onManageSubscriptionsTap;
  final VoidCallback onStatisticsTap;
  final VoidCallback onTransactionsTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.finoColors;
    final data = ref.watch(homePreviewProvider);
    final subscriptions = ref.watch(subscriptionProvider);
    final monthlySubscriptionTotal = subscriptions
        .where((subscription) => subscription.active)
        .fold<double>(
          0,
          (total, subscription) => total + subscription.monthlyEquivalent,
        );
    final currentData = data.copyWith(
      monthlySubscriptions: monthlySubscriptionTotal,
    );

    void showPreviewOnlyMessage() {
      final l10n = AppLocalizations.of(context);
      final messenger = ScaffoldMessenger.of(context);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.homePreviewOnlyMessage)));
    }

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: colors.bg,
        statusBarIconBrightness: context.isDarkTheme
            ? Brightness.light
            : Brightness.dark,
        systemNavigationBarColor: colors.cardBg,
        systemNavigationBarIconBrightness: context.isDarkTheme
            ? Brightness.light
            : Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: colors.bg,
        body: SafeArea(
          bottom: false,
          child: ListView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            children: [
              HomeHeader(
                data: data,
                onProTap: showPreviewOnlyMessage,
                onAiCoachTap: showPreviewOnlyMessage,
                onNotificationsTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const NotificationsScreen(),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              DailyLimitCard(
                data: data,
                onAdjustTap: () => showDailyLimitSheet(context, ref),
                onStatisticsTap: onStatisticsTap,
              ),
              const SizedBox(height: 14),
              MonthlySummaryStrip(data: currentData),
              const SizedBox(height: 14),
              SavingsGoalsCard(
                data: data,
                onCreateTap: () => showSavingsGoalEditor(
                  context,
                  ref,
                  currencySymbol: CurrencySymbolScope.of(context),
                ),
                onSeeAllTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => SavingsScreen(
                      onBack: () => Navigator.of(context).pop(),
                      currencySymbol: CurrencySymbolScope.of(context),
                    ),
                  ),
                ),
                onGoalTap: (_) => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => SavingsScreen(
                      onBack: () => Navigator.of(context).pop(),
                      currencySymbol: CurrencySymbolScope.of(context),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              SubscriptionsCard(
                data: data,
                subscriptions: subscriptions,
                onManageTap: onManageSubscriptionsTap,
              ),
              const SizedBox(height: 14),
              RecentTransactionsSection(
                data: data,
                onSeeAllTap: onTransactionsTap,
                onTransactionTap: (transaction) => showTransactionDetailSheet(
                  context,
                  ref,
                  transaction,
                  currencySymbol: CurrencySymbolScope.of(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
