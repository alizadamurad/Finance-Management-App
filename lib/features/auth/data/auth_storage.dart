import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'auth_repository.dart';

const authStorage = FlutterSecureStorage(
  mOptions: MacOsOptions(usesDataProtectionKeychain: false),
);

Future<T> useAuthStorage<T>(Future<T> Function() operation) async {
  try {
    return await operation();
  } on PlatformException catch (error) {
    if (kDebugMode) {
      debugPrint('Finmanage secure storage error: ${error.code}');
    }
    throw const AuthFailure('secure_storage_unavailable');
  } on MissingPluginException {
    if (kDebugMode) {
      debugPrint('Finmanage secure storage plugin is unavailable.');
    }
    throw const AuthFailure('secure_storage_unavailable');
  }
}
