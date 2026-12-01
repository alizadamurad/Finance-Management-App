import 'package:finmanage/core/currency/currency_symbol_scope.dart';
import 'package:finmanage/core/formatting/currency_formatter.dart';
import 'package:finmanage/core/theme/fino_colors.dart';
import 'package:finmanage/core/theme/fino_design_tokens.dart';
import 'package:finmanage/core/theme/fino_theme.dart';
import 'package:finmanage/features/finance/presentation/sheets/transaction_detail_sheet.dart';
import 'package:finmanage/features/home/data/home_preview_data.dart';
import 'package:finmanage/features/home/presentation/home_preview_localizations.dart';
import 'package:finmanage/features/home/providers/home_preview_provider.dart';
import 'package:finmanage/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

enum _TransactionsTab { expenses, subscriptions }

class TransactionsScreen extends ConsumerStatefulWidget {
  const TransactionsScreen({super.key});

  @override
  ConsumerState<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends ConsumerState<TransactionsScreen> {
  static const _pageSize = 10;
  final _scrollController = ScrollController();
  _TransactionsTab _tab = _TransactionsTab.expenses;
  TransactionCategory? _category;
  String _search = '';
  var _visibleCount = _pageSize;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_loadNextPageWhenNearEnd);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_loadNextPageWhenNearEnd)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.finoColors;
    final data = ref.watch(homePreviewProvider);
    final currencySymbol = CurrencySymbolScope.of(context);
    final transactions = _filteredTransactions(data.transactions, l10n);

    return Scaffold(
      backgroundColor: colors.bg,
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          controller: _scrollController,
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              sliver: SliverList.list(
                children: [
                  _PageHeading(
                    title: l10n.navTransactions,
                    action: _tab == _TransactionsTab.subscriptions
                        ? _AddSubscriptionButton(
                            onPressed: () => _showAddPreview(context, l10n),
                          )
                        : null,
                  ),
                  const SizedBox(height: 14),
                  _TransactionsTabSelector(
                    selected: _tab,
                    expensesLabel: l10n.transactionsExpenses,
                    subscriptionsLabel: l10n.transactionsSubscriptions,
                    onChanged: (tab) => setState(() => _tab = tab),
                  ),
                  const SizedBox(height: 14),
                  if (_tab == _TransactionsTab.expenses) ...[
                    _TransactionSearchField(
                      hint: l10n.transactionsSearchHint,
                      onChanged: (value) => setState(() {
                        _search = value;
                        _visibleCount = _pageSize;
                      }),
                    ),
                    const SizedBox(height: 10),
                    _CategoryFilters(
                      selected: _category,
                      onSelected: (category) => setState(() {
                        _category = category;
                        _visibleCount = _pageSize;
                      }),
                    ),
                    const SizedBox(height: 12),
                    if (transactions.isEmpty)
                      _EmptyTransactionsCard(
                        message: l10n.transactionsNoResults,
                      )
                    else
                      _GroupedTransactions(
                        transactions: transactions.take(_visibleCount).toList(),
                        referenceDate: data.referenceDate,
                        currencySymbol: currencySymbol,
                        onTransactionTap: (transaction) =>
                            showTransactionDetailSheet(
                              context,
                              ref,
                              transaction,
                              currencySymbol: currencySymbol,
                            ),
                      ),
                    if (transactions.length > _visibleCount)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        child: Center(
                          child: SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        ),
                      ),
                  ] else
                    _SubscriptionsPreview(currencySymbol: currencySymbol),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<TransactionPreview> _filteredTransactions(
    List<TransactionPreview> source,
    AppLocalizations l10n,
  ) {
    final query = _search.trim().toLowerCase();
    final filtered = source.where((transaction) {
      final matchesCategory =
          _category == null || transaction.category == _category;
      final categoryLabel = transactionCategoryLabel(
        l10n,
        transaction.category,
      ).toLowerCase();
      final title = transactionTitleLabel(
        l10n,
        transaction.title,
        transaction.category,
        transaction.customTitle,
      ).toLowerCase();
      final matchesQuery =
          query.isEmpty ||
          title.contains(query) ||
          categoryLabel.contains(query) ||
          (transaction.note?.toLowerCase().contains(query) ?? false);
      return matchesCategory && matchesQuery;
    }).toList();
    filtered.sort((a, b) {
      final dateOrder = b.date.compareTo(a.date);
      return dateOrder != 0 ? dateOrder : b.time.compareTo(a.time);
    });
    return filtered;
  }

  void _loadNextPageWhenNearEnd() {
    if (!_scrollController.hasClients ||
        _scrollController.position.extentAfter > 280) {
      return;
    }
    final data = ref.read(homePreviewProvider);
    final count = _filteredTransactions(
      data.transactions,
      AppLocalizations.of(context),
    ).length;
    if (_visibleCount >= count) return;
    setState(() => _visibleCount = (_visibleCount + _pageSize).clamp(0, count));
  }

  void _showAddPreview(BuildContext context, AppLocalizations l10n) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.transactionsPreviewAdd)));
  }
}

