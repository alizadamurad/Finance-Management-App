import 'package:finmanage/core/currency/currency_provider.dart';
import 'package:finmanage/core/theme/fino_theme.dart';
import 'package:finmanage/features/profile/presentation/profile_preferences_sheet.dart';
import 'package:finmanage/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class EntryHeader extends ConsumerWidget {
  const EntryHeader({super.key, this.onBack, this.backEnabled = true});

  final VoidCallback? onBack;
  final bool backEnabled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.finoColors;
    final locale = Localizations.localeOf(context);
    final currency = ref.watch(finoCurrencyProvider);
    final l10n = AppLocalizations.of(context);
    return Row(
      children: [
        if (onBack != null) ...[
          IconButton.outlined(
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            onPressed: backEnabled ? onBack : null,
            icon: const Icon(LucideIcons.arrowLeft, size: 16),
            style: IconButton.styleFrom(
              backgroundColor: colors.cardBg,
              side: BorderSide(color: colors.cardBorder),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(11),
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
        Container(
          width: 35,
          height: 35,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [colors.safe, const Color(0xFF064A3B)],
            ),
            borderRadius: BorderRadius.circular(11),
          ),
          child: const Icon(
            LucideIcons.chartNoAxesColumnIncreasing,
            size: 18,
            color: Colors.white,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            'Fino',
            style: context.finoText.titleLarge?.copyWith(
              fontSize: 19,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(width: 6),
        Tooltip(
          message: l10n.profileRegionalPreferences,
          child: OutlinedButton.icon(
            onPressed: () => showProfilePreferences(context, ref),
            icon: const Icon(LucideIcons.globe, size: 13),
            label: Text(
              '${locale.languageCode.toUpperCase()} · ${currency.code}',
            ),
            style: OutlinedButton.styleFrom(
              backgroundColor: colors.cardBg,
              foregroundColor: colors.textSecondary,
              side: BorderSide(color: colors.cardBorder),
              padding: const EdgeInsets.symmetric(horizontal: 9),
              textStyle: context.finoText.labelSmall?.copyWith(fontSize: 11),
            ),
          ),
        ),
      ],
    );
  }
}

class EntryPrimaryButton extends StatelessWidget {
  const EntryPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;

  @override
  Widget build(BuildContext context) => FilledButton(
    onPressed: onPressed,
    style: FilledButton.styleFrom(
      backgroundColor: const Color(0xFF087256),
      foregroundColor: Colors.white,
      minimumSize: const Size.fromHeight(47),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: 8,
      children: [
        Flexible(child: Text(label, textAlign: TextAlign.center)),
        if (isLoading)
          const SizedBox.square(
            dimension: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        else
          const Icon(LucideIcons.arrowRight, size: 16),
      ],
    ),
  );
}

class EntryNotice extends StatelessWidget {
  const EntryNotice({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 6,
    children: [
      Icon(LucideIcons.shield, size: 14, color: context.finoColors.safe),
      Expanded(
        child: Text(
          message,
          style: context.finoText.labelSmall?.copyWith(
            fontSize: 11,
            color: context.finoColors.textSecondary,
          ),
        ),
      ),
    ],
  );
}
