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
  final ValueChanged<double> onContinue;
  final bool isSaving;

  @override
  ConsumerState<EntrySalaryScreen> createState() => _EntrySalaryScreenState();
}

class _EntrySalaryScreenState extends ConsumerState<EntrySalaryScreen> {
  final _form = GlobalKey<FormState>();
  final _salary = TextEditingController();
  final _amountFormatter = DecimalAmountInputFormatter();

  @override
  void dispose() {
    _salary.dispose();
    super.dispose();
  }

  double? _parse(String? value) =>
      double.tryParse((value ?? '').trim().replaceAll(',', '.'));

  void _submit() {
    if (widget.isSaving || _form.currentState?.validate() != true) return;
    final salary = _parse(_salary.text);
    if (salary == null) return;
    FocusScope.of(context).unfocus();
    widget.onContinue(salary);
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
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    l10n.entryBudgetSetup,
                    style: text.labelMedium?.copyWith(
                      color: colors.safe,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    l10n.entrySalaryRequired,
                    style: text.labelSmall?.copyWith(
                      color: colors.textSecondary,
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
              Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF113A34), Color(0xFF16705E)],
                  ),
                  borderRadius: BorderRadius.circular(19),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 8,
                  children: [
                    Text(
                      l10n.entrySalaryHow,
                      style: text.labelMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 5,
                      children: [
                        for (final (label, detail) in [
                          (l10n.homeIncome, l10n.entrySalaryIncome),
                          (l10n.homeExpense, l10n.entrySalaryCosts),
                          (l10n.homeRemainingBudget, l10n.entrySalaryBalance),
                        ])
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: colors.cardBg,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                spacing: 3,
                                children: [
                                  Text(
                                    label,
                                    style: text.labelSmall?.copyWith(
                                      fontSize: 10,
                                      color: colors.textSecondary,
                                    ),
                                  ),
                                  Text(
                                    detail,
                                    style: text.labelSmall?.copyWith(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  color: colors.cardBg,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: colors.cardBorder),
                ),
                child: Form(
                  key: _form,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 9,
                    children: [
                      TextFormField(
                        controller: _salary,
                        inputFormatters: [_amountFormatter],
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) => _submit(),
                        decoration: InputDecoration(
                          labelText: l10n.entrySalaryNet,
                          hintText: l10n.entrySalaryHint,
                          suffixText: symbol,
                        ),
                        validator: (value) {
                          final salary = _parse(value);
                          return salary == null ||
                                  !salary.isFinite ||
                                  salary <= 0 ||
                                  salary > 999999999.99
                              ? l10n.entrySalaryInvalid
                              : null;
                        },
                      ),
                      Text(
                        l10n.entrySalaryHelp,
                        style: text.labelSmall?.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                      EntryPrimaryButton(
                        label: l10n.entrySalaryContinue,
                        onPressed: widget.isSaving ? null : _submit,
                        isLoading: widget.isSaving,
                      ),
                    ],
                  ),
                ),
              ),
              EntryNotice(message: l10n.entrySalaryAccount),
            ],
          ),
        ),
      ),
    );
  }
}
