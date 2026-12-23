import 'package:finmanage/core/settings/shared_preferences_provider.dart';
import 'package:finmanage/features/debts/presentation/debts_screen.dart';
import 'package:finmanage/features/debts/data/debt.dart';
import 'package:finmanage/core/presentation/fino_bottom_sheet.dart';
import 'package:finmanage/core/currency/currency_provider.dart';
import 'package:finmanage/core/currency/currency_symbol_scope.dart';
import 'package:finmanage/core/formatting/currency_formatter.dart';
import 'package:finmanage/core/theme/fino_design_tokens.dart';
import 'package:finmanage/core/theme/fino_theme.dart';
import 'package:finmanage/core/theme/fino_theme_type.dart';
import 'package:finmanage/core/theme/theme_provider.dart';
import 'package:finmanage/features/auth/providers/auth_session_provider.dart';
import 'package:finmanage/features/home/presentation/widgets/home_card.dart';
import 'package:finmanage/features/home/providers/home_preview_provider.dart';
import 'package:finmanage/features/finance/presentation/sheets/daily_limit_sheet.dart';
import 'package:finmanage/features/finance/presentation/sheets/salary_sheet.dart';
import 'package:finmanage/features/profile/presentation/profile_edit_sheet.dart';
import 'package:finmanage/features/profile/presentation/profile_preferences_sheet.dart';
import 'package:finmanage/features/profile/providers/current_user_provider.dart';
import 'package:finmanage/features/transactions/providers/subscription_provider.dart';
import 'package:finmanage/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({
    super.key,
    required this.onOpenSavingsTap,
    required this.onManageSubscriptionsTap,
    required this.onSignOut,
    required this.initialName,
    required this.initialEmail,
  });

  final VoidCallback onOpenSavingsTap;
  final VoidCallback onManageSubscriptionsTap;
  final VoidCallback onSignOut;
  final String initialName;
  final String initialEmail;

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  late String _name = widget.initialName;
  late String _email = widget.initialEmail;
  String _coachTone = 'analytical';
  final _demoPreferences = <String, bool>{};

  bool _preference(String? userId, String key) {
    if (userId == null) return _demoPreferences[key] ?? true;
    return ref
            .read(sharedPreferencesProvider)
            .getBool('notifications.$userId.$key') ??
        true;
  }

  Future<void> _setPreference(String? userId, String key, bool value) async {
    if (userId == null) {
      setState(() => _demoPreferences[key] = value);
      return;
    }
    final preferences = ref.read(sharedPreferencesProvider);
    try {
      final saved = preferences.setBool('notifications.$userId.$key', value);
      setState(() {});
      if (!await saved) throw StateError('Preference write failed');
    } catch (_) {
      // The preferences cache is updated before the platform write succeeds.
      try {
        await preferences.reload();
      } on Exception {
        // Report the original write error even if storage is still unavailable.
      }
      if (!mounted) return;
      setState(() {});
      _showMessage(AppLocalizations.of(context).financeWriteFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.finoColors;
    final theme = ref.watch(finoThemeProvider);
    final data = ref.watch(homePreviewProvider);
    final subscriptionEntries = ref.watch(subscriptionProvider);
    final activeSubscriptions = subscriptionEntries.where(
      (subscription) => subscription.active,
    );
    final locale = Localizations.localeOf(context);
    final currency = ref.watch(finoCurrencyProvider);
    final symbol = CurrencySymbolScope.of(context);
    final signedIn = ref.watch(
      authSessionProvider.select((session) => session.value != null),
    );
    final user = signedIn ? ref.watch(currentUserProvider).value : null;
    final savedSalary = user?.salary;
    final userId = data.isDemo ? null : user?.id;
    final name = user?.name ?? _name;
    final email = user?.email ?? _email;
    final initials = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => String.fromCharCode(part.runes.first).toUpperCase())
        .join();
    final salary = CurrencyFormatter.format(
      savedSalary?.amount ?? data.monthlySalary,
      locale: locale,
      symbol: symbol,
    );
    final dailyLimit = CurrencyFormatter.format(
      data.dailyLimit,
      locale: locale,
      symbol: symbol,
    );
    final subscriptionSummary = subscriptionEntries.isEmpty
        ? l10n.homeNoSubscriptions
        : activeSubscriptions.isEmpty
        ? l10n.homeNoActiveSubscriptions
        : l10n.profileSubscriptionValue(
            activeSubscriptions.length,
            CurrencyFormatter.format(
              activeSubscriptions.fold<double>(
                0,
                (total, subscription) => total + subscription.monthlyEquivalent,
              ),
              locale: locale,
              symbol: symbol,
            ),
          );
    final savings = CurrencyFormatter.format(
      data.totalSavings,
      locale: locale,
      symbol: symbol,
    );

    return Scaffold(
      backgroundColor: colors.bg,
      body: SafeArea(
        bottom: false,
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            Text(
              l10n.profileTitle,
              style: context.finoText.titleLarge?.copyWith(
                fontSize: 20,
                letterSpacing: -0.4,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 14),
            _UserProfileCard(
              name: name,
              email: email,
              initials: initials,
              onEdit: () => _editProfile(name, email, signedIn: signedIn),
            ),
            const SizedBox(height: 14),
            _PremiumBanner(onTap: () => _showPreviewMessage()),
            const SizedBox(height: 16),
            _SectionHeading(title: l10n.profileAppearance),
            _ThemePicker(
              activeTheme: theme,
              onSelect: (selectedTheme) =>
                  ref.read(finoThemeProvider.notifier).setTheme(selectedTheme),
            ),
            const SizedBox(height: 16),
            _SectionHeading(title: l10n.profileSettings),
            _ProfileMenuCard(
              rows: [
                _ProfileMenuItem(
                  icon: LucideIcons.globe,
                  title: l10n.profileRegionalPreferences,
                  subtitle:
                      '${profileLanguageLabel(l10n, locale)} · ${currency.displayLabel}',
                  onTap: _editPreferences,
                ),
              ],
            ),
            const SizedBox(height: 16),
            _SectionHeading(title: l10n.profileFinancial),
            _ProfileMenuCard(
              rows: [
                _ProfileMenuItem(
                  icon: LucideIcons.wallet,
                  title: l10n.profileSalary,
                  subtitle:
                      !(savedSalary?.repeatsMonthly ?? data.salaryAutoRepeat)
                      ? '$salary · ${l10n.payPaused}'
                      : l10n.profileSalaryValue(
                          salary,
                          savedSalary?.payday ?? data.salaryDay,
                        ),
                  onTap: () =>
                      showSalarySheet(context, ref, savedSalary: savedSalary),
                ),
                _ProfileMenuItem(
                  icon: LucideIcons.slidersHorizontal,
                  title: l10n.profileDailyLimit,
                  subtitle: dailyLimit,
                  onTap: () => showDailyLimitSheet(context, ref),
                ),
                _ProfileMenuItem(
                  icon: LucideIcons.repeat,
                  title: l10n.profileSubscriptions,
                  subtitle: subscriptionSummary,
                  onTap: widget.onManageSubscriptionsTap,
                ),
                _ProfileMenuItem(
                  icon: LucideIcons.piggyBank,
                  title: l10n.profileSavings,
                  subtitle: l10n.profileActiveGoals(
                    data.savingsGoals.length,
                    savings,
                  ),
                  onTap: widget.onOpenSavingsTap,
                ),
                _ProfileMenuItem(
                  icon: LucideIcons.receipt,
                  title: l10n.debtTitle,
                  subtitle: CurrencyFormatter.format(
                    data.debtList().outstanding,
                    locale: locale,
                    symbol: symbol,
                  ),
                  onTap: () => openDebts(context),
                ),
                _ProfileCoachTone(
                  selectedTone: _coachTone,
                  onToneSelected: (tone) => setState(() => _coachTone = tone),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _SectionHeading(title: l10n.profileNotificationsSecurity),
            _ProfileMenuCard(
              rows: [
                _ProfileToggleItem(
                  title: l10n.profileLimitAlerts,
                  subtitle: l10n.profileLimitAlertsSubtitle,
                  value: _preference(userId, 'limitAlerts'),
                  onChanged: (value) =>
                      _setPreference(userId, 'limitAlerts', value),
                ),
                _ProfileToggleItem(
                  title: l10n.profileSubscriptionReminders,
                  subtitle: l10n.profileSubscriptionRemindersSubtitle,
                  value: _preference(userId, 'subscriptionReminders'),
                  onChanged: (value) =>
                      _setPreference(userId, 'subscriptionReminders', value),
                ),
                _ProfileToggleItem(
                  title: l10n.profileWeeklyAi,
                  subtitle: l10n.profileWeeklyAiSubtitle,
                  value: _preference(userId, 'weeklySummary'),
                  onChanged: (value) =>
                      _setPreference(userId, 'weeklySummary', value),
                ),
                _ProfileToggleItem(
                  title: l10n.profileFaceId,
                  subtitle: l10n.profileFaceIdSubtitle,
                  value: false,
                  onChanged: null,
                ),
              ],
            ),
            const SizedBox(height: 16),
            _SectionHeading(title: l10n.profileDataLegal),
            _ProfileMenuCard(
              rows: [
                _ExportDataItem(onExport: _showPreviewMessage),
                _ProfileMenuItem(
                  icon: LucideIcons.fileText,
                  title: l10n.profileTerms,
                  onTap: _showPreviewMessage,
                ),
                _ProfileMenuItem(
                  icon: LucideIcons.shield,
                  title: l10n.profilePrivacy,
                  onTap: _showPreviewMessage,
                ),
                _ProfileMenuItem(
                  icon: LucideIcons.fileText,
                  title: l10n.profileKvkk,
                  onTap: _showPreviewMessage,
                ),
                _ProfileMenuItem(
                  icon: LucideIcons.helpCircle,
                  title: l10n.profileHelp,
                  subtitle: '7/24',
                  onTap: _showPreviewMessage,
                ),
              ],
            ),
            const SizedBox(height: 16),
            _LogoutButton(onTap: widget.onSignOut),
            const SizedBox(height: 12),
            Center(
              child: Text(
                l10n.profileFooter,
                style: context.finoText.labelSmall?.copyWith(
                  color: colors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _editProfile(
    String name,
    String email, {
    required bool signedIn,
  }) async {
    final result = await showFinoBottomSheet<ProfileEditResult>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ProfileEditSheet(
        name: name,
        email: email,
        onSaveName: signedIn
            ? ref.read(currentUserProvider.notifier).saveName
            : null,
      ),
    );
    if (!mounted || result == null) return;

    if (!signedIn) {
      setState(() {
        _name = result.name;
        _email = result.email;
      });
    }
    _showMessage(AppLocalizations.of(context).profileEditSaved);
  }

  Future<void> _editPreferences() async {
    final saved = await showProfilePreferences(context, ref);
    if (!mounted || !saved) return;
    _showMessage(AppLocalizations.of(context).profilePreferencesSaved);
  }

  void _showPreviewMessage() =>
      _showMessage(AppLocalizations.of(context).homePreviewOnlyMessage);

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

class _UserProfileCard extends StatelessWidget {
  const _UserProfileCard({
    required this.name,
    required this.email,
    required this.initials,
    required this.onEdit,
  });

  final String name;
  final String email;
  final String initials;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.finoColors;
    return HomeCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: colors.fabGradient,
              borderRadius: FinoRadius.all(16),
            ),
            child: Text(
              initials,
              style: context.finoText.titleSmall?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.finoText.titleSmall?.copyWith(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 5),
                    _StatusPill(label: l10n.profileFree),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  email,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.finoText.labelSmall?.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          _SecondaryAction(label: l10n.profileEdit, onTap: onEdit),
        ],
      ),
    );
  }
}

class _PremiumBanner extends StatelessWidget {
  const _PremiumBanner({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Material(
      borderRadius: FinoRadius.all(FinoRadius.wrappedCard),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Ink(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            gradient: context.finoColors.wrappedGradient,
            borderRadius: FinoRadius.all(FinoRadius.wrappedCard),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          LucideIcons.crown,
                          size: 13,
                          color: Color(0xFFFCD34D),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'FINO PREMIUM',
                          style: context.finoText.labelSmall?.copyWith(
                            color: const Color(0xFFFCD34D),
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      l10n.profilePremiumTitle,
                      style: context.finoText.titleSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.profilePremiumSubtitle,
                      style: context.finoText.labelSmall?.copyWith(
                        color: const Color(0xFFE0E7FF),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: FinoRadius.all(12),
                ),
                child: Text(
                  l10n.profilePremiumAction,
                  style: context.finoText.labelMedium?.copyWith(
                    color: const Color(0xFF0F172A),
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: 4, bottom: 7),
    child: Text(
      title.toUpperCase(),
      style: context.finoText.labelSmall?.copyWith(
        color: context.finoColors.textSecondary,
        letterSpacing: 0.65,
        fontWeight: FontWeight.w800,
      ),
    ),
  );
}

class _ThemePicker extends StatelessWidget {
  const _ThemePicker({required this.activeTheme, required this.onSelect});

  final FinoThemeType activeTheme;
  final ValueChanged<FinoThemeType> onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.finoColors;
    return HomeCard(
      padding: const EdgeInsets.all(10),
      child: Row(
        children: FinoThemeType.values.map((theme) {
          final selected = activeTheme == theme;
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.all(3),
              child: InkWell(
                onTap: () => onSelect(theme),
                borderRadius: BorderRadius.circular(16),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  constraints: const BoxConstraints(minHeight: 80),
                  padding: const EdgeInsets.fromLTRB(6, 10, 6, 8),
                  decoration: BoxDecoration(
                    color: selected ? colors.safeBg : colors.subtleBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: selected ? colors.safe : colors.cardBorder,
                      width: selected ? 1.5 : 1,
                    ),
                  ),
                  child: Stack(
                    children: [
                      if (selected)
                        Align(
                          alignment: Alignment.topRight,
                          child: Container(
                            width: 16,
                            height: 16,
                            decoration: BoxDecoration(
                              color: colors.safe,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              LucideIcons.check,
                              size: 10,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                color: theme.previewBackground,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: theme.previewCard == Colors.white
                                      ? colors.cardBorder
                                      : theme.previewCard,
                                ),
                              ),
                              alignment: Alignment.center,
                              child: Container(
                                width: 14,
                                height: 14,
                                decoration: BoxDecoration(
                                  color: theme.previewAccent,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              _themeLabel(l10n, theme),
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: context.finoText.labelSmall?.copyWith(
                                fontSize: 9.5,
                                height: 1.2,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  String _themeLabel(AppLocalizations l10n, FinoThemeType theme) =>
      switch (theme) {
        FinoThemeType.emeraldLight => l10n.themeEmerald,
        FinoThemeType.midnightDark => l10n.themeMidnight,
        FinoThemeType.warmMinimal => l10n.themeWarm,
      };
}

class _ProfileMenuItem extends StatelessWidget {
  const _ProfileMenuItem({
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.finoColors;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Icon(icon, size: 16, color: colors.textSecondary),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.finoText.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            if (subtitle != null) ...[
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  subtitle!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.right,
                  style: context.finoText.labelSmall?.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ),
            ],
            const SizedBox(width: 4),
            Icon(
              LucideIcons.chevronRight,
              size: 15,
              color: colors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileMenuCard extends StatelessWidget {
  const _ProfileMenuCard({required this.rows});

  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    final colors = context.finoColors;
    return HomeCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (var index = 0; index < rows.length; index++) ...[
            rows[index],
            if (index < rows.length - 1)
              Divider(height: 1, thickness: 1, color: colors.cardBorder),
          ],
        ],
      ),
    );
  }
}

class _ProfileToggleItem extends StatelessWidget {
  const _ProfileToggleItem({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 9, 10, 9),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: context.finoText.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: context.finoText.labelSmall?.copyWith(
                    color: context.finoColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Switch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}

class _ProfileCoachTone extends StatelessWidget {
  const _ProfileCoachTone({
    required this.selectedTone,
    required this.onToneSelected,
  });

  final String selectedTone;
  final ValueChanged<String> onToneSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.finoColors;
    final tones = {
      'supportive': l10n.profileToneSupportive,
      'analytical': l10n.profileToneAnalytical,
      'strict': l10n.profileToneStrict,
    };

    return Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(LucideIcons.sparkles, size: 15, color: colors.ai),
              const SizedBox(width: 7),
              Text(
                l10n.profileCoachTone,
                style: context.finoText.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          Row(
            children: tones.entries.map((entry) {
              final selected = selectedTone == entry.key;
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: InkWell(
                    onTap: () => onToneSelected(entry.key),
                    borderRadius: BorderRadius.circular(11),
                    child: Container(
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: selected ? colors.ai : colors.subtleBg,
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: Text(
                        entry.value,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.finoText.labelSmall?.copyWith(
                          color: selected ? Colors.white : colors.textSecondary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _ExportDataItem extends StatelessWidget {
  const _ExportDataItem({required this.onExport});

  final VoidCallback onExport;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      child: Row(
        children: [
          Icon(
            LucideIcons.download,
            size: 16,
            color: context.finoColors.textSecondary,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              l10n.profileExportData,
              style: context.finoText.bodyMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          _SmallExportButton(label: 'CSV', onTap: onExport),
          const SizedBox(width: 6),
          _SmallExportButton(label: 'PDF', onTap: onExport),
        ],
      ),
    );
  }
}

class _SmallExportButton extends StatelessWidget {
  const _SmallExportButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.finoColors;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: colors.subtleBg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: colors.cardBorder),
        ),
        child: Text(
          label,
          style: context.finoText.labelSmall?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

class _LogoutButton extends StatelessWidget {
  const _LogoutButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.finoColors;
    return Material(
      color: colors.dangerBg,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 13),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(LucideIcons.logOut, size: 16, color: colors.danger),
              const SizedBox(width: 8),
              Text(
                AppLocalizations.of(context).profileLogout,
                style: context.finoText.labelLarge?.copyWith(
                  color: colors.danger,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.finoColors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: colors.subtleBg,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        label,
        style: context.finoText.labelSmall?.copyWith(
          color: colors.textSecondary,
          fontSize: 9,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _SecondaryAction extends StatelessWidget {
  const _SecondaryAction({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.finoColors;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
        decoration: BoxDecoration(
          color: colors.subtleBg,
          border: Border.all(color: colors.cardBorder),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          label,
          style: context.finoText.labelSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
