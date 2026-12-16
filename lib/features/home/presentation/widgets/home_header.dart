import 'package:finmanage/features/auth/providers/auth_session_provider.dart';
import 'package:finmanage/features/profile/providers/current_user_provider.dart';
import 'package:finmanage/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/fino_design_tokens.dart';
import '../../../../core/theme/fino_theme.dart';

class HomeHeader extends ConsumerWidget {
  const HomeHeader({
    super.key,
    required this.firstName,
    required this.date,
    this.unreadCount,
    this.onProTap,
    this.onAiCoachTap,
    this.onNotificationsTap,
  });

  final String firstName;
  final DateTime date;
  final int? unreadCount;
  final VoidCallback? onProTap;
  final VoidCallback? onAiCoachTap;
  final VoidCallback? onNotificationsTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.finoColors;
    final textTheme = context.finoText;
    final localeName = Localizations.localeOf(context).toString();
    final formattedDate = DateFormat.yMMMMd(localeName).format(date);
    final signedIn = ref.watch(
      authSessionProvider.select((session) => session.value != null),
    );
    final profileName = signedIn
        ? ref.watch(currentUserProvider.select((user) => user.value?.firstName))
        : null;

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 45),
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  formattedDate,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.labelMedium?.copyWith(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: colors.textSecondary,
                  ),
                ),
                Text(
                  l10n.homeGreeting(profileName ?? firstName),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleLarge?.copyWith(
                    fontSize: 24,
                    height: 1.15,
                    letterSpacing: -0.45,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          _ProButton(onPressed: onProTap),
          const SizedBox(width: 6),
          _HeaderIconButton(
            icon: LucideIcons.sparkles,
            background: colors.aiBg,
            foreground: colors.ai,
            tooltip: l10n.homeAiCoach,
            onPressed: onAiCoachTap,
          ),
          const SizedBox(width: 6),
          _HeaderIconButton(
            icon: LucideIcons.bell,
            background: colors.cardBg,
            foreground: colors.textPrimary,
            borderColor: colors.cardBorder,
            tooltip: l10n.homeNotifications,
            badge: unreadCount,
            onPressed: onNotificationsTap,
          ),
        ],
      ),
    );
  }
}

class _ProButton extends StatelessWidget {
  const _ProButton({required this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.finoColors;
    final l10n = AppLocalizations.of(context);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: FinoRadius.all(12),
        child: Ink(
          height: 30,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [colors.ai, const Color(0xFF8B5CF6)],
            ),
            borderRadius: FinoRadius.all(12),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(LucideIcons.crown, size: 12, color: Colors.white),
              const SizedBox(width: 4),
              Text(
                l10n.homePro,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10.5,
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

class _HeaderIconButton extends StatelessWidget {
  const _HeaderIconButton({
    required this.icon,
    required this.background,
    required this.foreground,
    required this.tooltip,
    required this.onPressed,
    this.borderColor,
    this.badge,
  });

  final IconData icon;
  final Color background;
  final Color foreground;
  final Color? borderColor;
  final String tooltip;
  final int? badge;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: SizedBox(
        width: 36,
        height: 36,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Material(
              color: background,
              shape: RoundedRectangleBorder(
                borderRadius: FinoRadius.all(12),
                side: BorderSide(color: borderColor ?? Colors.transparent),
              ),
              child: InkWell(
                onTap: onPressed,
                borderRadius: FinoRadius.all(12),
                child: SizedBox(
                  width: 36,
                  height: 36,
                  child: Icon(icon, size: 18, color: foreground),
                ),
              ),
            ),
            if (badge case final badge? when badge > 0)
              Positioned(
                top: -4,
                right: -4,
                child: Container(
                  constraints: const BoxConstraints(minWidth: 16),
                  height: 16,
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: context.finoColors.danger,
                    borderRadius: FinoRadius.all(FinoRadius.pill),
                  ),
                  child: Center(
                    child: Text(
                      '$badge',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9.5,
                        fontWeight: FontWeight.w800,
                        height: 1,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
