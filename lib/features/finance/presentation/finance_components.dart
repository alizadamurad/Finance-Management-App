import 'package:flutter/material.dart';
import 'package:finmanage/core/theme/fino_theme.dart';
import 'package:finmanage/core/formatting/currency_formatter.dart';
import 'package:finmanage/core/formatting/decimal_amount_input_formatter.dart';
import 'package:finmanage/core/presentation/fino_bottom_sheet.dart';
import 'package:finmanage/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

String cashLabel(BuildContext context, double value, String symbol) =>
    CurrencyFormatter.format(
      value,
      locale: Localizations.localeOf(context),
      symbol: symbol,
    );
String shortDate(BuildContext context, DateTime date) =>
    DateFormat.yMMMd(Localizations.localeOf(context).toString()).format(date);
String percentLabel(BuildContext context, double value) =>
    NumberFormat.percentPattern(Localizations.localeOf(context).toString())
        .format(value);
double? parseCash(String input) {
  final amount = double.tryParse(input.trim().replaceAll(',', '.'));
  return amount == null ||
          !amount.isFinite ||
          amount < 0 ||
          amount > 999999999.99
      ? null
      : amount;
}

class FinanceTabs extends StatelessWidget {
  const FinanceTabs({
    super.key,
    required this.labels,
    required this.second,
    required this.onChange,
  });
  final List<String> labels;
  final bool second;
  final ValueChanged<bool> onChange;
  @override
  Widget build(BuildContext context) {
    final c = context.finoColors;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: c.subtleBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.cardBorder),
      ),
      child: Row(
        spacing: 3,
        children: [
          for (final (i, label) in labels.indexed)
            Expanded(
              child: Semantics(
                selected: second == (i == 1),
                child: Material(
                  color: second == (i == 1) ? c.cardBg : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => onChange(i == 1),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 10,
                        horizontal: 3,
                      ),
                      child: Text(
                        label,
                        textAlign: TextAlign.center,
                        style: context.finoText.labelMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: second == (i == 1)
                              ? c.textPrimary
                              : c.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class FinancePanel extends StatelessWidget {
  const FinancePanel({
    super.key,
    required this.children,
    this.inset = false,
    this.onTap,
  });
  final List<Widget> children;
  final bool inset;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    final c = context.finoColors;
    return Material(
      color: inset ? c.subtleBg : c.cardBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(inset ? 14 : 20),
        side: inset ? BorderSide.none : BorderSide(color: c.cardBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.all(inset ? 11 : 15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: inset ? 4 : 12,
            children: children,
          ),
        ),
      ),
    );
  }
}

class FinanceRow extends StatelessWidget {
  const FinanceRow(
    this.title,
    this.value, {
    super.key,
    this.icon,
    this.color,
    this.subtitle,
    this.action = false,
  });
  final String title, value;
  final IconData? icon;
  final String? subtitle;
  final Color? color;
  final bool action;
  @override
  Widget build(BuildContext context) {
    final c = context.finoColors;
    final tint = color ?? c.safe;
    return Row(
      spacing: 9,
      children: [
        if (icon != null)
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: tint.withValues(alpha: .12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 18, color: tint),
          ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: context.finoText.labelMedium?.copyWith(
                  fontWeight: icon == null ? FontWeight.w600 : FontWeight.w800,
                  color: icon == null ? c.textSecondary : c.textPrimary,
                  fontSize: icon == null ? 11.5 : 13,
                ),
              ),
              if (subtitle != null)
                Text(
                  subtitle!,
                  style: context.finoText.labelSmall?.copyWith(
                    color: c.textSecondary,
                  ),
                ),
            ],
          ),
        ),
        if (value.isNotEmpty)
          ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.sizeOf(context).width * .36,
            ),
            child: Align(
              widthFactor: 1,
              alignment: Alignment.centerRight,
              child: Text(
                value,
                textAlign: TextAlign.end,
                style: context.finoText.labelMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        if (action) Icon(Icons.chevron_right, size: 17, color: c.textSecondary),
      ],
    );
  }
}

class MoneyField extends StatelessWidget {
  const MoneyField({
    super.key,
    required this.label,
    required this.controller,
    this.onChanged,
    this.readOnly = false,
    this.symbol,
  });
  final String label;
  final String? symbol;
  final TextEditingController controller;
  final ValueChanged<String>? onChanged;
  final bool readOnly;
  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    readOnly: readOnly,
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    inputFormatters: [DecimalAmountInputFormatter()],
    onChanged: onChanged,
    decoration: InputDecoration(
      labelText: label,
      hintText: '0',
      suffixText: symbol,
    ),
  );
}

Future<T?> financeSheet<T>(
  BuildContext context,
  String title,
  WidgetBuilder body,
) => showFinoBottomSheet<T>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  backgroundColor: Colors.transparent,
  builder: (ctx) => Container(
    decoration: BoxDecoration(
      color: ctx.finoColors.cardBg,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
    ),
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom),
    child: SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 13,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: ctx.finoColors.cardBorder,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: ctx.finoText.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                CloseButton(onPressed: () => Navigator.pop(ctx)),
              ],
            ),
            body(ctx),
          ],
        ),
      ),
    ),
  ),
);

Future<bool> confirmFinance(
  BuildContext context,
  String title,
  String description,
  String action, {
  bool danger = false,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(description),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(AppLocalizations.of(ctx).savingsCancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: danger
                  ? ctx.finoColors.danger
                  : ctx.finoColors.safe,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(action),
          ),
        ],
      ),
    ) ??
    false;
