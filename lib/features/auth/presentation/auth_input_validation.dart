import 'package:finmanage/l10n/app_localizations.dart';

String? validateAuthEmail(String? value, AppLocalizations l10n) {
  final email = value?.trim() ?? '';
  return email.length <= 254 &&
          RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email)
      ? null
      : l10n.entryEmailInvalid;
}
