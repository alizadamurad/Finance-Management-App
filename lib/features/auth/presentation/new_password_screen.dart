import 'package:finmanage/core/theme/fino_theme.dart';
import 'package:finmanage/features/entry/presentation/widgets/entry_components.dart';
import 'package:finmanage/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/auth_repository.dart';
import '../data/auth_session.dart';
import 'auth_failure_message.dart';

class NewPasswordScreen extends ConsumerStatefulWidget {
  const NewPasswordScreen({
    super.key,
    required this.recovery,
    required this.onCancel,
    required this.onUpdated,
  });

  final PasswordRecovery recovery;
  final VoidCallback onCancel;
  final VoidCallback onUpdated;

  @override
  ConsumerState<NewPasswordScreen> createState() => _NewPasswordScreenState();
}

class _NewPasswordScreenState extends ConsumerState<NewPasswordScreen> {
  final _form = GlobalKey<FormState>();
  final _password = TextEditingController();
  bool _busy = false;
  bool _hidden = true;
  Object? _error;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || _form.currentState?.validate() != true) return;
    FocusScope.of(context).unfocus();
    final password = _password.text;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(authRepositoryProvider)
          .updatePassword(widget.recovery, password);
      if (mounted) widget.onUpdated();
    } on Exception catch (error) {
      if (mounted) setState(() => _error = error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !_busy) widget.onCancel();
      },
      child: Scaffold(
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(18),
            child: Form(
              key: _form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: [
                  EntryHeader(onBack: widget.onCancel, backEnabled: !_busy),
                  Text(
                    l10n.authNewPassword,
                    style: context.finoText.headlineMedium,
                  ),
                  Text(widget.recovery.email),
                  TextFormField(
                    controller: _password,
                    readOnly: _busy,
                    obscureText: _hidden,
                    autocorrect: false,
                    enableSuggestions: false,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(
                      labelText: l10n.authNewPassword,
                      helperText: l10n.entryPasswordLength,
                      suffixIcon: IconButton(
                        onPressed: () => setState(() => _hidden = !_hidden),
                        tooltip: _hidden
                            ? l10n.entryPasswordShow
                            : l10n.entryPasswordHide,
                        icon: Icon(
                          _hidden ? Icons.visibility : Icons.visibility_off,
                        ),
                      ),
                    ),
                    validator: (value) => (value ?? '').length >= 8
                        ? null
                        : l10n.entryPasswordLength,
                  ),
                  TextFormField(
                    readOnly: _busy,
                    obscureText: _hidden,
                    autocorrect: false,
                    enableSuggestions: false,
                    textInputAction: TextInputAction.done,
                    decoration: InputDecoration(
                      labelText: l10n.authConfirmPassword,
                    ),
                    validator: (value) => value == _password.text
                        ? null
                        : l10n.authPasswordsDoNotMatch,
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
                    label: l10n.authUpdatePassword,
                    onPressed: _busy ? null : _submit,
                    isLoading: _busy,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
