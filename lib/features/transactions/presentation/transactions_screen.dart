import 'package:finmanage/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

class TransactionsScreen extends StatelessWidget {
  const TransactionsScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(AppLocalizations.of(context).navTransactions)),
    body: const SizedBox.expand(),
  );
}
