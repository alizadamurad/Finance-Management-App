import 'package:finmanage/core/currency/currency_symbol_scope.dart';
import 'package:finmanage/core/formatting/currency_formatter.dart';
import 'package:finmanage/core/formatting/decimal_amount_input_formatter.dart';
import 'package:finmanage/core/presentation/fino_bottom_sheet.dart';
import 'package:finmanage/core/theme/fino_design_tokens.dart';
import 'package:finmanage/core/theme/fino_theme.dart';
import 'package:finmanage/features/finance/presentation/finance_components.dart';
import 'package:finmanage/features/home/providers/home_preview_provider.dart';
import 'package:finmanage/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

Future<void> showDailyLimitSheet(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context);
  final currencySymbol = CurrencySymbolScope.of(context);
  final updatedLimit = await showFinoBottomSheet<double>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (_) => DailyLimitSheet(currencySymbol: currencySymbol),
  );
  if (updatedLimit == null || !context.mounted) return;

  final amount = CurrencyFormatter.format(
    updatedLimit,
    locale: Localizations.localeOf(context),
    symbol: CurrencySymbolScope.of(context),
  );
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(l10n.dailyLimitUpdated(amount))));
}

class DailyLimitSheet extends ConsumerStatefulWidget {
  const DailyLimitSheet({super.key, required this.currencySymbol});

  final String currencySymbol;

  @override
  ConsumerState<DailyLimitSheet> createState() => _DailyLimitSheetState();
}

class _DailyLimitSheetState extends ConsumerState<DailyLimitSheet> {
  late final _controller = TextEditingController(
    text: NumberFormat(
      '0.##',
      Localizations.localeOf(context).toString(),
    ).format(ref.read(homePreviewProvider).dailyLimit),
  );
  String? _validationError;
  bool _saving = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.finoColors;
    final symbol = widget.currencySymbol;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.cardBg,
          borderRadius: FinoRadius.top(FinoRadius.sheet),
          border: Border.all(color: colors.cardBorder),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 10, 18, 22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _SheetHandle(),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.homeDailyLimitTitle,
                      style: context.finoText.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: MaterialLocalizations.of(context)
                        .closeButtonTooltip,
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(LucideIcons.x, size: 18),
                  ),
                ],
              ),
              Text(
                l10n.dailyLimitThresholdNotice,
                style: context.finoText.bodySmall?.copyWith(
                  color: colors.textSecondary,
                ),
              ),
              const SizedBox(height: 13),
              TextField(
                controller: _controller,
                readOnly: _saving,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [DecimalAmountInputFormatter()],
                onChanged: (_) => setState(() => _validationError = null),
                textAlign: TextAlign.center,
                style: context.finoText.headlineMedium?.copyWith(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
                decoration: InputDecoration(
                  suffixText: symbol,
                  errorText: _validationError,
                  suffixStyle: context.finoText.titleMedium?.copyWith(
                    fontSize: 20,
                    color: colors.textSecondary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [600, 850, 1000, 1500].map((value) {
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: _PresetButton(
                        label: '$value $symbol',
                        onTap: () {
                          if (_saving) return;
                          _controller.text = value.toString();
                          setState(() => _validationError = null);
                        },
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 15),
              FilledButton.icon(
                onPressed: _saving ? null : _save,
                icon: const Icon(LucideIcons.check, size: 17),
                label: Text(l10n.dailyLimitSave),
                style: FilledButton.styleFrom(
                  backgroundColor: colors.safe,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _save() async {
    if (_saving) return;
    final amount = parseCash(_controller.text);
    if (amount == null) {
      setState(
        () =>
            _validationError = AppLocalizations.of(context)
                .quickAddInvalidAmount,
      );
      return;
    }
    setState(() => _saving = true);
    try {
      await ref.read(homePreviewProvider.notifier).updateDailyLimit(amount);
      if (mounted) Navigator.of(context).pop(amount);
    } on Exception {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _validationError = AppLocalizations.of(context).financeWriteFailed;
      });
    }
  }
}

class _PresetButton extends StatelessWidget {
  const _PresetButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.finoColors;
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        foregroundColor: colors.textPrimary,
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        side: BorderSide(color: colors.cardBorder),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          label,
          style: context.finoText.labelSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _SheetHandle extends StatelessWidget {
  const _SheetHandle();

  @override
  Widget build(BuildContext context) => Center(
    child: Container(
      width: 40,
      height: 4,
      decoration: BoxDecoration(
        color: context.finoColors.cardBorder,
        borderRadius: BorderRadius.circular(99),
      ),
    ),
  );
}
