import 'package:finmanage/features/finance/presentation/finance_components.dart';
import 'package:finmanage/core/presentation/fino_bottom_sheet.dart';
import 'package:finmanage/core/formatting/currency_formatter.dart';
import 'package:finmanage/core/theme/fino_colors.dart';
import 'package:finmanage/core/theme/fino_design_tokens.dart';
import 'package:finmanage/core/theme/fino_theme.dart';
import 'package:finmanage/features/home/data/home_preview_data.dart';
import 'package:finmanage/features/home/presentation/home_preview_localizations.dart';
import 'package:finmanage/features/home/providers/home_preview_provider.dart';
import 'package:finmanage/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

enum _DetailAction { saved, deleted }

class _DetailResult {
  const _DetailResult(this.action, {this.transaction});

  final _DetailAction action;
  final TransactionPreview? transaction;
}

Future<void> showTransactionDetailSheet(
  BuildContext context,
  WidgetRef ref,
  TransactionPreview transaction, {
  required String currencySymbol,
}) async {
  final l10n = AppLocalizations.of(context);
  if (transaction.linked) {
    final credit = transaction.kind == TransactionKind.income;
    final action = switch (transaction.category) {
      TransactionCategory.debt => credit ? l10n.creditRepaid : l10n.debtRepaid,
      TransactionCategory.savings => credit ? l10n.goalTaken : l10n.goalAdded,
      _ => l10n.openingTitle,
    };
    await financeSheet<void>(
      context,
      transaction.customTitle ?? l10n.openingTitle,
      (_) => FinancePanel(
        inset: true,
        children: [
          FinanceRow(
            action,
            '${credit ? '+' : '−'}${cashLabel(context, transaction.amount, currencySymbol)}',
            icon: transaction.category.icon,
            subtitle: shortDate(context, transaction.date),
          ),
        ],
      ),
    );
    return;
  }
  final result = await showFinoBottomSheet<_DetailResult>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (_) => TransactionDetailSheet(
      transaction: transaction,
      currencySymbol: currencySymbol,
    ),
  );
  if (!context.mounted || result == null) return;

  final controller = ref.read(homePreviewProvider.notifier);
  if (result.action == _DetailAction.saved && result.transaction != null) {
    controller.updateTransaction(
      original: transaction,
      updated: result.transaction!,
    );
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.transactionEditSaved)));
    return;
  }

  final removedIndex = controller.removeTransaction(transaction);
  if (removedIndex == null) return;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(l10n.transactionDeletedToast),
        action: SnackBarAction(
          label: l10n.actionUndo,
          textColor: Theme.of(context).extension<FinoColors>()!.safe,
          onPressed: () =>
              controller.restoreTransaction(transaction, removedIndex),
        ),
      ),
    );
}

class TransactionDetailSheet extends ConsumerStatefulWidget {
  const TransactionDetailSheet({
    super.key,
    required this.transaction,
    required this.currencySymbol,
  });

  final TransactionPreview transaction;
  final String currencySymbol;

  @override
  ConsumerState<TransactionDetailSheet> createState() =>
      _TransactionDetailSheetState();
}

class _TransactionDetailSheetState
    extends ConsumerState<TransactionDetailSheet> {
  late final TextEditingController _noteController;
  late TransactionCategory _category;
  late DateTime _date;

  @override
  void initState() {
    super.initState();
    _noteController = TextEditingController(
      text: widget.transaction.customTitle ?? '',
    );
    _category = widget.transaction.category;
    _date = widget.transaction.date;
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.finoColors;
    final transaction = widget.transaction;
    final locale = Localizations.localeOf(context);
    final isIncome = transaction.kind == TransactionKind.income;
    final amount = CurrencyFormatter.format(
      transaction.amount,
      locale: locale,
      symbol: widget.currencySymbol,
    );
    final categories = isIncome
        ? const [TransactionCategory.salary]
        : const [
            TransactionCategory.market,
            TransactionCategory.dining,
            TransactionCategory.coffee,
            TransactionCategory.transport,
            TransactionCategory.shopping,
            TransactionCategory.bills,
            TransactionCategory.other,
          ];
    final referenceDate = ref.watch(homePreviewProvider).referenceDate;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.88,
        ),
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
                const _SheetHandle(),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            transactionTitleLabel(
                              l10n,
                              transaction.title,
                              transaction.category,
                              transaction.customTitle,
                            ),
                            style: context.finoText.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${isIncome ? '+' : '−'}$amount',
                            style: context.finoText.titleSmall?.copyWith(
                              color: isIncome ? colors.safe : colors.danger,
                              fontWeight: FontWeight.w800,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ],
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
                const SizedBox(height: 12),
                _FieldLabel(label: l10n.transactionNoteLabel),
                TextField(
                  controller: _noteController,
                  keyboardType: TextInputType.text,
                  textCapitalization: TextCapitalization.sentences,
                  hintLocales: const [Locale('tr'), Locale('az'), Locale('en')],
                  autocorrect: true,
                  enableSuggestions: true,
                  decoration: InputDecoration(
                    hintText: l10n.transactionNoteHint,
                  ),
                ),
                const SizedBox(height: 13),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _FieldLabel(label: l10n.transactionDateLabel),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              onPressed: () => _pickDate(referenceDate),
                              icon: const Icon(
                                LucideIcons.calendarDays,
                                size: 15,
                              ),
                              label: Text(
                                DateFormat.yMMMd(locale.toString())
                                    .format(_date),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: colors.textPrimary,
                                side: BorderSide(color: colors.cardBorder),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 12,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _FieldLabel(label: l10n.transactionCategoryLabel),
                          DropdownButtonFormField<TransactionCategory>(
                            initialValue: _category,
                            isExpanded: true,
                            items: categories.map((category) {
                              return DropdownMenuItem(
                                value: category,
                                child: Text(
                                  transactionCategoryLabel(l10n, category),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              );
                            }).toList(),
                            onChanged: (value) {
                              if (value != null) {
                                setState(() => _category = value);
                              }
                            },
                            decoration: const InputDecoration(
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: _save,
                  icon: const Icon(LucideIcons.check, size: 17),
                  label: Text(l10n.transactionSaveChanges),
                  style: FilledButton.styleFrom(
                    backgroundColor: colors.safe,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: _delete,
                  icon: Icon(
                    LucideIcons.trash2,
                    size: 16,
                    color: colors.danger,
                  ),
                  label: Text(
                    l10n.transactionDelete,
                    style: TextStyle(color: colors.danger),
                  ),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: colors.dangerBg,
                    side: BorderSide(color: colors.dangerBg),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _pickDate(DateTime referenceDate) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date.isAfter(referenceDate) ? referenceDate : _date,
      firstDate: DateTime(referenceDate.year - 5),
      lastDate: referenceDate,
      locale: Localizations.localeOf(context),
    );
    if (picked != null && mounted) setState(() => _date = picked);
  }

  void _save() {
    final note = _noteController.text.trim();
    final updated = widget.transaction.copyWith(
      category: _category,
      date: _date,
      customTitle: note.isEmpty ? null : note,
      clearCustomTitle: note.isEmpty,
    );
    Navigator.of(context)
        .pop(_DetailResult(_DetailAction.saved, transaction: updated));
  }

  void _delete() {
    Navigator.of(context).pop(const _DetailResult(_DetailAction.deleted));
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 5),
    child: Text(
      label,
      style: context.finoText.labelSmall?.copyWith(
        color: context.finoColors.textSecondary,
        fontWeight: FontWeight.w700,
      ),
    ),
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
