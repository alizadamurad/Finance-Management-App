import 'package:finmanage/core/theme/fino_design_tokens.dart';
import 'package:finmanage/core/theme/fino_theme.dart';
import 'package:finmanage/features/auth/presentation/auth_failure_message.dart';
import 'package:finmanage/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class ProfileEditResult {
  const ProfileEditResult({required this.name, required this.email});

  final String name;
  final String email;
}

class ProfileEditSheet extends StatefulWidget {
  const ProfileEditSheet({
    super.key,
    required this.name,
    required this.email,
    this.onSaveName,
  });

  final String name;
  final String email;
  final Future<void> Function(String name)? onSaveName;

  @override
  State<ProfileEditSheet> createState() => _ProfileEditSheetState();
}

class _ProfileEditSheetState extends State<ProfileEditSheet> {
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.name);
    _emailController = TextEditingController(text: widget.email);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.finoColors;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.cardBg,
          borderRadius: FinoRadius.top(FinoRadius.sheet),
          border: Border.all(color: colors.cardBorder),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 10, 18, 22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: colors.cardBorder,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              const SizedBox(height: 15),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.profileEditTitle,
                      style: context.finoText.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: MaterialLocalizations.of(context)
                        .closeButtonTooltip,
                    onPressed: _saving
                        ? null
                        : () => Navigator.of(context).pop(),
                    icon: const Icon(LucideIcons.x, size: 18),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _FieldLabel(label: l10n.profileName),
              TextField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                enabled: !_saving,
                onChanged: (_) {
                  if (_error != null) setState(() => _error = null);
                },
                decoration: InputDecoration(
                  hintText: l10n.profileNameHint,
                  errorText: _error,
                ),
              ),
              const SizedBox(height: 12),
              _FieldLabel(label: l10n.profileEmail),
              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                readOnly: widget.onSaveName != null,
                enabled: !_saving,
                decoration: InputDecoration(hintText: l10n.profileEmailHint),
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: _saving ? null : _save,
                icon: _saving
                    ? const SizedBox.square(
                        dimension: 17,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(LucideIcons.check, size: 17),
                label: Text(l10n.profileSave),
                style: FilledButton.styleFrom(
                  backgroundColor: colors.safe,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _save() async {
    if (_saving) return;
    final l10n = AppLocalizations.of(context);
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    if (name.isEmpty || name.runes.length > 120) {
      setState(() => _error = l10n.profileNameInvalid);
      return;
    }
    if (email.isEmpty) return;

    final saveName = widget.onSaveName;
    if (saveName != null && name != widget.name) {
      setState(() {
        _saving = true;
        _error = null;
      });
      try {
        await saveName(name);
      } on Exception catch (error) {
        if (!mounted) return;
        setState(() {
          _saving = false;
          _error = authFailureMessage(l10n, error);
        });
        return;
      }
    }
    if (!mounted) return;
    Navigator.of(context).pop(ProfileEditResult(name: name, email: email));
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 5),
    child: Text(
      label,
      style: context.finoText.labelSmall?.copyWith(
        color: context.finoColors.textSecondary,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}
