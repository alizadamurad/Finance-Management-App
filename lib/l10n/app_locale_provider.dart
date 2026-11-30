import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/settings/shared_preferences_provider.dart';

const supportedAppLocales = <Locale>[Locale('en'), Locale('tr')];
const _localeStorageKey = 'finmanage_locale';

final appLocaleProvider = NotifierProvider<AppLocaleController, Locale>(
  AppLocaleController.new,
);

class AppLocaleController extends Notifier<Locale> {
  @override
  Locale build() {
    final savedLanguage = ref
        .watch(sharedPreferencesProvider)
        .getString(_localeStorageKey);
    if (savedLanguage != null) {
      return supportedAppLocales.firstWhere(
        (locale) => locale.languageCode == savedLanguage,
        orElse: () => const Locale('tr'),
      );
    }

    final platformLanguage =
        WidgetsBinding.instance.platformDispatcher.locale.languageCode;
    return supportedAppLocales.firstWhere(
      (locale) => locale.languageCode == platformLanguage,
      orElse: () => const Locale('tr'),
    );
  }

  Future<void> setLocale(Locale locale) async {
    final supportedLocale = supportedAppLocales.where(
      (supported) => supported.languageCode == locale.languageCode,
    );

    if (supportedLocale.isEmpty) {
      throw ArgumentError.value(locale, 'locale', 'Unsupported app locale');
    }

    final nextLocale = supportedLocale.first;
    if (state == nextLocale) return;
    state = nextLocale;
    await ref
        .read(sharedPreferencesProvider)
        .setString(_localeStorageKey, nextLocale.languageCode);
  }
}
