import 'dart:async';
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:finmanage/app/finmanage_app.dart';
import 'package:finmanage/app/finmanage_shell.dart';
import 'package:finmanage/core/settings/shared_preferences_provider.dart';
import 'package:finmanage/features/auth/data/auth_links.dart';
import 'package:finmanage/features/auth/data/auth_repository.dart';
import 'package:finmanage/features/auth/data/google_authentication.dart';
import 'package:finmanage/features/auth/providers/auth_session_provider.dart';
import 'package:finmanage/features/entry/presentation/entry_salary_screen.dart';
import 'package:finmanage/features/profile/presentation/profile_edit_sheet.dart';
import 'package:finmanage/features/profile/providers/current_user_provider.dart';
import 'package:finmanage/l10n/app_localizations_en.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _l10n = AppLocalizationsEn();

void main() {
  testWidgets('email confirmation opens sign in without creating a session', (
    tester,
  ) async {
    final client = MockClient(
      (request) async => fail('Unexpected API request: ${request.url.path}'),
    );
    final (container, links) = await _openApp(tester, client);

    links.add(Uri.parse('com.example.finmanage://auth/email-confirmed'));
    await tester.pumpAndSettle();

    expect(find.text(_l10n.entrySignInTitle), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(2));
    expect(container.read(authSessionProvider).value, isNull);
  });

  testWidgets('native Google sign-in saves the session issued by the API', (
    tester,
  ) async {
    final client = MockClient((request) async {
      if (request.url.path == '/api/v1/me') {
        return _profile('google-account', null);
      }
      expect(request.url.path, '/api/v1/auth/google/sign-in');
      expect(jsonDecode(request.body), {
        'idToken': 'google-id-token',
        'accessToken': 'google-access-token',
      });
      return http.Response(
        '{"user":{"id":"google-account","name":"Ada","email":"ada@example.com"},'
        '"accessToken":"access","refreshToken":"refresh"}',
        200,
      );
    });
    final (container, _) = await _openApp(
      tester,
      client,
      authenticateGoogle: () async =>
          (idToken: 'google-id-token', accessToken: 'google-access-token'),
    );
    await _tapGoogleSignIn(tester);
    await tester.pumpAndSettle();
    expect(
      container.read(authSessionProvider).value?.account.id,
      'google-account',
    );
    expect(find.byType(EntrySalaryScreen), findsOneWidget);
  });

  testWidgets(
    'home opens after salary is saved and reloads it at next sign-in',
    (tester) async {
      Map<String, Object?>? savedSalary;
      final pendingSave = Completer<void>();
      final client = MockClient((request) async {
        switch (request.url.path) {
          case '/api/v1/auth/login':
            return http.Response(
              '{"user":{"id":"ada","name":"Ada","email":"ada@example.com"},'
              '"accessToken":"access","refreshToken":"refresh"}',
              200,
            );
          case '/api/v1/me':
            expect(request.method, 'GET');
            expect(request.headers['authorization'], 'Bearer access');
            return _profile('ada', savedSalary);
          case '/api/v1/account/setup':
            expect(request.method, 'POST');
            expect(request.headers['authorization'], 'Bearer access');
            final submitted = jsonDecode(request.body) as Map<String, Object?>;
            expect(submitted.remove('openingBalanceMinor'), 4250);
            expect(submitted.remove('id'), isA<String>());
            expect(submitted['amountMinor'], 123456);
            await pendingSave.future;
            savedSalary = submitted;
            return http.Response(jsonEncode(submitted), 200);
          case '/api/v1/account':
            return http.Response(
              '{"id":"test","balanceMinor":4250,"currencyCode":"AZN"}',
              200,
            );
          case '/api/v1/categories':
            return http.Response('{"categories":[]}', 200);
          case '/api/v1/transactions':
            return http.Response('{"items":[],"nextCursor":null}', 200);
          case '/api/v1/auth/logout':
            return http.Response('', 204);
          default:
            fail('Unexpected API request: ${request.url.path}');
        }
      });
      final (container, _) = await _openApp(
        tester,
        client,
        existingPreferences: {'entry.salarySetup.ada': true},
      );
      final auth = container.read(authSessionProvider.notifier);
      await auth.signIn(email: 'ada@example.com', password: 'test-password');
      await tester.pumpAndSettle();
      expect(find.byType(FinmanageShell), findsNothing);

      final field = find.byKey(const ValueKey('salaryAmount'));
      expect(field, findsOneWidget);
      await tester.enterText(field, '0');
      final continueButton = find.widgetWithText(
        FilledButton,
        _l10n.entrySalaryContinue,
      );
      await tester.ensureVisible(continueButton);
      await tester.tap(continueButton);
      await tester.pumpAndSettle();
      expect(find.text(_l10n.entrySalaryInvalid), findsOneWidget);
      expect(savedSalary, isNull);

      await tester.enterText(field, '1234,56');
      await tester.enterText(
        find.byKey(const ValueKey('openingBalance')),
        '42,50',
      );
      await tester.ensureVisible(continueButton);
      await tester.tap(continueButton);
      await tester.pump();
      expect(find.byType(FinmanageShell), findsNothing);
      pendingSave.complete();
      await tester.pumpAndSettle();
      expect(find.byType(FinmanageShell), findsOneWidget);
      expect(
        container.read(currentUserProvider).value?.salary?.amountMinor,
        123456,
      );

      await auth.signOut();
      await tester.pumpAndSettle();
      await auth.signIn(email: 'ada@example.com', password: 'test-password');
      await tester.pumpAndSettle();
      expect(find.byType(FinmanageShell), findsOneWidget);
      expect(find.byType(EntrySalaryScreen), findsNothing);
      expect(
        container.read(currentUserProvider).value?.salary?.amountMinor,
        123456,
      );
    },
  );

  testWidgets(
    'canceling Google account selection keeps the sign-in form open',
    (tester) async {
      final client = MockClient(
        (request) async => fail('Unexpected API request: ${request.url.path}'),
      );
      final (container, _) = await _openApp(
        tester,
        client,
        authenticateGoogle: () async => null,
      );
      await _tapGoogleSignIn(tester);
      await tester.pumpAndSettle();

      expect(container.read(authSessionProvider).value, isNull);
      expect(find.text(_l10n.entrySignInTitle), findsOneWidget);
      final button = find.widgetWithText(
        OutlinedButton,
        _l10n.entryGoogleSignIn,
      );
      expect(tester.widget<OutlinedButton>(button).onPressed, isNotNull);
    },
  );

  testWidgets(
    'saved profile name updates the profile and greeting after login',
    (tester) async {
      var name = 'Ada Example';
      var writes = 0;
      const jsonHeaders = {'content-type': 'application/json; charset=utf-8'};
      final client = MockClient((request) async {
        switch (request.url.path) {
          case '/api/v1/auth/login':
            return http.Response(
              '{"user":{"id":"ada","name":"Ada Example","email":"ada@example.com"},'
              '"accessToken":"access","refreshToken":"refresh"}',
              200,
            );
          case '/api/v1/me':
            return http.Response(
              jsonEncode({
                'id': 'ada',
                'name': name,
                'email': 'ada@example.com',
                'salary': {
                  'amountMinor': 123456,
                  'currencyCode': 'AZN',
                  'payday': 1,
                  'repeatsMonthly': true,
                },
              }),
              200,
              headers: jsonHeaders,
            );
          case '/api/v1/me/name':
            expect(request.method, 'PUT');
            expect(request.headers['authorization'], 'Bearer access');
            expect(jsonDecode(request.body), {'name': 'Əli Dadaşov'});
            writes++;
            if (writes == 1) {
              return http.Response('{"error":"auth_unavailable"}', 503);
            }
            name = 'Əli Dadaşov';
            return http.Response(
              jsonEncode({'name': name}),
              200,
              headers: jsonHeaders,
            );
          case '/api/v1/account':
            return http.Response(
              '{"id":"test","balanceMinor":4250,"currencyCode":"AZN"}',
              200,
            );
          case '/api/v1/categories':
            return http.Response('{"categories":[]}', 200);
          case '/api/v1/transactions':
            return http.Response('{"items":[],"nextCursor":null}', 200);
          case '/api/v1/auth/logout':
            return http.Response('', 204);
          default:
            fail('Unexpected API request: ${request.url.path}');
        }
      });
      final (container, _) = await _openApp(tester, client);
      final auth = container.read(authSessionProvider.notifier);
      await auth.signIn(email: 'ada@example.com', password: 'test-password');
      await tester.pumpAndSettle();
      expect(find.text(_l10n.homeGreeting('Ada')), findsOneWidget);
      await tester.tap(find.text(_l10n.navProfile));
      await tester.pumpAndSettle();
      await tester.tap(find.text(_l10n.profileEdit));
      await tester.pumpAndSettle();
      final fields = find.descendant(
        of: find.byType(ProfileEditSheet),
        matching: find.byType(TextField),
      );
      expect(tester.widget<TextField>(fields.last).readOnly, isTrue);
      await tester.enterText(fields.first, 'Əli Dadaşov');
      final save = find.widgetWithText(FilledButton, _l10n.profileSave);
      await tester.ensureVisible(save);
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(find.byType(ProfileEditSheet), findsOneWidget);
      expect(find.text(_l10n.authUnavailable), findsOneWidget);
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(find.byType(ProfileEditSheet), findsNothing);
      expect(find.text('Əli Dadaşov'), findsOneWidget);
      expect(
        container.read(currentUserProvider).value?.salary?.amountMinor,
        123456,
      );
      await tester.tap(find.text(_l10n.navHome));
      await tester.pumpAndSettle();
      expect(find.text(_l10n.homeGreeting('Əli')), findsOneWidget);

      await auth.signOut();
      await tester.pumpAndSettle();
      await auth.signIn(email: 'ada@example.com', password: 'test-password');
      await tester.pumpAndSettle();
      expect(find.text(_l10n.homeGreeting('Əli')), findsOneWidget);
    },
  );

  testWidgets('password recovery keeps its token out of the app session', (
    tester,
  ) async {
    String? challenge;
    final requests = <String>[];
    final client = MockClient((request) async {
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      requests.add(request.url.pathSegments.last);
      switch (requests.last) {
        case 'request':
          expect(body['email'], 'ada@example.com');
          challenge = body['challenge'] as String;
          return http.Response('', 204);
        case 'exchange':
          expect(body['code'], 'reset-test-code');
          expect(_challenge(body['verifier'] as String), challenge);
          return http.Response(
            '{"accountId":"ada","email":"ada@example.com","accessToken":"recovery"}',
            200,
          );
        case 'complete':
          expect(request.headers['authorization'], 'Bearer recovery');
          expect(body['password'], 'new-test-password');
          return http.Response('', 204);
        default:
          fail('Unexpected API request: ${request.url.path}');
      }
    });
    final (container, links) = await _openApp(tester, client);
    await tester.ensureVisible(
      find.widgetWithText(TextButton, _l10n.entrySignIn),
    );
    await tester.tap(find.widgetWithText(TextButton, _l10n.entrySignIn));
    await tester.pumpAndSettle();
    final forgot = find.widgetWithText(TextButton, _l10n.entryForgotPassword);
    await tester.ensureVisible(forgot);
    await tester.tap(forgot);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, _l10n.profileEmail).last,
      'ada@example.com',
    );
    await tester.tap(
      find.widgetWithText(FilledButton, _l10n.authSendResetLink),
    );
    await tester.pumpAndSettle();
    expect(find.text(_l10n.authResetSent), findsOneWidget);
    links.add(
      Uri.parse('com.example.finmanage://auth/reset?code=reset-test-code'),
    );
    await tester.pumpAndSettle();
    expect(container.read(authSessionProvider).value, isNull);
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'new-test-password');
    await tester.enterText(fields.at(1), 'new-test-password');
    await tester.tap(
      find.widgetWithText(FilledButton, _l10n.authUpdatePassword),
    );
    await tester.pumpAndSettle();
    expect(find.text(_l10n.authPasswordUpdated), findsOneWidget);
    expect(find.text('ada@example.com'), findsOneWidget);
    expect(container.read(authSessionProvider).value, isNull);
    expect(requests, ['request', 'exchange', 'complete']);
  });

  testWidgets('a saved session does not swallow a password reset link', (
    tester,
  ) async {
    final requests = <String>[];
    final client = MockClient((request) async {
      final route = request.url.pathSegments.last;
      requests.add(route);
      switch (route) {
        case 'request':
          return http.Response('', 204);
        case 'me':
          return _profile('ada', null);
        case 'login':
          return http.Response(
            '{"user":{"id":"ada","name":"Ada","email":"ada@example.com"},'
            '"accessToken":"signed-in","refreshToken":"refresh"}',
            200,
          );
        case 'exchange':
          return http.Response(
            '{"accountId":"ada","email":"ada@example.com","accessToken":"recovery"}',
            200,
          );
        case 'complete':
          expect(request.headers['authorization'], 'Bearer recovery');
          return http.Response('', 204);
        case 'logout':
          expect(request.headers['authorization'], 'Bearer signed-in');
          return http.Response('', 204);
        default:
          fail('Unexpected API request: ${request.url.path}');
      }
    });
    final (container, links) = await _openApp(tester, client);
    await container
        .read(authLinksProvider)
        .requestPasswordReset('ada@example.com');
    await container
        .read(authSessionProvider.notifier)
        .signIn(email: 'ada@example.com', password: 'test-password');
    await tester.pumpAndSettle();
    expect(find.byType(EntrySalaryScreen), findsOneWidget);

    links.add(
      Uri.parse('com.example.finmanage://auth/reset?code=reset-test-code'),
    );
    await tester.pumpAndSettle();
    expect(
      find.widgetWithText(FilledButton, _l10n.authUpdatePassword),
      findsOneWidget,
    );
    expect(container.read(authSessionProvider).value?.accessToken, 'signed-in');
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'new-test-password');
    await tester.enterText(fields.at(1), 'new-test-password');
    await tester.tap(
      find.widgetWithText(FilledButton, _l10n.authUpdatePassword),
    );
    await tester.pumpAndSettle();
    expect(find.text(_l10n.authPasswordUpdated), findsOneWidget);
    expect(container.read(authSessionProvider).value, isNull);
    expect(requests, [
      'request',
      'login',
      'me',
      'exchange',
      'complete',
      'logout',
    ]);
  });
}

