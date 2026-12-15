import 'package:finmanage/core/formatting/decimal_amount_input_formatter.dart';
import 'package:finmanage/features/home/providers/home_preview_provider.dart';
import 'package:finmanage/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../finance_components.dart';

Future<void> showBalanceAdjustment(BuildContext context, String symbol) async {
  final l = AppLocalizations.of(context);
  final saved = await financeSheet<bool>(
    context,
    l.financeAdjust,
    (_) => _AdjustmentForm(symbol),
  );
  if (saved == true && context.mounted) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(l.financeSaved)));
  }
}

class _AdjustmentForm extends ConsumerStatefulWidget {
  const _AdjustmentForm(this.symbol);
  final String symbol;

  @override
  ConsumerState<_AdjustmentForm> createState() => _AdjustmentState();
}

class _AdjustmentState extends ConsumerState<_AdjustmentForm> {
  final _id = const Uuid().v4();
  final _field = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l = AppLocalizations.of(context);
    final amount = double.tryParse(_field.text.trim().replaceAll(',', '.'));
    if (amount == null || !amount.isFinite || amount.abs() > 999999999.99) {
      setState(() => _error = l.openingInvalid);
      return;
    }
    final target = (amount * 100).round();
    if (target ==
        (ref.read(homePreviewProvider).accountBalance! * 100).round()) {
      setState(() => _error = l.financeAdjustSame);
      return;
    }
    setState(() => _busy = true);
    try {
      await ref.read(homePreviewProvider.notifier).adjustBalance(_id, target);
      if (mounted) Navigator.of(context).pop(true);
    } on Exception {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = l.financeWriteFailed;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final balance = ref.watch(homePreviewProvider).accountBalance!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Text(
          '${l.balanceTitle} · ${cashLabel(context, balance, widget.symbol)}',
        ),
        TextField(
          controller: _field,
          autofocus: true,
          enabled: !_busy,
          keyboardType: const TextInputType.numberWithOptions(
            signed: true,
            decimal: true,
          ),
          inputFormatters: [DecimalAmountInputFormatter(signed: true)],
          decoration: InputDecoration(
            labelText: l.financeTarget,
            suffixText: widget.symbol,
            errorText: _error,
            errorMaxLines: 3,
          ),
        ),
        Text(l.financeAdjustHint),
        FilledButton(
          onPressed: _busy ? null : _save,
          child: Text(l.financeAdjust),
        ),
      ],
    );
  }
}
