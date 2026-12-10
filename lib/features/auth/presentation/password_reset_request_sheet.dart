import 'package:finmanage/core/presentation/fino_bottom_sheet.dart';
import 'package:finmanage/core/theme/fino_theme.dart';
import 'package:finmanage/features/entry/presentation/widgets/entry_components.dart';
import 'package:finmanage/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/auth_links.dart';
import 'auth_failure_message.dart';
import 'auth_input_validation.dart';

Future<bool> showPasswordResetRequest(
  BuildContext context,
  String email,
) async =>
    await showFinoBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: context.finoColors.cardBg,
      builder: (_) => _PasswordResetRequestSheet(email: email),
    ) ==
    true;

class _PasswordResetRequestSheet extends ConsumerStatefulWidget {
  const _PasswordResetRequestSheet({required this.email});

  final String email;

  @override
  ConsumerState<_PasswordResetRequestSheet> createState() =>
      _PasswordResetRequestSheetState();
}

class _PasswordResetRequestSheetState
    extends ConsumerState<_PasswordResetRequestSheet> {
  final _form = GlobalKey<FormState>();
  late final _email = TextEditingController(text: widget.email.trim());
  bool _busy = false;
  Object? _error;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || _form.currentState?.validate() != true) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(authLinksProvider)
          .requestPasswordReset(_email.text.trim());
      if (mounted) Navigator.of(context).pop(true);
    } on Exception catch (error) {
      if (mounted) setState(() => _error = error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          18,
          0,
          18,
          20 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              Text(l10n.authResetTitle, style: context.finoText.titleLarge),
              Text(l10n.authResetIntro),
              TextFormField(
                controller: _email,
                readOnly: _busy,
                autocorrect: false,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.done,
                decoration: InputDecoration(labelText: l10n.profileEmail),
                validator: (value) => validateAuthEmail(value, l10n),
                onFieldSubmitted: (_) => _submit(),
              ),
              if (_error case final error?)
                Semantics(
                  liveRegion: true,
                  child: Text(
                    authFailureMessage(l10n, error),
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              EntryPrimaryButton(
                label: l10n.authSendResetLink,
                onPressed: _busy ? null : _submit,
                isLoading: _busy,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