class _PageHeading extends StatelessWidget {
  const _PageHeading({required this.title, this.action});

  final String title;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(
          title,
          style: context.finoText.titleLarge?.copyWith(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.4,
          ),
        ),
      ),
      ?action,
    ],
  );
}

class _AddSubscriptionButton extends StatelessWidget {
  const _AddSubscriptionButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.finoColors;
    return FilledButton.icon(
      onPressed: onPressed,
      icon: const Icon(LucideIcons.plus, size: 14),
      label: Text(AppLocalizations.of(context).transactionsAdd),
      style: FilledButton.styleFrom(
        backgroundColor: colors.safe,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        textStyle: context.finoText.labelMedium?.copyWith(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}

class _TransactionsTabSelector extends StatelessWidget {
  const _TransactionsTabSelector({
    required this.selected,
    required this.expensesLabel,
    required this.subscriptionsLabel,
    required this.onChanged,
  });

  final _TransactionsTab selected;
  final String expensesLabel;
  final String subscriptionsLabel;
  final ValueChanged<_TransactionsTab> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.finoColors;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: colors.subtleBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.cardBorder),
      ),
      child: Row(
        children: [
          _TabOption(
            label: expensesLabel,
            selected: selected == _TransactionsTab.expenses,
            onTap: () => onChanged(_TransactionsTab.expenses),
          ),
          _TabOption(
            label: subscriptionsLabel,
            selected: selected == _TransactionsTab.subscriptions,
            onTap: () => onChanged(_TransactionsTab.subscriptions),
          ),
        ],
      ),
    );
  }
}

