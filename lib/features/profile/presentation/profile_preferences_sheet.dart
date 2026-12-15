import 'package:finmanage/features/finance/data/finance_repository.dart';
import 'package:finmanage/features/home/providers/home_preview_provider.dart';
import 'package:finmanage/core/currency/currency_provider.dart';
import 'package:finmanage/core/currency/fino_currency.dart';
import 'package:finmanage/core/presentation/fino_bottom_sheet.dart';
import 'package:finmanage/core/theme/fino_design_tokens.dart';
import 'package:finmanage/core/theme/fino_theme.dart';
import 'package:finmanage/l10n/app_locale_provider.dart';
import 'package:finmanage/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

String profileLanguageLabel(AppLocalizations l10n, Locale locale) =>
    switch (locale.languageCode) {
      'en' => l10n.profileLanguageEnglish,
      'tr' => l10n.profileLanguageTurkish,
      _ => locale.toLanguageTag(),
    };

String _currencyName(AppLocalizations l10n, FinoCurrency currency) =>
    switch (currency) {
      FinoCurrency.tryLira => l10n.profileCurrencyTry,
      FinoCurrency.usd => l10n.profileCurrencyUsd,
      FinoCurrency.eur => l10n.profileCurrencyEur,
      FinoCurrency.azn => l10n.profileCurrencyAzn,
      FinoCurrency.rub => l10n.profileCurrencyRub,
    };

class ProfilePreferences {
  const ProfilePreferences({required this.locale, required this.currency});

  final Locale locale;
  final FinoCurrency currency;
}

Future<bool> showProfilePreferences(BuildContext context, WidgetRef ref) async {
  final current = ProfilePreferences(
    locale: ref.read(appLocaleProvider),
    currency: ref.read(finoCurrencyProvider),
  );
  final result = await showFinoBottomSheet<ProfilePreferences>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: context.finoColors.cardBg,
    builder: (_) => ProfilePreferencesSheet(preferences: current),
  );
  if (!context.mounted || result == null) return false;

  if (result.currency != current.currency &&
      ref.read(homePreviewProvider).accountBalance != null) {
    try {
      await ref.read(financeRepositoryProvider).changeCurrency(result.currency);
    } on Exception {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context).financeWriteFailed),
          ),
        );
      }
      return false;
    }
    if (!context.mounted) return false;
  }
  final currency = ref.read(finoCurrencyProvider.notifier);
  final locale = ref.read(appLocaleProvider.notifier);
  await Future.wait([
    currency.setCurrency(result.currency),
    locale.setLocale(result.locale),
  ]);
  return true;
}

class ProfilePreferencesSheet extends StatefulWidget {
  const ProfilePreferencesSheet({super.key, required this.preferences});

  final ProfilePreferences preferences;

  @override
  State<ProfilePreferencesSheet> createState() =>
      _ProfilePreferencesSheetState();
}

