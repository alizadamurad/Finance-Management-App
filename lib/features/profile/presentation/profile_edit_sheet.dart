import 'package:finmanage/core/currency/currency_provider.dart';
import 'package:finmanage/core/currency/fino_currency.dart';
import 'package:finmanage/core/theme/fino_design_tokens.dart';
import 'package:finmanage/core/theme/fino_theme.dart';
import 'package:finmanage/l10n/app_locale_provider.dart';
import 'package:finmanage/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class ProfileEditResult {
  const ProfileEditResult({required this.name, required this.email});

  final String name;
  final String email;
}

class ProfileEditSheet extends ConsumerStatefulWidget {
  const ProfileEditSheet({super.key, required this.name, required this.email});

  final String name;
  final String email;

  @override
  ConsumerState<ProfileEditSheet> createState() => _ProfileEditSheetState();
}

class _ProfileEditSheetState extends ConsumerState<ProfileEditSheet> {
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late Locale _selectedLocale;
  late FinoCurrency _selectedCurrency;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.name);
    _emailController = TextEditingController(text: widget.email);
    _selectedLocale = ref.read(appLocaleProvider);
    _selectedCurrency = ref.read(finoCurrencyProvider);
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
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(LucideIcons.x, size: 18),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _FieldLabel(label: l10n.profileName),
              TextField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(hintText: l10n.profileNameHint),
              ),
              const SizedBox(height: 12),
              _FieldLabel(label: l10n.profileEmail),
              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(hintText: l10n.profileEmailHint),
              ),
              const SizedBox(height: 15),
              _FieldLabel(label: l10n.profileCurrency),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: FinoCurrency.values.map((option) {
                  return _SelectionChip(
                    label: option.displayLabel,
                    selected: option == _selectedCurrency,
                    onTap: () => setState(() => _selectedCurrency = option),
                  );
                }).toList(),
              ),
              const SizedBox(height: 15),
              _FieldLabel(label: l10n.profileLanguage),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: const [Locale('tr'), Locale('en')].map((option) {
                  final selected =
                      option.languageCode == _selectedLocale.languageCode;
                  return _SelectionChip(
                    label: option.languageCode == 'tr' ? 'Türkçe' : 'English',
                    selected: selected,
                    onTap: () => setState(() => _selectedLocale = option),
                  );
                }).toList(),
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: _save,
                icon: const Icon(LucideIcons.check, size: 17),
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
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    if (name.isEmpty || email.isEmpty) return;

    await ref.read(appLocaleProvider.notifier).setLocale(_selectedLocale);
    await ref
        .read(finoCurrencyProvider.notifier)
        .setCurrency(_selectedCurrency);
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

class _SelectionChip extends StatelessWidget {
  const _SelectionChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.finoColors;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      onSelected: (_) => onTap(),
      selectedColor: colors.safeBg,
      labelStyle: context.finoText.labelMedium?.copyWith(
        color: selected ? colors.safe : colors.textPrimary,
        fontWeight: FontWeight.w700,
      ),
      side: BorderSide(color: selected ? colors.safe : colors.cardBorder),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    );
  }
}
