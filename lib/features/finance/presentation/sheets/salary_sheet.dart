import 'package:finmanage/features/finance/presentation/payday_preview.dart';
import 'package:finmanage/core/presentation/fino_bottom_sheet.dart';
import 'package:finmanage/core/currency/currency_symbol_scope.dart';
import 'package:finmanage/core/formatting/decimal_amount_input_formatter.dart';
import 'package:finmanage/core/theme/fino_design_tokens.dart';
import 'package:finmanage/core/theme/fino_theme.dart';
import 'package:finmanage/features/auth/presentation/auth_failure_message.dart';
import 'package:finmanage/features/home/providers/home_preview_provider.dart';
import 'package:finmanage/features/profile/data/current_user.dart';
import 'package:finmanage/features/profile/providers/current_user_provider.dart';
import 'package:finmanage/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

Future<void> showSalarySheet(
  BuildContext context,
  WidgetRef ref, {
  SalarySettings? savedSalary,
}) async {
  final l10n = AppLocalizations.of(context);
  final currencySymbol = CurrencySymbolScope.of(context);
  final saved = await showFinoBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (_) => SalarySheet(
      currencySymbol: currencySymbol,
      savedSalary: savedSalary,
      onSave: (amount, day, repeatsMonthly) async {
        final updated = savedSalary == null
            ? null
            : await ref
                  .read(currentUserProvider.notifier)
                  .saveSalary(
                    SalarySettings(
                      amountMinor: (amount * 100).round(),
                      currency: savedSalary.currency,
                      payday: day,
                      repeatsMonthly: repeatsMonthly,
                    ),
                  );
        if (!context.mounted) return;
        ref
            .read(homePreviewProvider.notifier)
            .updateSalary(
              amount: updated?.amount ?? amount,
              salaryDay: updated?.payday ?? day,
              repeatsMonthly: updated?.repeatsMonthly ?? repeatsMonthly,
            );
      },
    ),
  );
  if (saved == true && context.mounted) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.salarySavedToast)));
  }
}

class SalarySheet extends ConsumerStatefulWidget {
  const SalarySheet({
    super.key,
    required this.currencySymbol,
    required this.savedSalary,
    required this.onSave,
  });

  final String currencySymbol;
  final SalarySettings? savedSalary;
  final Future<void> Function(double amount, int day, bool repeatsMonthly)
  onSave;

  @override
  ConsumerState<SalarySheet> createState() => _SalarySheetState();
}

class _SalarySheetState extends ConsumerState<SalarySheet> {
  late final TextEditingController _amountController;
  late final TextEditingController _dayController;
  final _amountFormatter = DecimalAmountInputFormatter();
  late bool _repeatsMonthly;
  bool _isSaving = false;
  String? _validationError;

  @override
  void initState() {
    super.initState();
    final data = ref.read(homePreviewProvider);
    final saved = widget.savedSalary;
    _amountController = TextEditingController(
      text: (saved?.amount ?? data.monthlySalary)
          .toStringAsFixed(2)
          .replaceFirst(RegExp(r'\.?0+$'), ''),
    );
    _dayController = TextEditingController(
      text: (saved?.payday ?? data.salaryDay).toString(),
    );
    _repeatsMonthly = saved?.repeatsMonthly ?? data.salaryAutoRepeat;
  }

  @override
  void dispose() {
    _amountController.dispose();
    _dayController.dispose();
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
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              _SheetHandle(),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.salarySheetTitle,
                      style: context.finoText.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: MaterialLocalizations.of(context)
                        .closeButtonTooltip,
                    onPressed: _isSaving
                        ? null
                        : () => Navigator.of(context).pop(),
                    icon: const Icon(LucideIcons.x, size: 18),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
                decoration: BoxDecoration(
                  color: colors.subtleBg,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.salaryAutoRepeat,
                            style: context.finoText.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            l10n.salaryAutoRepeatSubtitle,
                            style: context.finoText.labelSmall?.copyWith(
                              color: colors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: _repeatsMonthly,
                      onChanged: _isSaving
                          ? null
                          : (value) => setState(() => _repeatsMonthly = value),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _LabeledField(
                      label: '${l10n.salaryAmountLabel} ($symbol)',
                      controller: _amountController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatter: _amountFormatter,
                      enabled: !_isSaving,
                      onChanged: _clearValidationError,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _LabeledField(
                      label: l10n.salaryDayLabel,
                      controller: _dayController,
                      keyboardType: TextInputType.number,
                      inputFormatter: FilteringTextInputFormatter.digitsOnly,
                      enabled: !_isSaving,
                      onChanged: () => setState(() => _validationError = null),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (int.tryParse(_dayController.text) case final int day
                  when day >= 1 && day <= 31)
                PaydayPreview(
                  day: day,
                  enabled: _repeatsMonthly,
                  nextDueOn: day == widget.savedSalary?.payday
                      ? widget.savedSalary?.nextDueOn
                      : null,
                ),
              if (_validationError != null) ...[
                const SizedBox(height: 6),
                Text(
                  _validationError!,
                  style: context.finoText.labelSmall?.copyWith(
                    color: colors.danger,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _isSaving ? null : _save,
                icon: const Icon(LucideIcons.check, size: 17),
                label: Text(l10n.profileSave),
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
    if (_isSaving) return;
    final l10n = AppLocalizations.of(context);
    final amount = double.tryParse(
      _amountController.text.trim().replaceAll(',', '.'),
    );
    final day = int.tryParse(_dayController.text.trim());
    if (amount == null ||
        !amount.isFinite ||
        amount <= 0 ||
        amount > SalarySettings.maxAmountMinor / 100 ||
        day == null ||
        day < 1 ||
        day > 31) {
      setState(() => _validationError = l10n.salaryInvalidValues);
      return;
    }

    setState(() {
      _isSaving = true;
      _validationError = null;
    });
    try {
      await widget.onSave(amount, day, _repeatsMonthly);
      if (mounted) Navigator.of(context).pop(true);
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _validationError = authFailureMessage(l10n, error);
      });
    }
  }

  void _clearValidationError() {
    if (_validationError != null) setState(() => _validationError = null);
  }
}

class _LabeledField extends StatelessWidget {
  const _LabeledField({
    required this.label,
    required this.controller,
    required this.keyboardType,
    required this.inputFormatter,
    required this.enabled,
    required this.onChanged,
  });

  final String label;
  final TextEditingController controller;
  final TextInputType keyboardType;
  final TextInputFormatter inputFormatter;
  final bool enabled;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.only(bottom: 5),
        child: Text(
          label,
          style: context.finoText.labelSmall?.copyWith(
            color: context.finoColors.textSecondary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      TextField(
        controller: controller,
        keyboardType: keyboardType,
        inputFormatters: [inputFormatter],
        enabled: enabled,
        onChanged: (_) => onChanged(),
        decoration: const InputDecoration(
          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        ),
      ),
    ],
  );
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
