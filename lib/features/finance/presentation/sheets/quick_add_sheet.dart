import 'package:finmanage/features/home/presentation/home_preview_localizations.dart';
import 'package:finmanage/core/presentation/fino_bottom_sheet.dart';
import 'package:finmanage/core/formatting/currency_formatter.dart';
import 'package:finmanage/core/formatting/decimal_amount_input_formatter.dart';
import 'package:finmanage/core/theme/fino_design_tokens.dart';
import 'package:finmanage/core/theme/fino_theme.dart';
import 'package:finmanage/features/home/data/home_preview_data.dart';
import 'package:finmanage/features/home/providers/home_preview_provider.dart';
import 'package:finmanage/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

Future<void> showQuickAddSheet(
  BuildContext context,
  WidgetRef ref, {
  required String currencySymbol,
}) async {
  ref.read(homePreviewProvider.notifier).syncDay(DateTime.now());
  final l10n = AppLocalizations.of(context);
  final savedKind = await showFinoBottomSheet<TransactionKind>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (_) => QuickAddSheet(currencySymbol: currencySymbol),
  );

  if (savedKind != null && context.mounted) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            savedKind == TransactionKind.expense
                ? l10n.quickAddExpenseSaved
                : l10n.quickAddIncomeSaved,
          ),
        ),
      );
  }
}

class QuickAddSheet extends ConsumerStatefulWidget {
  const QuickAddSheet({super.key, required this.currencySymbol});

  final String currencySymbol;

  @override
  ConsumerState<QuickAddSheet> createState() => _QuickAddSheetState();
}

