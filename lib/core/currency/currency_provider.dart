import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../settings/shared_preferences_provider.dart';
import 'fino_currency.dart';

const _currencyStorageKey = 'finmanage_currency';

class FinoCurrencyController extends Notifier<FinoCurrency> {
  @override
  FinoCurrency build() {
    final storedCode = ref
        .watch(sharedPreferencesProvider)
        .getString(_currencyStorageKey);
    // TL, uygulamanın mevcut varsayılan para birimi olarak korunur.
    return FinoCurrency.fromCode(storedCode);
  }

  Future<void> setCurrency(FinoCurrency currency) async {
    if (state == currency) return;
    state = currency;
    await ref
        .read(sharedPreferencesProvider)
        .setString(_currencyStorageKey, currency.code);
  }
}

final finoCurrencyProvider =
    NotifierProvider<FinoCurrencyController, FinoCurrency>(
      FinoCurrencyController.new,
    );