http.Response _profile(String id, Map<String, Object?>? salary) =>
    http.Response(
      jsonEncode({
        'id': id,
        'name': 'Ada',
        'email': 'ada@example.com',
        'salary': salary,
      }),
      200,
    );

String _challenge(String verifier) => base64Url
    .encode(sha256.convert(ascii.encode(verifier)).bytes)
    .replaceAll('=', '');

Future<void> _tapGoogleSignIn(WidgetTester tester) async {
  final signIn = find.widgetWithText(TextButton, _l10n.entrySignIn);
  await tester.ensureVisible(signIn);
  await tester.tap(signIn);
  await tester.pumpAndSettle();
  final google = find.widgetWithText(OutlinedButton, _l10n.entryGoogleSignIn);
  await tester.ensureVisible(google);
  await tester.tap(google);
}

Future<(ProviderContainer, StreamController<Uri>)> _openApp(
  WidgetTester tester,
  MockClient client, {
  Future<GoogleTokens?> Function()? authenticateGoogle,
  Map<String, Object> existingPreferences = const {},
}) async {
  FlutterSecureStorage.setMockInitialValues({});
  SharedPreferences.setMockInitialValues({
    'finmanage_locale': 'en',
    ...existingPreferences,
  });
  final preferences = await SharedPreferences.getInstance();
  final links = StreamController<Uri>.broadcast();
  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(preferences),
      authRepositoryProvider.overrideWithValue(
        AuthRepository(client, Uri.parse('https://example.com')),
      ),
      authLinkStreamProvider.overrideWithValue(links.stream),
      if (authenticateGoogle != null)
        googleAuthenticationProvider.overrideWithValue(authenticateGoogle),
    ],
  );
  addTearDown(container.dispose);
  addTearDown(client.close);
  addTearDown(links.close);
  await tester.binding.setSurfaceSize(const Size(450, 1000));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const FinmanageApp(),
    ),
  );
  await tester.pumpAndSettle();
  return (container, links);
}