class _ProfilePreferencesSheetState extends State<ProfilePreferencesSheet> {
  late Locale _locale = widget.preferences.locale;
  late FinoCurrency _currency = widget.preferences.currency;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.finoColors;
    final amount = NumberFormat.decimalPatternDigits(
      locale: _locale.toLanguageTag(),
      decimalDigits: 2,
    ).format(1250.50);
    final labelStyle = context.finoText.labelSmall?.copyWith(
      color: colors.textSecondary,
      fontWeight: FontWeight.w800,
      letterSpacing: .5,
    );

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 1, 18, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              spacing: 11,
              children: [
                Container(
                  width: 39,
                  height: 39,
                  decoration: BoxDecoration(
                    color: colors.safeBg,
                    borderRadius: FinoRadius.all(13),
                  ),
                  child: Icon(LucideIcons.globe, size: 19, color: colors.safe),
                ),
                Expanded(
                  child: Text(
                    l10n.profileRegionalPreferences,
                    style: context.finoText.titleMedium?.copyWith(
                      fontSize: 19,
                      height: 1.16,
                      letterSpacing: -.4,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                IconButton(
                  style: IconButton.styleFrom(
                    backgroundColor: colors.subtleBg,
                    foregroundColor: colors.textPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: FinoRadius.all(11),
                    ),
                  ),
                  tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(LucideIcons.x, size: 16),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(l10n.profileLanguage, style: labelStyle),
            const SizedBox(height: 7),
            LayoutBuilder(
              builder: (context, constraints) => Wrap(
                spacing: 7,
                runSpacing: 7,
                children: [
                  for (final locale in supportedAppLocales.reversed)
                    SizedBox(
                      width: (constraints.maxWidth - 7) / 2,
                      child: _PreferenceOption(
                        token: locale.languageCode.toUpperCase(),
                        title: profileLanguageLabel(l10n, locale),
                        selected: locale.languageCode == _locale.languageCode,
                        onTap: () => setState(() => _locale = locale),
                        standalone: true,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 13),
            Text(l10n.profileCurrency, style: labelStyle),
            const SizedBox(height: 7),
            Material(
              color: colors.cardBg,
              shape: RoundedRectangleBorder(
                borderRadius: FinoRadius.all(16),
                side: BorderSide(color: colors.cardBorder),
              ),
              clipBehavior: Clip.antiAlias,
              child: Padding(
                padding: const EdgeInsets.all(1),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (index, currency)
                        in FinoCurrency.values.indexed) ...[
                      if (index > 0)
                        Divider(
                          height: 1,
                          thickness: 1,
                          color: colors.cardBorder,
                        ),
                      _PreferenceOption(
                        token: currency.symbol,
                        title: currency.code,
                        detail: _currencyName(l10n, currency),
                        selected: currency == _currency,
                        onTap: () => setState(() => _currency = currency),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 13),
            Semantics(
              liveRegion: true,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.subtleBg,
                  borderRadius: FinoRadius.all(14),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 9,
                  ),
                  child: Row(
                    spacing: 10,
                    children: [
                      Expanded(
                        child: Text(
                          l10n.profileAmountPreview,
                          style: labelStyle?.copyWith(letterSpacing: 0),
                        ),
                      ),
                      Flexible(
                        child: Text(
                          '$amount ${_currency.symbol}',
                          textAlign: TextAlign.end,
                          style: context.finoText.titleSmall?.copyWith(
                            color: colors.safe,
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.profileCurrencyConversionNote,
              style: context.finoText.labelSmall?.copyWith(
                color: colors.textSecondary,
                height: 1.35,
              ),
            ),
            const SizedBox(height: 11),
            FilledButton.icon(
              onPressed: () => Navigator.of(
                context,
              ).pop(ProfilePreferences(locale: _locale, currency: _currency)),
              icon: const Icon(LucideIcons.check, size: 15),
              label: Text(l10n.profilePreferencesSave),
              style: FilledButton.styleFrom(
                backgroundColor: colors.safe,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 13),
                shape: RoundedRectangleBorder(borderRadius: FinoRadius.all(15)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PreferenceOption extends StatelessWidget {
  const _PreferenceOption({
    required this.token,
    required this.title,
    required this.selected,
    required this.onTap,
    this.detail,
    this.standalone = false,
  });

  final String token;
  final String title;
  final String? detail;
  final bool selected;
  final bool standalone;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.finoColors;
    final detail = this.detail;
    final titleStyle = context.finoText.labelMedium?.copyWith(
      fontSize: 12,
      fontWeight: FontWeight.w800,
    );

    return Semantics(
      checked: selected,
      inMutuallyExclusiveGroup: true,
      child: Material(
        color: selected ? colors.safeBg : colors.cardBg,
        shape: standalone
            ? RoundedRectangleBorder(
                borderRadius: FinoRadius.all(14),
                side: BorderSide(
                  color: selected ? colors.safe : colors.cardBorder,
                ),
              )
            : null,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            constraints: BoxConstraints(minHeight: standalone ? 46 : 43),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            child: Row(
              spacing: 8,
              children: [
                ExcludeSemantics(
                  child: Container(
                    width: 29,
                    height: 29,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: selected ? colors.cardBg : colors.subtleBg,
                      borderRadius: FinoRadius.all(9),
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        token,
                        style: titleStyle?.copyWith(
                          color: selected ? colors.safe : colors.textSecondary,
                          fontSize: standalone ? 9 : 14,
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Wrap(
                    spacing: 7,
                    runSpacing: 2,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(title, style: titleStyle),
                      if (detail != null)
                        Text(
                          detail,
                          style: context.finoText.labelSmall?.copyWith(
                            color: colors.textSecondary,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                    ],
                  ),
                ),
                ExcludeSemantics(
                  child: Container(
                    width: 17,
                    height: 17,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: selected ? colors.safe : Colors.transparent,
                      border: Border.all(
                        color: selected ? colors.safe : colors.cardBorder,
                        width: 1.5,
                      ),
                    ),
                    child: selected
                        ? const Icon(
                            LucideIcons.check,
                            size: 11,
                            color: Colors.white,
                          )
                        : null,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
