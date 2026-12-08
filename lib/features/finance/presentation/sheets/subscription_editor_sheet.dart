import 'package:finmanage/core/presentation/fino_bottom_sheet.dart';
import 'package:finmanage/core/formatting/decimal_amount_input_formatter.dart';
import 'package:finmanage/core/theme/fino_design_tokens.dart';
import 'package:finmanage/core/theme/fino_theme.dart';
import 'package:finmanage/features/transactions/data/subscription_entry.dart';
import 'package:finmanage/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

enum SubscriptionEditorAction { saved, deleted }

class SubscriptionEditorResult {
  const SubscriptionEditorResult(this.action, this.subscription);

  final SubscriptionEditorAction action;
  final SubscriptionEntry subscription;
}

Future<SubscriptionEditorResult?> showSubscriptionEditorSheet(
  BuildContext context, {
  required String currencySymbol,
  SubscriptionEntry? subscription,
}) => showFinoBottomSheet<SubscriptionEditorResult>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  backgroundColor: Colors.transparent,
  builder: (_) => SubscriptionEditorSheet(
    currencySymbol: currencySymbol,
    subscription: subscription,
  ),
);

class SubscriptionEditorSheet extends StatefulWidget {
  const SubscriptionEditorSheet({
    super.key,
    required this.currencySymbol,
    this.subscription,
  });

  final String currencySymbol;
  final SubscriptionEntry? subscription;

  @override
  State<SubscriptionEditorSheet> createState() =>
      _SubscriptionEditorSheetState();
}

class _SubscriptionEditorSheetState extends State<SubscriptionEditorSheet> {
  late final TextEditingController _nameController;
  late final TextEditingController _amountController;
  late final TextEditingController _renewDayController;
  late SubscriptionBillingCycle _cycle;
  late SubscriptionCategory _category;
  String? _error;

  bool get _isEditing => widget.subscription != null;

