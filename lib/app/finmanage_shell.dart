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
      StatisticsScreen(),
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
            IndexedStack(index: _selectedIndex, children: pages),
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
