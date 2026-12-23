import 'dart:async';

import 'package:finmanage/features/home/providers/home_preview_provider.dart';
import 'package:finmanage/core/currency/currency_provider.dart';
import 'package:finmanage/core/currency/currency_symbol_scope.dart';
import 'package:finmanage/features/home/presentation/screens/home_screen.dart';
import 'package:finmanage/features/savings/presentation/screens/savings_screen.dart';
import 'package:finmanage/features/home/presentation/widgets/home_bottom_navigation.dart';
import 'package:finmanage/features/finance/presentation/sheets/quick_add_sheet.dart';
import 'package:finmanage/features/profile/presentation/profile_screen.dart';
import 'package:finmanage/features/statistics/presentation/statistics_screen.dart';
import 'package:finmanage/features/transactions/presentation/transactions_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class FinmanageShell extends ConsumerStatefulWidget {
  const FinmanageShell({
    super.key,
    required this.onSignOut,
    required this.profileName,
    required this.profileEmail,
    this.loadingHome,
  });

  final VoidCallback onSignOut;
  final String profileName;
  final String profileEmail;
  final Widget? loadingHome;

  @override
  ConsumerState<FinmanageShell> createState() => _FinmanageShellState();
}

class _FinmanageShellState extends ConsumerState<FinmanageShell> {
  int _selectedIndex = 0;
  int _subscriptionsNavigationRequest = 0;
  Timer? _midnight;
  Timer? _postings;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _checkDay);
    _scheduleMidnight(DateTime.now());
  }

  void _checkDay() {
    if (!mounted) return;
    final now = DateTime.now();
    if (widget.loadingHome == null) {
      final controller = ref.read(homePreviewProvider.notifier);
      controller.syncDay(now);
      unawaited(controller.refreshIfDue(now));
    }
    _scheduleMidnight(now);
  }

  void _scheduleMidnight(DateTime now) {
    _midnight?.cancel();
    final next = DateTime(now.year, now.month, now.day + 1);
    _midnight = Timer(next.difference(now), _checkDay);
    _postings?.cancel();
    // Let the midnight job commit before fetching any newly posted amounts.
    final utc = now.toUtc();
    var check = DateTime.utc(utc.year, utc.month, utc.day, 20, 0, 30);
    if (!check.isAfter(utc)) check = check.add(const Duration(days: 1));
    _postings = Timer(check.difference(utc), () {
      if (!mounted) return;
      final current = DateTime.now();
      if (widget.loadingHome == null) {
        unawaited(ref.read(homePreviewProvider.notifier).refreshIfDue(current));
      }
      _scheduleMidnight(current);
    });
  }

  @override
  void dispose() {
    _midnight?.cancel();
    _postings?.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currency = ref.watch(finoCurrencyProvider);
    final loading = widget.loadingHome != null;
    final pages = [
      HomeScreen(
        onManageSubscriptionsTap: _openSubscriptions,
        onTransactionsTap: () => _selectTab(1),
      ),
      TransactionsScreen(
        subscriptionsNavigationRequest: _subscriptionsNavigationRequest,
      ),
      const StatisticsScreen(),
      ProfileScreen(
        onOpenSavingsTap: _openSavings,
        onManageSubscriptionsTap: _openSubscriptions,
        onSignOut: widget.onSignOut,
        initialName: widget.profileName,
        initialEmail: widget.profileEmail,
      ),
    ];

    return Scaffold(
      body: CurrencySymbolScope(
        symbol: currency.symbol,
        child:
            widget.loadingHome ??
            IndexedStack(
              index: _selectedIndex,
              children: [
                for (final (index, page) in pages.indexed)
                  _TabSlot(active: index == _selectedIndex, page: page),
              ],
            ),
      ),
      bottomNavigationBar: IgnorePointer(
        ignoring: loading,
        child: HomeBottomNavigation(
          selectedIndex: _selectedIndex,
          onHomeTap: () => _selectTab(0),
          onTransactionsTap: () => _selectTab(1),
          onQuickAddTap: () =>
              showQuickAddSheet(context, ref, currencySymbol: currency.symbol),
          onStatisticsTap: () => _selectTab(2),
          onProfileTap: () => _selectTab(3),
        ),
      ),
    );
  }

  void _selectTab(int index) {
    if (_selectedIndex == index) return;
    setState(() => _selectedIndex = index);
  }

  void _openSubscriptions() {
    setState(() {
      _selectedIndex = 1;
      _subscriptionsNavigationRequest++;
    });
  }

  void _openSavings() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SavingsScreen(
          onBack: () => Navigator.of(context).pop(),
          currencySymbol: ref.read(finoCurrencyProvider).symbol,
        ),
      ),
    );
  }
}

/// Mount a tab on first use and keep its state without rebuilding it on
/// unrelated tab switches. TickerMode also pauses Riverpod's watch listeners.
class _TabSlot extends StatefulWidget {
  const _TabSlot({required this.active, required this.page});

  final bool active;
  final Widget page;

  @override
  State<_TabSlot> createState() => _TabSlotState();
}

class _TabSlotState extends State<_TabSlot> {
  late Widget _page = widget.active ? widget.page : const SizedBox.shrink();

  @override
  void didUpdateWidget(_TabSlot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active) _page = widget.page;
  }

  @override
  Widget build(BuildContext context) =>
      TickerMode(enabled: widget.active, child: _page);
}
