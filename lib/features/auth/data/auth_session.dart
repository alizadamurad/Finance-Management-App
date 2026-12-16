class AuthAccount {
  const AuthAccount({
    required this.id,
    required this.email,
    required this.name,
  });

  final String id;
  final String email;
  final String name;

  String get displayName => name.isEmpty ? email.split('@').first : name;
}

class AuthSession {
  const AuthSession({
    required this.account,
    required this.accessToken,
    required this.refreshToken,
  });

  factory AuthSession.fromJson(Object? json) {
    if (json
        case {
          'user': {
            'id': final String id,
            'email': final String email,
            'name': final String name,
          },
          'accessToken': final String accessToken,
          'refreshToken': final String refreshToken,
        }
        when id.isNotEmpty &&
            email.isNotEmpty &&
            accessToken.isNotEmpty &&
            refreshToken.isNotEmpty) {
      return AuthSession(
        account: AuthAccount(id: id, email: email, name: name.trim()),
        accessToken: accessToken,
        refreshToken: refreshToken,
      );
    }
    throw const FormatException('Invalid auth session response.');
  }

  final AuthAccount account;
  final String accessToken;
  final String refreshToken;

  Map<String, Object> toJson() => {
    'user': {'id': account.id, 'email': account.email, 'name': account.name},
    'accessToken': accessToken,
    'refreshToken': refreshToken,
  };
}

class PasswordRecovery {
  const PasswordRecovery({
    required this.accountId,
    required this.email,
    required this.accessToken,
  });

  final String accountId;
  final String email;
  final String accessToken;
}
