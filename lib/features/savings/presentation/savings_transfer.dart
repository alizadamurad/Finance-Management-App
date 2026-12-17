import 'package:uuid/uuid.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:finmanage/core/theme/fino_theme.dart';
import 'package:finmanage/features/finance/presentation/finance_components.dart';
import 'package:finmanage/features/home/data/home_preview_data.dart';
import 'package:finmanage/features/home/providers/home_preview_provider.dart';
import 'package:finmanage/features/home/presentation/home_preview_localizations.dart';
import 'package:finmanage/l10n/app_localizations.dart';

Future<void> showSavingsHistory(
  BuildContext context,
  WidgetRef ref,
  SavingsGoalPreview goal,
  String symbol,
) async {
  final l = AppLocalizations.of(context);
  final List<TransactionPreview> list;
  try {
    list = await ref
        .read(homePreviewProvider.notifier)
        .transferHistory(goal.id, TransactionCategory.savings);
  } on Exception {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(l.financeLoadFailed)));
    return;
  }
  if (!context.mounted) return;
  final start = list.fold<double>(
    goal.saved,
    (sum, t) => sum + (t.kind == TransactionKind.income ? t.amount : -t.amount),
  );
  String money(double n) => cashLabel(context, n, symbol);
  financeSheet<void>(
    context,
    savingsGoalLabel(l, goal),
    (_) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        Text(l.goalActivity),
        for (final tx in list)
          FinanceRow(
            tx.kind == TransactionKind.income ? l.goalTaken : l.goalAdded,
            '${tx.kind == TransactionKind.income ? '−' : '+'}${money(tx.amount)}',
            subtitle: shortDate(context, tx.date),
          ),
        FinanceRow(
          l.savingsStartingBalance,
          money(start.abs() < .005 ? 0 : start),
        ),
      ],
    ),
  );
}

Future<void> showSavingsTransfer(
  BuildContext context,
  WidgetRef ref,
  SavingsGoalPreview goal,
  String symbol, {
  required bool withdraw,
}) async {
  final l = AppLocalizations.of(context);
  final label = withdraw ? l.goalWithdraw : l.savingsTransfer;
  final name = savingsGoalLabel(l, goal);
  final balance = ref.read(homePreviewProvider).monthlyBalance;
  final amount = await financeSheet<double>(
    context,
    label,
    (_) => _TransferForm(
      goal: goal,
      balance: balance,
      symbol: symbol,
      withdraw: withdraw,
    ),
  );
  if (amount == null || !context.mounted) return;
  final completed = ref
      .read(homePreviewProvider)
      .savingsGoals
      .any((g) => g.id == goal.id && g.completed);
  final message = withdraw
      ? l.goalTaken
      : completed
      ? l.savingsGoalCompleted
      : l.savingsBudgetAdded(name, cashLabel(context, amount, symbol));
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

class _TransferForm extends ConsumerStatefulWidget {
  const _TransferForm({
    required this.goal,
    required this.balance,
    required this.symbol,
    required this.withdraw,
  });
  final SavingsGoalPreview goal;
  final double balance;
  final String symbol;
  final bool withdraw;
  @override
  ConsumerState<_TransferForm> createState() => _TransferFormState();
}

class _TransferFormState extends ConsumerState<_TransferForm> {
  final input = TextEditingController();
  String? error;
  bool _busy = false;
  final _requestId = const Uuid().v4();

  Future<void> _submit(double amount) async {
    if (_busy) return;
    final l = AppLocalizations.of(context);
    final goal = widget.goal;
    setState(() => _busy = true);
    try {
      final ok = await ref
          .read(homePreviewProvider.notifier)
          .moveSavings(
            id: goal.id,
            amount: amount,
            title: savingsGoalLabel(l, goal),
            withdraw: widget.withdraw,
            requestId: _requestId,
          );
      if (!mounted) return;
      if (ok) {
        Navigator.pop(context, amount);
      } else {
        setState(() {
          error = l.goalError;
          _busy = false;
        });
      }
    } on Exception {
      if (!mounted) return;
      setState(() {
        error = l.financeWriteFailed;
        _busy = false;
      });
    }
  }

  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final g = widget.goal;
    final out = widget.withdraw;
    final amount = parseCash(input.text) ?? 0;
    String money(double n) => cashLabel(context, n, widget.symbol);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 13,
      children: [
        FinancePanel(
          inset: true,
          children: [
            FinanceRow(savingsGoalLabel(l, g), money(g.saved)),
            FinanceRow(l.availableBalance, money(widget.balance)),
          ],
        ),
        MoneyField(
          label: l.moneyAmount,
          controller: input,
          symbol: widget.symbol,
          onChanged: (_) => setState(() => error = null),
        ),
        if (out)
          TextButton(
            onPressed: () => setState(() {
              input.text = g.saved.toString();
              error = null;
            }),
            child: Text(l.goalAll),
          ),
        if (amount > 0)
          FinanceRow(l.goalAfter, money(g.saved + (out ? -amount : amount))),
        Text(
          out ? l.goalOutHint : l.goalMoveHint,
          style: context.finoText.bodySmall,
        ),
        if (error != null)
          Text(error!, style: TextStyle(color: context.finoColors.danger)),
        FilledButton(
          onPressed: _busy ? null : () => _submit(amount),
          child: Text(out ? l.goalWithdraw : l.savingsTransfer),
        ),
      ],
    );
  }
}
