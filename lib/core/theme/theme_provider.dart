import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../settings/shared_preferences_provider.dart';
import 'fino_theme_type.dart';

const _themeStorageKey = 'finmanage_theme';

class FinoThemeController extends Notifier<FinoThemeType> {
  @override
  FinoThemeType build() {
    final storedKey = ref
        .watch(sharedPreferencesProvider)
        .getString(_themeStorageKey);
    return FinoThemeType.fromStorageKey(storedKey);
  }

  Future<void> setTheme(FinoThemeType theme) async {
    if (state == theme) return;
    state = theme;
    await ref
        .read(sharedPreferencesProvider)
        .setString(_themeStorageKey, theme.storageKey);
  }
}

final finoThemeProvider = NotifierProvider<FinoThemeController, FinoThemeType>(
  FinoThemeController.new,
);