class _TabOption extends StatelessWidget {
  const _TabOption({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.finoColors;
    return Expanded(
      child: Material(
        color: selected ? colors.cardBg : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 9),
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: context.finoText.labelMedium?.copyWith(
                color: selected ? colors.textPrimary : colors.textSecondary,
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TransactionSearchField extends StatelessWidget {
  const _TransactionSearchField({required this.hint, required this.onChanged});

  final String hint;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.finoColors;
    return SizedBox(
      height: 44,
      child: TextField(
        onChanged: onChanged,
        style: context.finoText.bodyMedium,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: context.finoText.bodySmall?.copyWith(
            color: colors.textSecondary,
          ),
          prefixIcon: Icon(
            LucideIcons.search,
            size: 16,
            color: colors.textSecondary,
          ),
          prefixIconConstraints: const BoxConstraints(minWidth: 38),
          contentPadding: const EdgeInsets.symmetric(vertical: 10),
          filled: true,
          fillColor: colors.cardBg,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(FinoRadius.input),
            borderSide: BorderSide(color: colors.cardBorder),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(FinoRadius.input),
            borderSide: BorderSide(color: colors.cardBorder),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(FinoRadius.input),
            borderSide: BorderSide(color: colors.safe),
          ),
        ),
      ),
    );
  }
}

class _CategoryFilters extends StatelessWidget {
  const _CategoryFilters({required this.selected, required this.onSelected});

  final TransactionCategory? selected;
  final ValueChanged<TransactionCategory?> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final categories = <(TransactionCategory?, String)>[
      (null, l10n.transactionsFilterAll),
      (TransactionCategory.market, l10n.homeCategoryMarket),
      (TransactionCategory.dining, l10n.homeCategoryDining),
      (TransactionCategory.coffee, l10n.homeCategoryCoffee),
      (TransactionCategory.transport, l10n.homeCategoryTransport),
      (TransactionCategory.shopping, l10n.quickAddCategoryShopping),
      (TransactionCategory.bills, l10n.quickAddCategoryBills),
      (TransactionCategory.salary, l10n.homeIncome),
    ];
    return SizedBox(
      height: 32,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        separatorBuilder: (context, index) => const SizedBox(width: 6),
        itemBuilder: (context, index) {
          final item = categories[index];
          final active = selected == item.$1;
          final colors = context.finoColors;
          return Material(
            color: active ? colors.safeBg : colors.subtleBg,
            borderRadius: BorderRadius.circular(FinoRadius.pill),
            child: InkWell(
              onTap: () => onSelected(item.$1),
              borderRadius: BorderRadius.circular(FinoRadius.pill),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(FinoRadius.pill),
                  border: Border.all(
                    color: active
                        ? colors.safe.withValues(alpha: 0.22)
                        : colors.cardBorder,
                  ),
                ),
                child: Text(
                  item.$2,
                  style: context.finoText.labelSmall?.copyWith(
                    color: active ? colors.safe : colors.textSecondary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _GroupedTransactions extends StatelessWidget {
  const _GroupedTransactions({
    required this.transactions,
    required this.referenceDate,
    required this.currencySymbol,
    required this.onTransactionTap,
  });

  final List<TransactionPreview> transactions;
  final DateTime referenceDate;
  final String currencySymbol;
  final ValueChanged<TransactionPreview> onTransactionTap;

  @override
  Widget build(BuildContext context) {
    final groups = <DateTime, List<TransactionPreview>>{};
    for (final transaction in transactions) {
      final date = DateUtils.dateOnly(transaction.date);
      groups.putIfAbsent(date, () => []).add(transaction);
    }
    return Column(
      children: [
        for (final entry in groups.entries) ...[
          _TransactionDateHeading(
            date: entry.key,
            transactions: entry.value,
            referenceDate: referenceDate,
            currencySymbol: currencySymbol,
          ),
          const SizedBox(height: 6),
          _TransactionGroupCard(
            transactions: entry.value,
            referenceDate: referenceDate,
            onTransactionTap: onTransactionTap,
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}

class _TransactionDateHeading extends StatelessWidget {
  const _TransactionDateHeading({
    required this.date,
    required this.transactions,
    required this.referenceDate,
    required this.currencySymbol,
  });

  final DateTime date;
  final List<TransactionPreview> transactions;
  final DateTime referenceDate;
  final String currencySymbol;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final expenseTotal = transactions
        .where((item) => item.kind == TransactionKind.expense)
        .fold<double>(0, (sum, item) => sum + item.amount);
    final dateLabel = transactionDateLabel(
      l10n,
      transactionDate: date,
      referenceDate: referenceDate,
      localeName: locale.toString(),
    );
    final totalLabel = CurrencyFormatter.format(
      expenseTotal,
      locale: locale,
      symbol: currencySymbol,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              dateLabel,
              style: context.finoText.labelMedium?.copyWith(
                color: context.finoColors.textSecondary,
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          if (expenseTotal > 0)
            Text(
              '−$totalLabel',
              style: context.finoText.labelMedium?.copyWith(
                color: context.finoColors.textSecondary,
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
        ],
      ),
    );
  }
}

class _TransactionGroupCard extends StatelessWidget {
  const _TransactionGroupCard({
    required this.transactions,
    required this.referenceDate,
    required this.onTransactionTap,
  });

  final List<TransactionPreview> transactions;
  final DateTime referenceDate;
  final ValueChanged<TransactionPreview> onTransactionTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.finoColors;
    return Material(
      color: colors.cardBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(FinoRadius.card),
        side: BorderSide(color: colors.cardBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var index = 0; index < transactions.length; index++) ...[
            _TransactionRow(
              transaction: transactions[index],
              referenceDate: referenceDate,
              onTap: () => onTransactionTap(transactions[index]),
            ),
            if (index != transactions.length - 1)
              Divider(height: 1, thickness: 1, color: colors.cardBorder),
          ],
        ],
      ),
    );
  }
}

class _TransactionRow extends StatelessWidget {
  const _TransactionRow({
    required this.transaction,
    required this.referenceDate,
    required this.onTap,
  });

  final TransactionPreview transaction;
  final DateTime referenceDate;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.finoColors;
    final locale = Localizations.localeOf(context);
    final currencySymbol = CurrencySymbolScope.of(context);
    final categoryColor = _categoryColor(transaction.category);
    final dateLabel = transactionDateLabel(
      l10n,
      transactionDate: transaction.date,
      referenceDate: referenceDate,
      localeName: locale.toString(),
    );
    final details = l10n.homeTransactionDetails(
      transactionCategoryLabel(l10n, transaction.category),
      dateLabel,
      transaction.time,
    );
    final title = transactionTitleLabel(
      l10n,
      transaction.title,
      transaction.category,
      transaction.customTitle,
    );
    final amount = CurrencyFormatter.format(
      transaction.amount,
      locale: locale,
      symbol: currencySymbol,
    );
    final isIncome = transaction.kind == TransactionKind.income;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: categoryColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                transaction.category.icon,
                size: 18,
                color: categoryColor,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.finoText.bodyMedium?.copyWith(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      if (transaction.note?.isNotEmpty ?? false) ...[
                        const SizedBox(width: 5),
                        Icon(
                          LucideIcons.fileText,
                          size: 11,
                          color: colors.textSecondary,
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    details,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.finoText.labelSmall?.copyWith(
                      color: colors.textSecondary,
                      fontWeight: FontWeight.w500,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '${isIncome ? '+' : '−'}$amount',
              style: context.finoText.titleSmall?.copyWith(
                color: isIncome ? colors.safe : colors.textPrimary,
                fontSize: 13.5,
                fontWeight: FontWeight.w800,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyTransactionsCard extends StatelessWidget {
  const _EmptyTransactionsCard({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(28),
    decoration: BoxDecoration(
      color: context.finoColors.cardBg,
      borderRadius: BorderRadius.circular(FinoRadius.card),
      border: Border.all(color: context.finoColors.cardBorder),
    ),
    child: Text(
      message,
      textAlign: TextAlign.center,
      style: context.finoText.bodySmall?.copyWith(
        color: context.finoColors.textSecondary,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}

class _SubscriptionsPreview extends StatefulWidget {
  const _SubscriptionsPreview({required this.currencySymbol});

  final String currencySymbol;

  static const _subscriptions = <_SubscriptionRowData>[
    _SubscriptionRowData(
      'Netflix',
      229,
      12,
      LucideIcons.tv,
      FinoCategoryColors.subDigital,
    ),
    _SubscriptionRowData(
      'Spotify',
      99,
      29,
      LucideIcons.music2,
      FinoCategoryColors.subDigital,
    ),
    _SubscriptionRowData(
      'ChatGPT Plus',
      680,
      4,
      LucideIcons.brain,
      FinoCategoryColors.subAi,
    ),
    _SubscriptionRowData(
      'Spor Salonu',
      1450,
      1,
      LucideIcons.dumbbell,
      FinoCategoryColors.subSport,
    ),
    _SubscriptionRowData(
      'Ev İnterneti',
      520,
      20,
      LucideIcons.wifi,
      FinoCategoryColors.subBill,
    ),
    _SubscriptionRowData(
      'iCloud+',
      49,
      16,
      LucideIcons.cloud,
      FinoCategoryColors.subAi,
    ),
  ];

  @override
  State<_SubscriptionsPreview> createState() => _SubscriptionsPreviewState();
}

class _SubscriptionsPreviewState extends State<_SubscriptionsPreview> {
  final Set<String> _pausedSubscriptions = {};

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final colors = context.finoColors;
    final activeSubscriptions = _SubscriptionsPreview._subscriptions
        .where((item) => !_pausedSubscriptions.contains(item.name))
        .toList(growable: false);
    final monthlyTotal = activeSubscriptions.fold<double>(
      0,
      (total, item) => total + item.amount,
    );
    final monthlyLabel = CurrencyFormatter.format(
      monthlyTotal,
      locale: locale,
      symbol: widget.currencySymbol,
    );
    final yearlyLabel = CurrencyFormatter.format(
      monthlyTotal * 12,
      locale: locale,
      symbol: widget.currencySymbol,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: colors.cardBg,
            borderRadius: BorderRadius.circular(FinoRadius.card),
            border: Border.all(color: colors.cardBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.transactionsMonthlyLoad,
                      style: context.finoText.labelMedium?.copyWith(
                        color: colors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: colors.aiBg,
                      borderRadius: BorderRadius.circular(FinoRadius.pill),
                    ),
                    child: Text(
                      '${activeSubscriptions.length} ${l10n.transactionsActive}',
                      style: context.finoText.labelSmall?.copyWith(
                        color: colors.ai,
                        fontWeight: FontWeight.w700,
                        fontSize: 10.5,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                '$monthlyLabel${l10n.transactionsPerMonth}',
                style: context.finoText.headlineMedium?.copyWith(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(height: 12),
              Divider(height: 1, color: colors.cardBorder),
              const SizedBox(height: 10),
              Row(
                children: [
                  Text(
                    '${l10n.transactionsYearlyTotal}: ',
                    style: context.finoText.labelSmall?.copyWith(
                      color: colors.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      yearlyLabel,
                      style: context.finoText.labelSmall?.copyWith(
                        color: colors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    '${_pausedSubscriptions.length} ${l10n.transactionsPaused}',
                    style: context.finoText.labelSmall?.copyWith(
                      color: colors.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: colors.cardBg,
            borderRadius: BorderRadius.circular(FinoRadius.card),
            border: Border.all(color: colors.cardBorder),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (
                var index = 0;
                index < _SubscriptionsPreview._subscriptions.length;
                index++
              ) ...[
                _SubscriptionRow(
                  data: _SubscriptionsPreview._subscriptions[index],
                  locale: locale,
                  currencySymbol: widget.currencySymbol,
                  active: !_pausedSubscriptions.contains(
                    _SubscriptionsPreview._subscriptions[index].name,
                  ),
                  onToggle: () {
                    final name =
                        _SubscriptionsPreview._subscriptions[index].name;
                    setState(() {
                      if (!_pausedSubscriptions.add(name)) {
                        _pausedSubscriptions.remove(name);
                      }
                    });
                  },
                ),
                if (index < _SubscriptionsPreview._subscriptions.length - 1)
                  Divider(height: 1, color: colors.cardBorder),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _SubscriptionRowData {
  const _SubscriptionRowData(
    this.name,
    this.amount,
    this.renewDay,
    this.icon,
    this.color,
  );

  final String name;
  final double amount;
  final int renewDay;
  final IconData icon;
  final Color color;
}

class _SubscriptionRow extends StatelessWidget {
  const _SubscriptionRow({
    required this.data,
    required this.locale,
    required this.currencySymbol,
    required this.active,
    required this.onToggle,
  });

  final _SubscriptionRowData data;
  final Locale locale;
  final String currencySymbol;
  final bool active;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final colors = context.finoColors;
    final amount = CurrencyFormatter.format(
      data.amount,
      locale: locale,
      symbol: currencySymbol,
    );
    final dateLabel = DateFormat.MMMd(locale.toString())
        .format(DateTime(2026, 11, data.renewDay.clamp(1, 28)));
    return Opacity(
      opacity: active ? 1 : 0.55,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: data.color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(data.icon, size: 18, color: data.color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    data.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.finoText.bodyMedium?.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${locale.languageCode == 'tr' ? 'Ayın ${data.renewDay}’i' : 'Renews $dateLabel'} · ${locale.languageCode == 'tr' ? 'Aylık' : 'Monthly'} · ${AppLocalizations.of(context).transactionsActive}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.finoText.labelSmall?.copyWith(
                      color: colors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      amount,
                      style: context.finoText.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    Text(
                      locale.languageCode == 'tr' ? '/ay' : '/mo',
                      style: context.finoText.labelSmall?.copyWith(
                        color: colors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 10),
                _SubscriptionToggle(active: active, onTap: onToggle),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SubscriptionToggle extends StatelessWidget {
  const _SubscriptionToggle({required this.active, required this.onTap});

  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.finoColors;
    return Semantics(
      button: true,
      toggled: active,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          width: 34,
          height: 20,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: active ? colors.safe : colors.cardBorder,
            borderRadius: BorderRadius.circular(FinoRadius.pill),
          ),
          child: AnimatedAlign(
            duration: const Duration(milliseconds: 160),
            alignment: active ? Alignment.centerRight : Alignment.centerLeft,
            child: Container(
              width: 14,
              height: 14,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Color _categoryColor(TransactionCategory category) => switch (category) {
  TransactionCategory.coffee => FinoCategoryColors.kahve,
  TransactionCategory.market => FinoCategoryColors.market,
  TransactionCategory.dining => FinoCategoryColors.yemeIcme,
  TransactionCategory.transport => FinoCategoryColors.ulasim,
  TransactionCategory.shopping => FinoCategoryColors.alisveris,
  TransactionCategory.bills => FinoCategoryColors.fatura,
  TransactionCategory.other => FinoCategoryColors.diger,
  TransactionCategory.salary => FinoCategoryColors.income,
  TransactionCategory.savings => FinoCategoryColors.savings,
};
