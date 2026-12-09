import 'package:finmanage/core/currency/currency_provider.dart';
import 'package:finmanage/core/formatting/currency_formatter.dart';
import 'package:finmanage/core/theme/fino_theme.dart';
import 'package:finmanage/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

enum EntryExample { budget, savings, subscriptions }

class OnboardingExample extends ConsumerWidget {
  const OnboardingExample({super.key, required this.example});

  final EntryExample example;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.finoColors;
    final text = context.finoText;
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final symbol = ref.watch(finoCurrencyProvider).symbol;
    String money(num amount) =>
        CurrencyFormatter.format(amount, locale: locale, symbol: symbol);

    final (icon, heading, title, detail, start, end) = switch (example) {
      EntryExample.budget => (
        LucideIcons.chartNoAxesColumnIncreasing,
        l10n.homeDailyLimitTitle,
        l10n.entryBudgetTitle,
        l10n.entryBudgetDetail,
        const Color(0xFF113A34),
        const Color(0xFF16705E),
      ),
      EntryExample.savings => (
        LucideIcons.target,
        l10n.entrySavingsGoal,
        l10n.entrySavingsTitle,
        l10n.entrySavingsDetail,
        const Color(0xFF303047),
        const Color(0xFF514E79),
      ),
      EntryExample.subscriptions => (
        LucideIcons.repeat,
        l10n.entrySubsRenewals,
        l10n.entrySubsTitle,
        l10n.entrySubsDetail,
        const Color(0xFF3F3328),
        const Color(0xFF77563D),
      ),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Container(
          padding: const EdgeInsets.all(11),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [start, end],
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              Row(
                spacing: 5,
                children: [
                  Icon(icon, size: 14, color: Colors.white),
                  Expanded(
                    child: Text(
                      heading,
                      style: text.labelSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: .10),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: .35),
                      ),
                    ),
                    child: Text(
                      l10n.entrySamplePreview,
                      style: text.labelSmall?.copyWith(
                        color: Colors.white,
                        fontSize: 9,
                      ),
                    ),
                  ),
                ],
              ),
              Container(
                constraints: const BoxConstraints(minHeight: 148),
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: colors.cardBg,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: 7,
                  children: switch (example) {
                    EntryExample.budget => [
                      _Metric(
                        label: l10n.entryBudgetRemaining,
                        value: money(320),
                        badge: l10n.statsWithinLimit,
                      ),
                      _Meter(
                        value: 530 / 850,
                        first: l10n.entryBudgetSpent(money(530)),
                        second: l10n.entryBudgetLimit(money(850)),
                      ),
                      _ExampleRow(
                        icon: LucideIcons.shoppingCart,
                        title: l10n.homeCategoryMarket,
                        detail: l10n.entryBudgetToday,
                        amount: money(345),
                      ),
                    ],
                    EntryExample.savings => [
                      _ExampleRow(
                        icon: LucideIcons.smartphone,
                        title: l10n.homeGoalPhone,
                        detail: l10n.entrySavingsGoal,
                        purple: true,
                      ),
                      _Metric(
                        label: l10n.entrySavingsSaved,
                        value: money(7500),
                        badge: NumberFormat.percentPattern(locale.toString())
                            .format(.75),
                      ),
                      _Meter(
                        value: .75,
                        first: l10n.entrySavingsTarget(money(10000)),
                        second: l10n.entrySavingsLeft(money(2500)),
                      ),
                    ],
                    EntryExample.subscriptions => [
                      _Metric(
                        label: l10n.entrySubsNextPayment,
                        value: l10n.entrySubsTwoDays,
                      ),
                      _ExampleRow(
                        icon: LucideIcons.repeat,
                        title: 'Spotify',
                        detail: l10n.entrySubsMonthly,
                        amount: money(99),
                      ),
                      _ExampleRow(
                        icon: LucideIcons.dumbbell,
                        title: l10n.entrySubsGym,
                        detail: l10n.entrySubsFourDays,
                        amount: money(1450),
                        purple: true,
                      ),
                    ],
                  },
                ),
              ),
            ],
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 3,
          children: [
            Text(
              title,
              style: text.labelMedium?.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              detail,
              style: text.bodySmall?.copyWith(
                color: colors.textSecondary,
                height: 1.4,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value, this.badge});

  final String label;
  final String value;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final colors = context.finoColors;
    final text = context.finoText;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: text.labelSmall?.copyWith(
                  color: colors.textSecondary,
                  fontSize: 10,
                ),
              ),
              Text(
                value,
                style: text.titleLarge?.copyWith(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -.7,
                ),
              ),
            ],
          ),
        ),
        if (badge != null)
          Container(
            margin: const EdgeInsetsDirectional.only(start: 5),
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
            decoration: BoxDecoration(
              color: colors.safeBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              badge!,
              style: text.labelSmall?.copyWith(
                color: colors.safe,
                fontSize: 9.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
      ],
    );
  }
}

class _Meter extends StatelessWidget {
  const _Meter({
    required this.value,
    required this.first,
    required this.second,
  });

  final double value;
  final String first;
  final String second;

  @override
  Widget build(BuildContext context) {
    final colors = context.finoColors;
    final style = context.finoText.labelSmall?.copyWith(
      fontSize: 10,
      color: colors.textSecondary,
    );
    return Column(
      spacing: 4,
      children: [
        LinearProgressIndicator(
          value: value,
          minHeight: 6,
          color: colors.safe,
          backgroundColor: colors.subtleBg,
          borderRadius: BorderRadius.circular(8),
        ),
        Row(
          spacing: 6,
          children: [
            Expanded(child: Text(first, style: style)),
            Flexible(
              child: Text(second, style: style, textAlign: TextAlign.end),
            ),
          ],
        ),
      ],
    );
  }
}

class _ExampleRow extends StatelessWidget {
  const _ExampleRow({
    required this.icon,
    required this.title,
    required this.detail,
    this.amount,
    this.purple = false,
  });

  final IconData icon;
  final String title;
  final String detail;
  final String? amount;
  final bool purple;

  @override
  Widget build(BuildContext context) {
    final colors = context.finoColors;
    final text = context.finoText;
    return Container(
      decoration: BoxDecoration(
        color: colors.subtleBg,
        borderRadius: BorderRadius.circular(9),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 5),
      child: Row(
        spacing: 7,
        children: [
          Container(
            width: 27,
            height: 27,
            decoration: BoxDecoration(
              color: purple ? colors.aiBg : colors.safeBg,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              size: 14,
              color: purple ? colors.ai : colors.safe,
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: text.labelSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    fontSize: 11,
                  ),
                ),
                Text(
                  detail,
                  style: text.labelSmall?.copyWith(
                    fontSize: 10,
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          if (amount != null)
            Text(
              amount!,
              style: text.labelSmall?.copyWith(
                fontWeight: FontWeight.w800,
                fontSize: 11,
              ),
            ),
        ],
      ),
    );
  }
}
