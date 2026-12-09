import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme/fino_theme.dart';
import '../core/theme/theme_provider.dart';
import 'finmanage_entry_flow.dart';
import '../l10n/app_locale_provider.dart';
import '../l10n/app_localizations.dart';

class FinmanageApp extends ConsumerWidget {
  const FinmanageApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(appLocaleProvider);
    final theme = ref.watch(finoThemeProvider);

    return MaterialApp(
      title: 'Finmanage',
      debugShowCheckedModeBanner: false,
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: FinoTheme.build(theme),
      home: const FinmanageEntryFlow(),
    );
  }
}
