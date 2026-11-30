import 'package:finmanage/core/currency/currency_provider.dart';
import 'package:finmanage/core/currency/currency_symbol_scope.dart';
import 'package:finmanage/features/home/presentation/screens/home_screen.dart';
import 'package:finmanage/features/home/presentation/widgets/home_bottom_navigation.dart';
import 'package:finmanage/features/profile/presentation/profile_screen.dart';
import 'package:finmanage/features/statistics/presentation/statistics_screen.dart';
import 'package:finmanage/features/transactions/presentation/transactions_screen.dart';
import 'package:finmanage/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class FinmanageShell extends ConsumerStatefulWidget {
  const FinmanageShell({super.key});

  @override
  ConsumerState<FinmanageShell> createState() => _FinmanageShellState();
}

class _FinmanageShellState extends ConsumerState<FinmanageShell> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final currency = ref.watch(finoCurrencyProvider);
    final l10n = AppLocalizations.of(context);
    final pages = const [
      HomeScreen(),
      TransactionsScreen(),
      StatisticsScreen(),
      ProfileScreen(),
    ];

    return Scaffold(
      body: CurrencySymbolScope(
        symbol: currency.symbol,
        child: IndexedStack(index: _selectedIndex, children: pages),
      ),
      bottomNavigationBar: HomeBottomNavigation(
        selectedIndex: _selectedIndex,
        onHomeTap: () => _selectTab(0),
        onTransactionsTap: () => _selectTab(1),
        onQuickAddTap: () {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(content: Text(l10n.homePreviewOnlyMessage)),
            );
        },
        onStatisticsTap: () => _selectTab(2),
        onProfileTap: () => _selectTab(3),
      ),
    );
  }

  void _selectTab(int index) {
    setState(() => _selectedIndex = index);
  }
}
