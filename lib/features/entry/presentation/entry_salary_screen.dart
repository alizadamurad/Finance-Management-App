import 'package:finmanage/features/finance/presentation/payday_preview.dart';
import 'package:finmanage/core/currency/currency_provider.dart';
import 'package:finmanage/core/formatting/decimal_amount_input_formatter.dart';
import 'package:finmanage/core/theme/fino_theme.dart';
import 'package:finmanage/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'widgets/entry_components.dart';

class EntrySalaryScreen extends ConsumerStatefulWidget {
  const EntrySalaryScreen({
    super.key,
    required this.onBack,
    required this.onContinue,
    this.isSaving = false,
  });

  final VoidCallback onBack;
  final void Function(double salary, int day, double balance) onContinue;
  final bool isSaving;

  @override
  ConsumerState<EntrySalaryScreen> createState() => _EntrySalaryScreenState();
}

class _EntrySalaryScreenState extends ConsumerState<EntrySalaryScreen> {
  final _form = GlobalKey<FormState>();
  final _balance = TextEditingController();
  int _day = 1;
  final _salary = TextEditingController();
  final _amountFormatter = DecimalAmountInputFormatter();

  @override
  void dispose() {
    _salary.dispose();
    _balance.dispose();
    super.dispose();
  }

  double? _parse(String? value) =>
      double.tryParse((value ?? '').trim().replaceAll(',', '.'));

  void _submit() {
    if (widget.isSaving || _form.currentState?.validate() != true) return;
    final salary = _parse(_salary.text);
    if (salary == null) return;
    FocusScope.of(context).unfocus();
    widget.onContinue(salary, _day, _parse(_balance.text) ?? 0);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.finoColors;
    final text = context.finoText;
    final symbol = ref.watch(finoCurrencyProvider).symbol;
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              EntryHeader(onBack: widget.onBack),
              Row(
                spacing: 7,
                children: [
                  Icon(Icons.payments_outlined, size: 16, color: colors.safe),
                  Text(
                    l10n.entryBudgetSetup,
                    style: text.labelMedium?.copyWith(
                      color: colors.safe,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              Text(
                l10n.entrySalaryTitle,
                style: text.headlineMedium?.copyWith(fontSize: 31),
              ),
              Text(
                l10n.entrySalaryIntro,
                style: text.bodyMedium?.copyWith(color: colors.textSecondary),
              ),
              Form(
                key: _form,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 8,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 9,
                      children: [
                        Expanded(
                          child: Text(
                            '${l10n.entrySalaryNet} ($symbol)',
                            style: text.labelSmall?.copyWith(
                              color: colors.textSecondary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            l10n.payDay,
                            style: text.labelSmall?.copyWith(
                              color: colors.textSecondary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 9,
                      children: [
                        Expanded(
                          child: TextFormField(
                            key: const ValueKey('salaryAmount'),
                            controller: _salary,
                            inputFormatters: [_amountFormatter],
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            textInputAction: TextInputAction.next,
                            decoration: InputDecoration(
                              hintText: '35000',
                              errorMaxLines: 3,
                            ),
                            validator: (v) {
                              final n = _parse(v);
                              return n == null ||
                                      !n.isFinite ||
                                      n <= 0 ||
                                      n > 999999999.99
                                  ? l10n.entrySalaryInvalid
                                  : null;
                            },
                          ),
                        ),
                        Expanded(
                          child: DropdownButtonFormField<int>(
                            initialValue: _day,
                            isExpanded: true,
                            decoration: const InputDecoration(),
                            items: [
                              for (int day = 1; day <= 31; day++)
                                DropdownMenuItem(
                                  value: day,
                                  child: Text(
                                    l10n.payDayNumber(day),
                                    style: text.bodySmall,
                                  ),
                                ),
                            ],
                            onChanged: widget.isSaving
                                ? null
                                : (v) => setState(() => _day = v ?? 1),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    PaydayPreview(day: _day, first: true),
                    const SizedBox(height: 2),
                    Text(
                      '${l10n.openingAmount} ($symbol) · ${l10n.openingOptional}',
                      style: text.labelSmall?.copyWith(
                        color: colors.textSecondary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    TextFormField(
                      key: const ValueKey('openingBalance'),
                      controller: _balance,
                      inputFormatters: [
                        DecimalAmountInputFormatter(signed: true),
                      ],
                      keyboardType: const TextInputType.numberWithOptions(
                        signed: true,
                        decimal: true,
                      ),
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => _submit(),
                      decoration: const InputDecoration(hintText: '0'),
                      validator: (v) {
                        if (v == null || v.isEmpty) return null;
                        final n = _parse(v);
                        return n == null ||
                                !n.isFinite ||
                                n.abs() > 999999999.99
                            ? l10n.openingInvalid
                            : null;
                      },
                    ),
                    Text(
                      l10n.openingHint,
                      style: text.bodySmall?.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 5),
                    EntryPrimaryButton(
                      label: l10n.entrySalaryContinue,
                      onPressed: widget.isSaving ? null : _submit,
                      isLoading: widget.isSaving,
                    ),
                    Text(
                      l10n.entrySalaryHelp,
                      textAlign: TextAlign.center,
                      style: text.labelSmall?.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
