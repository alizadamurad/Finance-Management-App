import 'package:uuid/uuid.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:finmanage/core/theme/fino_theme.dart';
import 'package:finmanage/features/finance/presentation/finance_components.dart';
import 'package:finmanage/features/home/providers/home_preview_provider.dart';
import 'package:finmanage/l10n/app_localizations.dart';

import '../data/debt.dart';

import 'package:finmanage/features/home/data/home_preview_data.dart';

void editDebt(BuildContext context, bool credit, String symbol, [Debt? debt]) {
  final l = AppLocalizations.of(context);
  financeSheet<void>(
    context,
    debt != null
        ? l.debtEdit
        : credit
        ? l.newCredit
        : l.newDebt,
    (_) => _DebtForm(credit: credit, symbol: symbol, debt: debt),
  );
}

void payDebt(BuildContext context, Debt debt, String symbol) {
  final l = AppLocalizations.of(context);
  financeSheet<void>(
    context,
    debt.receivable ? l.creditPay : l.debtPay,
    (_) => _DebtForm(
      credit: debt.receivable,
      symbol: symbol,
      debt: debt,
      payment: true,
    ),
  );
}

Future<void> showDebt(
  BuildContext context,
  WidgetRef ref,
  Debt debt,
  String symbol,
) async {
  final l = AppLocalizations.of(context);
  final List<TransactionPreview> history;
  try {
    history = await ref
        .read(homePreviewProvider.notifier)
        .transferHistory(debt.id, TransactionCategory.debt);
  } on Exception {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(l.financeLoadFailed)));
    return;
  }
  if (!context.mounted) return;
  final initial =
      debt.paid - history.fold<double>(0, (sum, t) => sum + t.amount);
  String money(double n) => cashLabel(context, n, symbol);
  financeSheet<void>(
    context,
    debt.title,
    (ctx) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        FinancePanel(
          inset: true,
          children: [
            Text(
              '${l.debtRemaining} · ${shortDate(ctx, debt.due)}',
              style: ctx.finoText.labelSmall,
            ),
            Text(money(debt.remaining), style: ctx.finoText.headlineSmall),
          ],
        ),
        Text(l.debtHistory, style: ctx.finoText.titleSmall),
        for (final t in history)
          FinanceRow(shortDate(ctx, t.date), money(t.amount)),
        if (initial > .005) FinanceRow(l.debtBefore, money(initial)),
        if (debt.paid == 0) Text(l.debtNoPayment),
        if (debt.remaining > 0)
          FilledButton(
            onPressed: () {
              Navigator.pop(ctx);
              payDebt(context, debt, symbol);
            },
            child: Text(debt.receivable ? l.creditPay : l.debtPay),
          ),
        TextButton.icon(
          onPressed: () {
            Navigator.pop(ctx);
            editDebt(context, debt.receivable, symbol, debt);
          },
          label: Text(l.debtEdit),
          icon: const Icon(LucideIcons.pencil, size: 15),
        ),
      ],
    ),
  );
}

class _DebtForm extends ConsumerStatefulWidget {
  const _DebtForm({
    required this.credit,
    required this.symbol,
    this.debt,
    this.payment = false,
  });
  final bool credit, payment;
  final String symbol;
  final Debt? debt;
  @override
  ConsumerState<_DebtForm> createState() => _DebtFormState();
}

class _DebtFormState extends ConsumerState<_DebtForm> {
  late final name = TextEditingController(text: widget.debt?.title);
  late final total = TextEditingController(
    text: widget.payment ? null : widget.debt?.total.toString(),
  );
  late final paid = TextEditingController(text: widget.debt?.paid.toString());
  DateTime? date;
  String? error;
  double? confirmed;
  bool _busy = false;
  final _requestId = const Uuid().v4();
  @override
  void initState() {
    super.initState();
    date = widget.payment
        ? ref.read(homePreviewProvider).referenceDate
        : widget.debt?.due;
  }

  @override
  void dispose() {
    name.dispose();
    total.dispose();
    paid.dispose();
    super.dispose();
  }

  Future<void> pick() async {
    final today = ref.read(homePreviewProvider).referenceDate;
    final value = await showDatePicker(
      context: context,
      initialDate: date ?? today,
      firstDate: DateTime(1900),
      lastDate: widget.payment ? today : DateTime(today.year + 100),
    );
    if (mounted && value != null) setState(() => date = value);
  }

