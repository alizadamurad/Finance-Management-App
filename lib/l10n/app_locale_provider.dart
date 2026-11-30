import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

const supportedAppLocales = <Locale>[Locale('en'), Locale('tr')];

final appLocaleProvider = NotifierProvider<AppLocaleController, Locale>(
  AppLocaleController.new,
);

class AppLocaleController extends Notifier<Locale> {
  @override
  Locale build() {
    final platformLanguage =
        WidgetsBinding.instance.platformDispatcher.locale.languageCode;
    return supportedAppLocales.firstWhere(
      (locale) => locale.languageCode == platformLanguage,
      orElse: () => const Locale('tr'),
    );
  }

  void setLocale(Locale locale) {
    final supportedLocale = supportedAppLocales.where(
      (supported) => supported.languageCode == locale.languageCode,
    );

    if (supportedLocale.isEmpty) {
      throw ArgumentError.value(locale, 'locale', 'Unsupported app locale');
    }

    final nextLocale = supportedLocale.first;
    if (state != nextLocale) state = nextLocale;
  }
}
