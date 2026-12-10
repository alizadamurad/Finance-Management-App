import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'auth_repository.dart';

typedef GoogleTokens = ({String idToken, String accessToken});

final googleAuthenticationProvider = Provider<Future<GoogleTokens?> Function()>(
  (ref) => _GoogleAuthentication().authenticate,
);

class _GoogleAuthentication {
  static const _serverClientId = String.fromEnvironment(
    'GOOGLE_WEB_CLIENT_ID',
    defaultValue: '414280971526-b2hofcqueq8trkamihul2t361ud59kov.apps.googleusercontent.com',
  );
  static const _iosClientId = String.fromEnvironment(
    'GOOGLE_IOS_CLIENT_ID',
    defaultValue: '414280971526-ur96gu083lhck6e1ca52ot4bd7dr6nmq.apps.googleusercontent.com',
  );
  static const _scopes = ['email', 'profile'];

  final _google = GoogleSignIn.instance;
  Future<void>? _initialization;

  Future<GoogleTokens?> authenticate() async {
    try {
      await (_initialization ??= _initialize());
      final account = await _google.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null || idToken.isEmpty) {
        throw const AuthFailure('google_unavailable');
      }

      final authorization =
          await account.authorizationClient.authorizationForScopes(_scopes) ??
          await account.authorizationClient.authorizeScopes(_scopes);
      return (idToken: idToken, accessToken: authorization.accessToken);
    } on GoogleSignInException catch (error) {
      if (error.code == GoogleSignInExceptionCode.canceled) return null;
      if (kDebugMode) {
        debugPrint('Finmanage Google sign-in error: ${error.code.name}');
      }
      throw const AuthFailure('google_unavailable');
    }
  }

  Future<void> _initialize() async {
    try {
      await _google.initialize(
        clientId: defaultTargetPlatform == TargetPlatform.iOS
            ? _iosClientId
            : null,
        serverClientId: _serverClientId,
      );
    } on Exception {
      _initialization = null;
      rethrow;
    }
  }
}