  Future<void> _submit(Future<bool> Function() write) async {
    if (_busy) return;
    final l = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      final saved = await write();
      if (!mounted) return;
      if (saved) {
        Navigator.pop(context);
      } else {
        setState(() {
          _busy = false;
          error = l.debtPayInvalid;
        });
      }
    } on Exception {
      if (!mounted) return;
      setState(() {
        _busy = false;
        error = l.financeWriteFailed;
      });
    }
  }

  void save() {
    final l = AppLocalizations.of(context);
    final n = parseCash(total.text);
    final controller = ref.read(homePreviewProvider.notifier);
    final d = widget.debt;
    if (widget.payment) {
      if (date == null || n == null || n <= 0 || n > d!.remaining) {
        setState(() => error = l.debtPayInvalid);
        return;
      }
      final balance = ref.read(homePreviewProvider).monthlyBalance;
      if (!widget.credit && n > balance && confirmed != n) {
        setState(() {
          confirmed = n;
          error = l.debtNegative(
            cashLabel(context, balance - n, widget.symbol),
          );
        });
        return;
      }
      _submit(() => controller.payDebt(d.id, n, date!, requestId: _requestId));
    } else {
      final prior = d?.paid ?? (paid.text.isEmpty ? 0.0 : parseCash(paid.text));
      if (name.text.trim().isEmpty ||
          date == null ||
          n == null ||
          n <= 0 ||
          prior == null ||
          prior > n) {
        setState(() => error = l.debtInvalid);
        return;
      }
      _submit(() async {
        await controller.saveDebt(
          Debt(
            id: d?.id ?? _requestId,
            title: name.text.trim(),
            total: n,
            paid: prior,
            due: date!,
            receivable: widget.credit,
          ),
        );
        return true;
      });
    }
  }

  Future<void> remove() async {
    final l = AppLocalizations.of(context);
    if (await confirmFinance(
          context,
          l.debtDelete,
          l.debtKeep,
          l.savingsDelete,
          danger: true,
        ) &&
        mounted) {
      await _submit(() async {
        await ref
            .read(homePreviewProvider.notifier)
            .removeDebt(widget.debt!.id);
        return true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = context.finoColors;
    final d = widget.debt;
    final credit = widget.credit;
    final symbol = widget.symbol;
    return Column(
      spacing: 14,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.payment) ...[
          FinancePanel(
            inset: true,
            children: [
              Text(d!.title),
              FinanceRow(
                l.debtRemaining,
                cashLabel(context, d.remaining, symbol),
              ),
            ],
          ),
          MoneyField(
            label: l.moneyAmount,
            controller: total,
            symbol: symbol,
            onChanged: (_) => setState(() {
              confirmed = null;
              error = null;
            }),
          ),
          TextButton(
            onPressed: () => setState(() {
              total.text = d.remaining.toString();
              confirmed = null;
              error = null;
            }),
            child: Text(l.debtAll),
          ),
        ] else ...[
          TextField(
            controller: name,
            maxLength: 48,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              labelText: l.debtName,
              hintText: l.debtNameHint,
              counterText: '',
            ),
          ),
          Row(
            spacing: 9,
            children: [
              Expanded(
                child: MoneyField(
                  label: l.debtAmount,
                  controller: total,
                  symbol: symbol,
                ),
              ),
              Expanded(
                child: MoneyField(
                  label: credit ? l.debtReceived : l.debtRepaid,
                  controller: paid,
                  symbol: symbol,
                  readOnly: d != null,
                ),
              ),
            ],
          ),
        ],
        InkWell(
          onTap: pick,
          child: InputDecorator(
            decoration: InputDecoration(
              labelText: widget.payment ? l.transactionDateLabel : l.debtDue,
              suffixIcon: const Icon(LucideIcons.calendar, size: 17),
            ),
            child: Text(date == null ? '—' : shortDate(context, date!)),
          ),
        ),
        Text(
          widget.payment
              ? credit
                    ? l.creditHint
                    : l.debtPayHint
              : l.debtHint,
          style: context.finoText.bodySmall?.copyWith(color: c.textSecondary),
        ),
        if (error != null)
          Text(
            error!,
            style: context.finoText.bodySmall?.copyWith(color: c.danger),
          ),
        FilledButton(onPressed: _busy ? null : save, child: Text(l.debtSave)),
        if (!widget.payment && d != null)
          TextButton(
            onPressed: _busy ? null : remove,
            style: TextButton.styleFrom(
              foregroundColor: c.danger,
              backgroundColor: c.dangerBg,
            ),
            child: Text(l.debtRemove),
          ),
      ],
    );
  }
}
