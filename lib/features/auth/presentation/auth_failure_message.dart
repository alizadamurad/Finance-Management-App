import 'package:finmanage/l10n/app_localizations.dart';

import '../data/auth_repository.dart';

String authFailureMessage(AppLocalizations l10n, Object error) =>
    switch (error) {
      AuthFailure(code: 'invalid_credentials') => l10n.authInvalidCredentials,
      AuthFailure(code: 'email_not_confirmed') => l10n.authEmailNotConfirmed,
      AuthFailure(code: 'weak_password') => l10n.authWeakPassword,
      AuthFailure(code: 'same_password') => l10n.authSamePassword,
      AuthFailure(code: 'invalid_auth_link' || 'session_expired') =>
        l10n.authLinkExpired,
      AuthFailure(code: 'google_unavailable') => l10n.authGoogleUnavailable,
      AuthFailure(code: 'google_browser_unavailable') =>
        l10n.authGoogleBrowserUnavailable,
      AuthFailure(code: 'rate_limited') => l10n.authRateLimited,
      AuthFailure(code: 'email_delivery_unavailable') =>
        l10n.authEmailDeliveryUnavailable,
      AuthFailure(code: 'invalid_request' || 'auth_rejected') =>
        l10n.authRequestRejected,
      AuthFailure(code: 'api_not_configured' || 'auth_unavailable') =>
        l10n.authUnavailable,
      AuthFailure(code: 'secure_storage_unavailable') =>
        l10n.authStorageUnavailable,
      _ => l10n.authOperationFailed,
    };
