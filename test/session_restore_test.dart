import 'dart:async';
import 'dart:convert';

import 'package:finmanage/app/finmanage_app.dart';
import 'package:finmanage/app/finmanage_shell.dart';
import 'package:finmanage/core/settings/shared_preferences_provider.dart';
import 'package:finmanage/features/auth/data/auth_repository.dart';
import 'package:finmanage/features/auth/data/auth_storage.dart';
import 'package:finmanage/features/auth/providers/auth_session_provider.dart';
import 'package:finmanage/features/entry/presentation/entry_salary_screen.dart';
import 'package:finmanage/features/entry/presentation/onboarding_screen.dart';
import 'package:finmanage/l10n/app_localizations_en.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _profile = {'id': 'ada', 'name': 'Ada', 'email': 'ada@example.com'};
const _session = {
  'user': _profile,
  'accessToken': 'access',
  'refreshToken': 'refresh',
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final url = Uri.https('example.test');
  final l10n = AppLocalizationsEn();

  Future<ProviderContainer> open(AuthRepository repo) async {
    final preferences = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [
        authRepositoryProvider.overrideWithValue(repo),
        sharedPreferencesProvider.overrideWithValue(preferences),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  Future<void> start(WidgetTester tester, AuthRepository repo) async {
    final container = await open(repo);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        key: UniqueKey(),
        container: container,
        child: const FinmanageApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  setUp(() {
    SharedPreferences.setMockInitialValues({'finmanage_locale': 'en'});
    FlutterSecureStorage.setMockInitialValues({});
  });

  testWidgets('restart migrates old storage once and always verifies /me', (
    tester,
  ) async {
    var renewals = 0;
    var profileReads = 0;
    final client = MockClient((request) async {
      if (request.url.path == '/api/v1/auth/refresh') {
        expect(jsonDecode(request.body), {'refreshToken': 'legacy'});
        renewals++;
        return http.Response(jsonEncode(_session), 200);
      }
      expect(request.url.path, '/api/v1/me');
      expect(request.headers['authorization'], 'Bearer access');
      profileReads++;
      if (profileReads == 2) {
        return http.Response('{"error":"auth_unavailable"}', 503);
      }
      return http.Response(jsonEncode({..._profile, 'salary': null}), 200);
    });
    addTearDown(client.close);
    final repo = AuthRepository(client, url);
    await authStorage.write(key: repo.storageKey!, value: 'legacy');
    await start(tester, repo);
    expect(find.byType(EntrySalaryScreen), findsOneWidget);

    await start(tester, repo);
    expect(find.byType(OnboardingScreen), findsNothing);
    expect(find.text(l10n.entryProfileRetry), findsNothing);
    expect(find.byType(EntrySalaryScreen), findsOneWidget);
    await start(tester, repo);
    expect(find.byType(EntrySalaryScreen), findsOneWidget);
    expect(renewals, 1);
    expect(profileReads, 4);
  });

  testWidgets(
    'restart recovers a dropped history request without signing out',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(450, 1000));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final reads = <String, int>{};
      final client = MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.headers['authorization'], 'Bearer access');
        final path = request.url.path;
        reads[path] = (reads[path] ?? 0) + 1;
        switch (path) {
          case '/api/v1/me':
            return http.Response(
              jsonEncode({
                ..._profile,
                'salary': {
                  'amountMinor': 120000,
                  'currencyCode': 'AZN',
                  'payday': 5,
                  'repeatsMonthly': true,
                },
              }),
              200,
            );
          case '/api/v1/account':
            return http.Response(
              '{"balanceMinor":4250,"currencyCode":"AZN"}',
              200,
            );
          case '/api/v1/categories':
            return http.Response('{"categories":[]}', 200);
          case '/api/v1/transactions':
            expect(request.url.queryParameters['limit'], '50');
            if (reads[path] == 1) {
              throw http.ClientException('Connection closed');
            }
            return http.Response('{"items":[],"nextCursor":null}', 200);
          default:
            fail('Unexpected request to $path');
        }
      });
      addTearDown(client.close);
      final repo = AuthRepository(client, url);
      await authStorage.write(
        key: repo.storageKey!,
        value: jsonEncode(_session),
      );
      await start(tester, repo);
      expect(find.text(l10n.financeLoadFailed), findsNothing);
      expect(find.byType(FinmanageShell), findsOneWidget);
      expect(reads, {
        '/api/v1/me': 1,
        '/api/v1/account': 1,
        '/api/v1/categories': 1,
        '/api/v1/transactions': 2,
      });
    },
  );

  testWidgets('continued outage offers manual retry and retains the session', (
    tester,
  ) async {
    var reads = 0;
    var offline = true;
    final client = MockClient((request) async {
      expect(request.url.path, '/api/v1/me');
      reads++;
      if (offline) return http.Response('', 503);
      return http.Response(jsonEncode({..._profile, 'salary': null}), 200);
    });
    addTearDown(client.close);
    final repo = AuthRepository(client, url);
    await authStorage.write(key: repo.storageKey!, value: jsonEncode(_session));
    await start(tester, repo);
    expect(reads, 3);
    expect(await authStorage.read(key: repo.storageKey!), jsonEncode(_session));
    offline = false;
    await tester.tap(find.text(l10n.entryProfileRetry));
    await tester.pumpAndSettle();
    expect(find.byType(EntrySalaryScreen), findsOneWidget);
    expect(reads, 4);
  });

  test(
    'auth and rate limit responses are not retried by the HTTP client',
    () async {
      for (final status in [401, 403, 429]) {
        var requests = 0;
        final client = MockClient((request) async {
          requests++;
          return http.Response('{}', status);
        });
        addTearDown(client.close);
        final repo = AuthRepository(client, url);
        await expectLater(
          repo.getCurrentUser('access'),
          throwsA(
            isA<AuthFailure>().having((e) => e.statusCode, 'status', status),
          ),
        );
        expect(requests, 1);
      }
    },
  );

  test(
    'concurrent 401s share one rotation and persist the new session',
    () async {
      final pending = Completer<http.Response>();
      var rotations = 0;
      final client = MockClient((request) async {
        expect(request.url.path, '/api/v1/auth/refresh');
        expect(jsonDecode(request.body), {'refreshToken': 'refresh'});
        rotations++;
        return pending.future;
      });
      addTearDown(client.close);
      final repo = AuthRepository(client, url);
      await authStorage.write(
        key: repo.storageKey!,
        value: jsonEncode(_session),
      );
      final container = await open(repo);
      await container.read(authSessionProvider.future);
      final auth = container.read(authSessionProvider.notifier);
      Future<String> operation(String token) async {
        if (token == 'access') {
          throw const AuthFailure('session_expired', statusCode: 401);
        }
        return token;
      }

      final requests = List.generate(3, (_) => auth.withAccessToken(operation));
      await Future<void>.delayed(Duration.zero);
      expect(rotations, 1);
      pending.complete(
        http.Response(
          jsonEncode({
            ..._session,
            'accessToken': 'new-access',
            'refreshToken': 'new-refresh',
          }),
          200,
        ),
      );
      expect(await Future.wait(requests), everyElement('new-access'));
      expect(rotations, 1);
      final restarted = await open(repo);
      final restored = await restarted.read(authSessionProvider.future);
      expect(restored?.refreshToken, 'new-refresh');
      expect(restored?.accessToken, 'new-access');
    },
  );

  testWidgets('temporary refresh failure keeps the saved session for retry', (
    tester,
  ) async {
    var attempts = 0;
    final client = MockClient((request) async {
      if (request.url.path == '/api/v1/me') {
        if (request.headers['authorization'] == 'Bearer access') {
          return http.Response('{"error":"session_expired"}', 401);
        }
        expect(request.headers['authorization'], 'Bearer new-access');
        return http.Response(jsonEncode({..._profile, 'salary': null}), 200);
      }
      expect(request.url.path, '/api/v1/auth/refresh');
      expect(jsonDecode(request.body), {'refreshToken': 'refresh'});
      if (++attempts == 1) {
        return http.Response('{"error":"auth_unavailable"}', 503);
      }
      return http.Response(
        jsonEncode({
          ..._session,
          'accessToken': 'new-access',
          'refreshToken': 'new-refresh',
        }),
        200,
      );
    });
    addTearDown(client.close);
    final repo = AuthRepository(client, url);
    await authStorage.write(key: repo.storageKey!, value: jsonEncode(_session));
    await start(tester, repo);
    expect(find.byType(OnboardingScreen), findsNothing);
    expect(await authStorage.read(key: repo.storageKey!), jsonEncode(_session));
    await tester.tap(find.text(l10n.entryProfileRetry));
    await tester.pumpAndSettle();
    expect(find.byType(EntrySalaryScreen), findsOneWidget);
    expect(attempts, 2);
  });

  for (final legacy in [true, false]) {
    testWidgets('revoked session goes to sign in (legacy: $legacy)', (
      tester,
    ) async {
      final client = MockClient(
        (request) async => http.Response('{"error":"session_expired"}', 401),
      );
      addTearDown(client.close);
      final repo = AuthRepository(client, url);
      await authStorage.write(
        key: repo.storageKey!,
        value: legacy ? 'refresh' : jsonEncode(_session),
      );
      await start(tester, repo);
      expect(find.text(l10n.entrySignInTitle), findsOneWidget);
      expect(find.byType(OnboardingScreen), findsNothing);
      expect(await authStorage.read(key: repo.storageKey!), isNull);
    });
  }
}