  @override
  void initState() {
    super.initState();
    final subscription = widget.subscription;
    _nameController = TextEditingController(text: subscription?.name ?? '');
    _amountController = TextEditingController(
      text: subscription == null ? '' : _amountText(subscription.amount),
    );
    _renewDayController = TextEditingController(
      text: (subscription?.renewDay ?? 15).toString(),
    );
    _cycle = subscription?.cycle ?? SubscriptionBillingCycle.monthly;
    _category = subscription?.category ?? SubscriptionCategory.digital;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    _renewDayController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.finoColors;
    final maxHeight = MediaQuery.sizeOf(context).height * 0.9;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: colors.cardBg,
            borderRadius: FinoRadius.top(FinoRadius.sheet),
            border: Border.all(color: colors.cardBorder),
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _isEditing
                            ? widget.subscription!.name
                            : l10n.subscriptionSheetAddTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.finoText.titleMedium?.copyWith(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    IconButton.filledTonal(
                      onPressed: () => Navigator.of(context).pop(),
                      style: IconButton.styleFrom(
                        backgroundColor: colors.subtleBg,
                        foregroundColor: colors.textSecondary,
                        fixedSize: const Size(34, 34),
                        padding: EdgeInsets.zero,
                      ),
                      icon: const Icon(LucideIcons.x, size: 15),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _TextFieldGroup(
                  label: l10n.subscriptionSheetName,
                  child: TextField(
                    controller: _nameController,
                    textCapitalization: TextCapitalization.sentences,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(
                      hintText: l10n.subscriptionSheetNameHint,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _TextFieldGroup(
                        label:
                            '${l10n.subscriptionSheetAmount} (${widget.currencySymbol})',
                        child: TextField(
                          controller: _amountController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          inputFormatters: [DecimalAmountInputFormatter()],
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(hintText: '129'),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _TextFieldGroup(
                        label: l10n.subscriptionSheetRenewDay,
                        child: TextField(
                          controller: _renewDayController,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(hintText: '15'),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _TextFieldGroup(
                        label: l10n.subscriptionSheetCycle,
                        child:
                            DropdownButtonFormField<SubscriptionBillingCycle>(
                              initialValue: _cycle,
                              isExpanded: true,
                              items: SubscriptionBillingCycle.values
                                  .map(
                                    (cycle) => DropdownMenuItem(
                                      value: cycle,
                                      child: Text(_cycleLabel(l10n, cycle)),
                                    ),
                                  )
                                  .toList(growable: false),
                              onChanged: (value) {
                                if (value != null) {
                                  setState(() => _cycle = value);
                                }
                              },
                            ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _TextFieldGroup(
                        label: l10n.subscriptionSheetCategory,
                        child: DropdownButtonFormField<SubscriptionCategory>(
                          initialValue: _category,
                          isExpanded: true,
                          items: SubscriptionCategory.values
                              .map(
                                (category) => DropdownMenuItem(
                                  value: category,
                                  child: Text(_categoryLabel(l10n, category)),
                                ),
                              )
                              .toList(growable: false),
                          onChanged: (value) {
                            if (value != null) {
                              setState(() => _category = value);
                            }
                          },
                        ),
                      ),
                    ),
                  ],
                ),
                if (_error != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    _error!,
                    style: context.finoText.labelSmall?.copyWith(
                      color: colors.danger,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: _save,
                  style: FilledButton.styleFrom(
                    backgroundColor: colors.safe,
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(48),
                    shape: RoundedRectangleBorder(
                      borderRadius: FinoRadius.all(FinoRadius.buttonPrimary),
                    ),
                    textStyle: context.finoText.titleSmall?.copyWith(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  child: Text(
                    _isEditing
                        ? l10n.subscriptionSheetUpdate
                        : l10n.subscriptionSheetSave,
                  ),
                ),
                if (_isEditing) ...[
                  const SizedBox(height: 8),
                  OutlinedButton(
                    onPressed: _delete,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: colors.danger,
                      backgroundColor: colors.dangerBg,
                      side: BorderSide(color: colors.dangerBg),
                      minimumSize: const Size.fromHeight(46),
                      shape: RoundedRectangleBorder(
                        borderRadius: FinoRadius.all(FinoRadius.buttonPrimary),
                      ),
                      textStyle: context.finoText.titleSmall?.copyWith(
                        color: colors.danger,
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    child: Text(l10n.subscriptionSheetDelete),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _save() {
    final l10n = AppLocalizations.of(context);
    final name = _nameController.text.trim();
    final amountText = _amountController.text.trim().replaceAll(',', '.');
    final amount = double.tryParse(amountText);
    final renewDay = int.tryParse(_renewDayController.text.trim());

    if (name.isEmpty) {
      setState(() => _error = l10n.subscriptionSheetInvalidName);
      return;
    }
    if (amount == null || amount <= 0) {
      setState(() => _error = l10n.subscriptionSheetInvalidAmount);
      return;
    }
    if (renewDay == null || renewDay < 1 || renewDay > 31) {
      setState(() => _error = l10n.subscriptionSheetInvalidRenewDay);
      return;
    }

    Navigator.of(context).pop(
      SubscriptionEditorResult(
        SubscriptionEditorAction.saved,
        SubscriptionEntry(
          id: widget.subscription?.id ?? '',
          name: name,
          amount: amount,
          renewDay: renewDay,
          cycle: _cycle,
          category: _category,
          active: widget.subscription?.active ?? true,
        ),
      ),
    );
  }

  void _delete() {
    Navigator.of(context).pop(
      SubscriptionEditorResult(
        SubscriptionEditorAction.deleted,
        widget.subscription!,
      ),
    );
  }

  String _amountText(double amount) {
    return amount == amount.roundToDouble()
        ? amount.toStringAsFixed(0)
        : amount.toString();
  }
}

class _TextFieldGroup extends StatelessWidget {
  const _TextFieldGroup({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.only(left: 2, bottom: 5),
        child: Text(
          label,
          style: context.finoText.labelSmall?.copyWith(
            color: context.finoColors.textSecondary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      child,
    ],
  );
}

String _cycleLabel(AppLocalizations l10n, SubscriptionBillingCycle cycle) =>
    switch (cycle) {
      SubscriptionBillingCycle.monthly => l10n.subscriptionCycleMonthly,
      SubscriptionBillingCycle.yearly => l10n.subscriptionCycleYearly,
      SubscriptionBillingCycle.quarterly => l10n.subscriptionCycleQuarterly,
      SubscriptionBillingCycle.weekly => l10n.subscriptionCycleWeekly,
    };

String _categoryLabel(AppLocalizations l10n, SubscriptionCategory category) =>
    switch (category) {
      SubscriptionCategory.digital => l10n.subscriptionCategoryDigital,
      SubscriptionCategory.ai => l10n.subscriptionCategoryAi,
      SubscriptionCategory.sport => l10n.subscriptionCategorySport,
      SubscriptionCategory.bill => l10n.subscriptionCategoryBill,
      SubscriptionCategory.other => l10n.subscriptionCategoryOther,
    };
