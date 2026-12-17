import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:finmanage/core/theme/fino_theme.dart';
import 'package:finmanage/features/finance/presentation/finance_components.dart';
import 'package:finmanage/features/home/providers/home_preview_provider.dart';
import 'package:finmanage/l10n/app_localizations.dart';

import '../data/debt.dart';

import 'package:finmanage/core/currency/currency_provider.dart';

import 'debt_sheets.dart';

void openDebts(BuildContext context) =>
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const DebtsScreen()));

class DebtShortcut extends ConsumerWidget {
  const DebtShortcut({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final list = ref.watch(homePreviewProvider).debtList();
    final next = list.where((d) => !d.isSettled).firstOrNull;
    final symbol = ref.watch(finoCurrencyProvider).symbol;
    return FinancePanel(
      onTap: () => openDebts(context),
      children: [
        FinanceRow(
          l.debtTitle,
          cashLabel(context, list.outstanding, symbol),
          icon: LucideIcons.receipt,
          color: context.finoColors.warn,
          action: true,
          subtitle: next == null
              ? l.debtTrack
              : '${l.debtNext} · ${shortDate(context, next.due)}',
        ),
      ],
    );
  }
}

class DebtsScreen extends ConsumerStatefulWidget {
  const DebtsScreen({super.key});
  @override
  ConsumerState<DebtsScreen> createState() => _DebtsScreenState();
}

class _DebtsScreenState extends ConsumerState<DebtsScreen> {
  bool credit = false;
  @override
  Widget build(BuildContext context) {
    final c = context.finoColors;
    final l = AppLocalizations.of(context);
    final home = ref.watch(homePreviewProvider);
    final list = home.debtList(receivable: credit);
    final open = list.where((d) => !d.isSettled).toList();
    final settled = list.where((d) => d.isSettled).toList();
    final next = open.firstOrNull;
    final symbol = ref.watch(finoCurrencyProvider).symbol;
    final today = DateUtils.dateOnly(home.referenceDate);
    void create() => editDebt(context, credit, symbol);
    void detail(Debt d) => showDebt(context, ref, d, symbol);
    return Scaffold(
      backgroundColor: c.bg,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 26),
          children: [
            Row(
              spacing: 10,
              children: [
                BackButton(
                  style: IconButton.styleFrom(
                    backgroundColor: c.cardBg,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(color: c.cardBorder),
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    l.debtTitle,
                    style: context.finoText.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                FilledButton.icon(
                  onPressed: create,
                  icon: const Icon(LucideIcons.plus, size: 15),
                  label: Text(l.transactionsAdd),
                  style: FilledButton.styleFrom(
                    backgroundColor: c.safe,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            FinanceTabs(
              labels: [l.debtTab, l.creditTab],
              second: credit,
              onChange: (value) => setState(() => credit = value),
            ),
            const SizedBox(height: 12),
            _DebtHero(
              list: list,
              openCount: open.length,
              symbol: symbol,
              credit: credit,
            ),
            if (next != null) ...[
              const SizedBox(height: 12),
              FinancePanel(
                onTap: () => detail(next),
                children: [
                  Row(
                    spacing: 10,
                    children: [
                      Icon(LucideIcons.calendar, color: c.safe, size: 19),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${next.due.isBefore(today) ? l.debtLate : l.debtNext} · ${shortDate(context, next.due)}',
                              style: context.finoText.labelSmall?.copyWith(
                                color: c.textSecondary,
                              ),
                            ),
                            Text(
                              next.title,
                              style: context.finoText.labelLarge,
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right, size: 18),
                    ],
                  ),
                ],
              ),
            ],
            if (list.isEmpty) ...[
              const SizedBox(height: 12),
              FinancePanel(
                children: [
                  Icon(LucideIcons.receipt, size: 22, color: c.safe),
                  Text(
                    l.debtEmpty,
                    textAlign: TextAlign.center,
                    style: context.finoText.titleSmall,
                  ),
                  Text(
                    l.debtEmptyHint,
                    textAlign: TextAlign.center,
                    style: context.finoText.bodySmall,
                  ),
                  TextButton(
                    onPressed: create,
                    style: TextButton.styleFrom(
                      backgroundColor: c.safeBg,
                      foregroundColor: c.safe,
                    ),
                    child: Text(l.debtFirst),
                  ),
                ],
              ),
            ],
            for (final d in open) ...[
              const SizedBox(height: 12),
              _DebtCard(
                debt: d,
                today: today,
                symbol: symbol,
                onTap: () => detail(d),
              ),
            ],
            if (settled.isNotEmpty) ...[
              const SizedBox(height: 22),
              Semantics(
                header: true,
                child: Text(
                  credit ? l.collectedReceivables : l.paidOffDebts,
                  style: context.finoText.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              for (final d in settled) ...[
                const SizedBox(height: 10),
                FinancePanel(
                  onTap: () => detail(d),
                  children: [
                    FinanceRow(
                      d.title,
                      cashLabel(context, d.total, symbol),
                      icon: LucideIcons.check,
                      color: c.safe,
                      subtitle: l.debtClosed,
                      action: true,
                    ),
                  ],
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

class _DebtHero extends StatelessWidget {
  const _DebtHero({
    required this.list,
    required this.openCount,
    required this.symbol,
    required this.credit,
  });
  final List<Debt> list;
  final int openCount;
  final String symbol;
  final bool credit;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    String money(double n) => cashLabel(context, n, symbol);
    const white = TextStyle(
      color: Colors.white,
      fontSize: 15,
      fontWeight: FontWeight.w800,
    );
    const hint = TextStyle(
      color: Color(0xFFDBE4FF),
      fontWeight: FontWeight.w600,
      fontSize: 11,
    );
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF141E38), Color(0xFF342961)],
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1818254D),
            blurRadius: 22,
            offset: Offset(0, 9),
          ),
        ],
      ),
      child: Container(
        padding: const EdgeInsets.all(19),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: const RadialGradient(
            center: Alignment(.86, -1),
            radius: 1.1,
            colors: [Color(0xAA387C99), Colors.transparent],
          ),
        ),
        child: Column(
          children: [
            Row(
              spacing: 14,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 4,
                    children: [
                      Text(
                        credit ? l.creditOutstanding : l.debtOutstanding,
                        style: hint,
                      ),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          money(list.outstanding),
                          style: white.copyWith(
                            fontSize: 28,
                            letterSpacing: -.7,
                          ),
                        ),
                      ),
                      Text(l.debtOpen(openCount), style: hint),
                    ],
                  ),
                ),
                SizedBox.square(
                  dimension: 83,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Positioned.fill(
                        child: Padding(
                          padding: const EdgeInsets.all(4),
                          child: CircularProgressIndicator(
                            value: list.progress,
                            strokeWidth: 7,
                            color: const Color(0xFF6EE7B7),
                            backgroundColor: Colors.white24,
                          ),
                        ),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            percentLabel(context, list.progress),
                            style: white,
                          ),
                          Text(credit ? l.creditPaid : l.debtPaid, style: hint),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: 29, color: Colors.white24),
            Row(
              children: [
                for (final (title, value) in [
                  (l.debtTotal, list.amount),
                  (credit ? l.creditRepaid : l.debtRepaid, list.repaid),
                ])
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: hint),
                        FittedBox(child: Text(money(value), style: white)),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DebtCard extends StatelessWidget {
  const _DebtCard({
    required this.debt,
    required this.today,
    required this.symbol,
    required this.onTap,
  });
  final Debt debt;
  final DateTime today;
  final String symbol;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final d = debt;
    final c = context.finoColors;
    final l = AppLocalizations.of(context);
    final credit = d.receivable;
    final late = d.due.isBefore(today);
    final tint = late ? c.danger : c.warn;
    String money(double n) => cashLabel(context, n, symbol);
    return FinancePanel(
      onTap: onTap,
      children: [
        Row(
          spacing: 8,
          children: [
            Expanded(
              child: FinanceRow(
                d.title,
                '',
                icon: credit ? LucideIcons.trendingUp : LucideIcons.banknote,
                subtitle: shortDate(context, d.due),
                color: credit ? c.safe : c.ai,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
              decoration: BoxDecoration(
                color: tint.withValues(alpha: .12),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                late ? l.debtOverdue : percentLabel(context, d.progress),
                style: context.finoText.labelSmall?.copyWith(
                  color: tint,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            Icon(Icons.chevron_right, color: c.textSecondary, size: 16),
          ],
        ),
        LinearProgressIndicator(
          value: d.progress,
          minHeight: 7,
          borderRadius: BorderRadius.circular(8),
          color: credit ? c.safe : c.ai,
          backgroundColor: c.subtleBg,
        ),
        Row(
          spacing: 8,
          children: [
            for (final (i, pair) in [
              (l.debtRemaining, money(d.remaining)),
              (
                credit ? l.creditProgress : l.debtProgress,
                '${money(d.paid)} / ${money(d.total)}',
              ),
            ].indexed)
              Expanded(
                flex: i == 0 ? 2 : 3,
                child: Column(
                  crossAxisAlignment: i == 0
                      ? CrossAxisAlignment.start
                      : CrossAxisAlignment.end,
                  children: [
                    Text(
                      pair.$1,
                      style: context.finoText.labelSmall?.copyWith(
                        color: c.textSecondary,
                      ),
                    ),
                    FittedBox(
                      child: Text(
                        pair.$2,
                        style: context.finoText.labelLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
        TextButton.icon(
          onPressed: () => payDebt(context, d, symbol),
          style: TextButton.styleFrom(
            backgroundColor: c.safeBg,
            foregroundColor: c.safe,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          label: Text(credit ? l.creditPay : l.debtPay),
          icon: const Icon(LucideIcons.plus, size: 15),
        ),
      ],
    );
  }
}
