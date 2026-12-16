import 'package:finmanage/app/finmanage_app.dart';
import 'package:finmanage/core/settings/shared_preferences_provider.dart';
import 'package:finmanage/features/auth/data/auth_repository.dart';
import 'package:finmanage/features/entry/presentation/onboarding_screen.dart';
import 'package:finmanage/l10n/app_localizations_en.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  for (final storageFails in [true, false]) {
    final failure = storageFails ? 'secure storage' : 'session API';
    testWidgets('sign-in and registration remain available if $failure fails', (
      tester,
    ) async {
      const channel = MethodChannel(
        'plugins.it_nomads.com/flutter_secure_storage',
      );
      final messenger = tester.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(channel, (call) async {
        expect(call.method, 'read');
        if (storageFails) throw PlatformException(code: 'storage_error');
        return 'saved-test-token';
      });
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

      var refreshRequests = 0;
      final client = MockClient((request) async {
        expect(request.url.path, '/api/v1/auth/refresh');
        refreshRequests++;
        return http.Response('{"error":"auth_unavailable"}', 503);
      });
      addTearDown(client.close);

      SharedPreferences.setMockInitialValues({'finmanage_locale': 'en'});
      final preferences = await SharedPreferences.getInstance();
      final repository = AuthRepository(
        client,
        Uri.parse('https://example.com'),
      );
      await tester.binding.setSurfaceSize(const Size(450, 1000));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(preferences),
            authRepositoryProvider.overrideWithValue(repository),
          ],
          child: const FinmanageApp(),
        ),
      );
      await tester.pumpAndSettle();

      final l10n = AppLocalizationsEn();
      expect(refreshRequests, storageFails ? 0 : 1);
      expect(find.text(l10n.authRestoreFailed), findsOneWidget);
      expect(find.byType(OnboardingScreen), findsNothing);
      await tester.tap(find.text(l10n.entryProfileRetry));
      await tester.pumpAndSettle();
      expect(refreshRequests, storageFails ? 0 : 2);
      expect(find.byType(OnboardingScreen), findsNothing);

      final signIn = find.widgetWithText(TextButton, l10n.entrySignIn);
      await tester.ensureVisible(signIn);
      await tester.tap(signIn);
      await tester.pumpAndSettle();
      expect(find.text(l10n.entrySignInTitle), findsOneWidget);

      final signUp = find.widgetWithText(TextButton, l10n.entrySignUp);
      await tester.ensureVisible(signUp);
      await tester.tap(signUp);
      await tester.pumpAndSettle();
      expect(find.text(l10n.entrySignUpTitle), findsOneWidget);
    });
  }
}