class _QuickAddSheetState extends ConsumerState<QuickAddSheet> {
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  TransactionKind _kind = TransactionKind.expense;
  TransactionCategory _category = TransactionCategory.coffee;
  DateTime? _selectedDate;
  bool _saving = false;
  String? _amountError;
  bool _retryFailed = false;
  double? _confirmedBalance;
  String? _captureFeedback;

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(homePreviewProvider);
    final controller = ref.read(homePreviewProvider.notifier);
    final pending = controller.unconfirmed;
    return PopScope(
      canPop: !_saving,
      child: pending == null
          ? _form(context, data)
          : _pendingForm(context, pending, controller),
    );
  }

  Widget _pendingForm(
    BuildContext context,
    TransactionPreview pending,
    HomePreviewController controller,
  ) {
    final l10n = AppLocalizations.of(context);
    final colors = context.finoColors;
    final locale = Localizations.localeOf(context);
    final symbol = widget.currencySymbol;
    return Material(
      color: colors.cardBg,
      borderRadius: FinoRadius.top(FinoRadius.sheet),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              Text(
                l10n.quickAddUnconfirmed,
                style: context.finoText.titleMedium,
              ),
              Text(
                '${pending.customTitle ?? transactionCategoryLabel(l10n, pending.category)} · ${CurrencyFormatter.format(pending.signedAmount, locale: locale, symbol: symbol)}',
              ),
              Text(l10n.quickAddRetryHint),
              if (_retryFailed)
                Text(
                  l10n.financeWriteFailed,
                  style: TextStyle(color: colors.danger),
                ),
              FilledButton(
                onPressed: _saving ? null : () => _save(pending),
                child: Text(l10n.entryProfileRetry),
              ),
              TextButton(
                onPressed: _saving
                    ? null
                    : () {
                        controller.discardUnconfirmed();
                        setState(() {
                          _amountController.clear();
                          _noteController.clear();
                          _selectedDate = null;
                          _amountError = null;
                          _retryFailed = false;
                          _confirmedBalance = null;
                        });
                      },
                child: Text(l10n.quickAddStartNew),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _form(BuildContext context, HomePreviewData data) {
    final l10n = AppLocalizations.of(context);
    final colors = context.finoColors;
    final locale = Localizations.localeOf(context);
    final symbol = widget.currencySymbol;
    final date = _selectedDate ?? data.referenceDate;
    final isExpense = _kind == TransactionKind.expense;
    final categories = data.catalog
        .where((c) => isExpense ? c.expense : c.income)
        .toList();
    final amount = _parseAmount(_amountController.text);

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.9,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: colors.cardBg,
            borderRadius: FinoRadius.top(FinoRadius.sheet),
            border: Border.all(color: colors.cardBorder),
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _SheetHandle(),
                const SizedBox(height: 12),
                OverflowBar(
                  alignment: MainAxisAlignment.spaceBetween,
                  overflowSpacing: 6,
                  children: [
                    _TransactionTypeSelector(
                      kind: _kind,
                      onChanged: _changeKind,
                    ),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        _CaptureButton(
                          icon: LucideIcons.mic,
                          label: l10n.quickAddVoice,
                          onTap: _showCapturePreview,
                        ),
                        _CaptureButton(
                          icon: LucideIcons.camera,
                          label: l10n.quickAddReceipt,
                          onTap: _showCapturePreview,
                        ),
                      ],
                    ),
                  ],
                ),
                if (_captureFeedback != null) ...[
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      _captureFeedback!,
                      style: context.finoText.labelSmall?.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                TextField(
                  controller: _amountController,
                  autofocus: true,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [DecimalAmountInputFormatter()],
                  textAlign: TextAlign.center,
                  onChanged: (_) => setState(() {
                    _amountError = null;
                    _confirmedBalance = null;
                  }),
                  style: context.finoText.headlineMedium?.copyWith(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                  decoration: InputDecoration(
                    hintText: '0',
                    errorText: _amountError,
                    errorMaxLines: 3,
                    suffixText: symbol,
                    hintStyle: context.finoText.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      fontSize: 20,
                      color: colors.textSecondary,
                    ),
                    suffixStyle: context.finoText.titleMedium?.copyWith(
                      color: colors.textSecondary,
                      fontWeight: FontWeight.w800,
                      fontSize: 25,
                    ),
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [50, 150, 500].map((preset) {
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: _PillButton(
                          label: '+$preset $symbol',
                          onTap: () {
                            final current = _parseAmount(
                              _amountController.text,
                            );
                            _amountController.text = (current + preset)
                                .toString();
                            setState(() {
                              _amountError = null;
                              _confirmedBalance = null;
                            });
                          },
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _datePill(
                        label: l10n.quickAddToday,
                        date: data.referenceDate,
                      ),
                      const SizedBox(width: 6),
                      _datePill(
                        label: l10n.quickAddYesterday,
                        date: data.referenceDate.subtract(
                          const Duration(days: 1),
                        ),
                      ),
                      const SizedBox(width: 6),
                      _datePill(
                        label: l10n.quickAddTwoDaysAgo,
                        date: data.referenceDate.subtract(
                          const Duration(days: 2),
                        ),
                      ),
                      const SizedBox(width: 6),
                      _PillButton(
                        label: l10n.quickAddCalendar,
                        icon: LucideIcons.calendarDays,
                        selected: _selectedDate != null,
                        onTap: _pickDate,
                      ),
                    ],
                  ),
                ),
                if (isExpense && !_isToday(date, data.referenceDate)) ...[
                  const SizedBox(height: 10),
                  _ImpactMessage(
                    icon: LucideIcons.calendarDays,
                    text: l10n.quickAddPastDateImpact,
                    color: colors.textSecondary,
                    background: colors.subtleBg,
                  ),
                ] else if (isExpense && data.dailyLimit > 0) ...[
                  const SizedBox(height: 10),
                  _buildImpact(
                    context,
                    spentAfter: data.todaySpent + amount,
                    limit: data.dailyLimit,
                    locale: locale,
                    l10n: l10n,
                    currencySymbol: symbol,
                  ),
                ],
                const SizedBox(height: 12),
                GridView.builder(
                  itemCount: categories.length,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    mainAxisExtent: 64,
                    crossAxisSpacing: 6,
                    mainAxisSpacing: 6,
                  ),
                  itemBuilder: (context, index) {
                    final category = categories[index];
                    return _CategoryTile(
                      category: category,
                      selected: _category == category,
                      onTap: () => setState(() => _category = category),
                    );
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _noteController,
                  maxLength: 120,
                  keyboardType: TextInputType.text,
                  textCapitalization: TextCapitalization.sentences,
                  hintLocales: const [Locale('tr'), Locale('az'), Locale('en')],
                  autocorrect: true,
                  enableSuggestions: true,
                  decoration: InputDecoration(
                    counterText: '',
                    hintText: isExpense ? l10n.quickAddNote : l10n.incomeName,
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _saving ? null : _save,
                    icon: const Icon(LucideIcons.check, size: 17),
                    label: Text(
                      isExpense
                          ? l10n.quickAddSaveExpense
                          : l10n.quickAddSaveIncome,
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: isExpense ? colors.safe : colors.ai,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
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

  Widget _buildImpact(
    BuildContext context, {
    required double spentAfter,
    required double limit,
    required Locale locale,
    required AppLocalizations l10n,
    required String currencySymbol,
  }) {
    final colors = context.finoColors;
    final remaining = limit - spentAfter;
    final ratio = spentAfter / limit;
    final color = colors.limitStatusColor(ratio);
    final background = colors.limitStatusBg(ratio);
    final value = CurrencyFormatter.format(
      remaining.abs(),
      locale: locale,
      symbol: currencySymbol,
    );
    final message = remaining >= 0
        ? l10n.quickAddRemainingAfter(value)
        : l10n.quickAddOverLimit(value);

    return _ImpactMessage(
      text: message,
      trailing: CurrencyFormatter.formatPercent(ratio * 100, locale: locale),
      color: color,
      background: background,
    );
  }

  Widget _datePill({required String label, required DateTime date, Key? key}) =>
      _PillButton(
        key: key,
        label: label,
        selected: _isToday(
          _selectedDate ?? ref.read(homePreviewProvider).referenceDate,
          date,
        ),
        onTap: () => setState(() => _selectedDate = date),
      );

  void _changeKind(TransactionKind next) {
    setState(() {
      _kind = next;
      _confirmedBalance = null;
      _amountError = null;
      _category = next == TransactionKind.expense
          ? TransactionCategory.coffee
          : TransactionCategory.salary;
    });
  }

  Future<void> _pickDate() async {
    final data = ref.read(homePreviewProvider);
    final selected = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? data.referenceDate,
      firstDate: DateTime(data.referenceDate.year - 5),
      lastDate: data.referenceDate,
      locale: Localizations.localeOf(context),
    );
    if (selected != null && mounted) setState(() => _selectedDate = selected);
  }

  Future<void> _save([TransactionPreview? pending]) async {
    if (_saving) return;
    final l10n = AppLocalizations.of(context);
    final controller = ref.read(homePreviewProvider.notifier);
    if (pending != null) {
      setState(() => _saving = true);
      try {
        await controller.retryUnconfirmed();
        if (mounted) Navigator.of(context).pop(pending.kind);
      } on Exception {
        if (mounted) {
          setState(() {
            _saving = false;
            _retryFailed = true;
          });
        }
      }
      return;
    }
    final now = DateTime.now();
    controller.syncDay(now);
    final amount = _parseAmount(_amountController.text);
    if (!amount.isFinite || amount <= 0 || amount > 999999999.99) {
      setState(() => _amountError = l10n.quickAddInvalidAmount);
      return;
    }
    final data = ref.read(homePreviewProvider);
    final remaining = data.monthlyBalance - amount;
    if (_kind == TransactionKind.expense &&
        remaining < 0 &&
        remaining != _confirmedBalance) {
      setState(() {
        _confirmedBalance = remaining;
        _amountError = l10n.debtNegative(
          CurrencyFormatter.format(
            remaining,
            locale: Localizations.localeOf(context),
            symbol: widget.currencySymbol,
          ),
        );
      });
      return;
    }
    final date = _selectedDate ?? data.referenceDate;
    final time = DateFormat('HH:mm', 'en').format(now);
    setState(() => _saving = true);
    try {
      await controller.addTransaction(
        amount: amount,
        category: _category,
        kind: _kind,
        date: date,
        time: time,
        note: _noteController.text,
      );
      if (mounted) Navigator.of(context).pop(_kind);
    } on Exception {
      if (mounted) {
        FocusScope.of(context).unfocus();
        setState(() {
          _saving = false;
          _amountError = l10n.financeWriteFailed;
        });
      }
    }
  }

  void _showCapturePreview() {
    setState(
      () =>
          _captureFeedback = AppLocalizations.of(context)
              .homePreviewOnlyMessage,
    );
  }

  double _parseAmount(String input) {
    var normalized = input.trim().replaceAll(',', '.');
    if (normalized.startsWith('.')) normalized = '0$normalized';
    return double.tryParse(normalized) ?? 0;
  }

  bool _isToday(DateTime value, DateTime reference) =>
      value.year == reference.year &&
      value.month == reference.month &&
      value.day == reference.day;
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

class _TransactionTypeSelector extends StatelessWidget {
  const _TransactionTypeSelector({required this.kind, required this.onChanged});

  final TransactionKind kind;
  final ValueChanged<TransactionKind> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.finoColors;
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: colors.subtleBg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _TypeOption(
            label: l10n.quickAddExpense,
            selected: kind == TransactionKind.expense,
            color: colors.textPrimary,
            onTap: () => onChanged(TransactionKind.expense),
          ),
          _TypeOption(
            label: l10n.quickAddIncome,
            selected: kind == TransactionKind.income,
            color: colors.safe,
            onTap: () => onChanged(TransactionKind.income),
          ),
        ],
      ),
    );
  }
}

class _TypeOption extends StatelessWidget {
  const _TypeOption({
    required this.label,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.finoColors;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(9),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? colors.cardBg : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: context.finoText.labelMedium?.copyWith(
            color: selected ? color : colors.textSecondary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _CaptureButton extends StatelessWidget {
  const _CaptureButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.finoColors;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
        decoration: BoxDecoration(
          color: colors.subtleBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: colors.cardBorder),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 13, color: colors.textSecondary),
            const SizedBox(width: 4),
            Text(
              label,
              style: context.finoText.labelSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 3),
            Icon(
              LucideIcons.lockKeyhole,
              size: 10,
              color: colors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}

class _PillButton extends StatelessWidget {
  const _PillButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.selected = false,
  });

  final String label;
  final VoidCallback onTap;
  final IconData? icon;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final colors = context.finoColors;
    final color = selected ? colors.safe : colors.textPrimary;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? colors.safeBg : colors.cardBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? colors.safe : colors.cardBorder,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 13, color: color),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: context.finoText.labelSmall?.copyWith(
                color: color,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ImpactMessage extends StatelessWidget {
  const _ImpactMessage({
    required this.text,
    required this.color,
    required this.background,
    this.trailing,
    this.icon,
  });

  final String text;
  final String? trailing;
  final IconData? icon;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      children: [
        if (icon != null) ...[
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 7),
        ],
        Expanded(
          child: Text(
            text,
            style: context.finoText.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        if (trailing != null) ...[
          const SizedBox(width: 8),
          Text(
            trailing!,
            style: context.finoText.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ],
    ),
  );
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    required this.category,
    required this.selected,
    required this.onTap,
  });

  final TransactionCategory category;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.finoColors;
    final accent = transactionCategoryColor(context, category);
    return Material(
      color: selected
          ? Color.alphaBlend(accent.withValues(alpha: 0.12), colors.cardBg)
          : colors.subtleBg,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? accent : Colors.transparent,
              width: 1.5,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(category.icon, size: 16, color: accent),
              const SizedBox(height: 4),
              Flexible(
                child: Text(
                  transactionCategoryLabel(l10n, category),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.finoText.labelSmall?.copyWith(
                    color: colors.textPrimary,
                    fontSize: 10,
                    height: 1.15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
