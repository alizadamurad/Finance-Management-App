import 'package:app_links/app_links.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/finmanage_app.dart';
import 'core/settings/shared_preferences_provider.dart';
import 'features/auth/data/auth_links.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final authLinks = supportsAuthLinks
      ? AppLinks().uriLinkStream
      : const Stream<Uri>.empty();
  final preferences = await SharedPreferences.getInstance();
  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(preferences),
        authLinkStreamProvider.overrideWithValue(authLinks),
      ],
      child: const FinmanageApp(),
    ),
  );
}
