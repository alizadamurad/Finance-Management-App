import 'package:finmanage/core/theme/fino_design_tokens.dart';
import 'package:finmanage/core/theme/fino_theme.dart';
import 'package:finmanage/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class HomeBottomNavigation extends StatelessWidget {
  const HomeBottomNavigation({
    super.key,
    required this.onHomeTap,
    required this.onTransactionsTap,
    required this.onQuickAddTap,
    required this.onStatisticsTap,
    required this.onProfileTap,
    this.selectedIndex = 0,
  });

  final VoidCallback onHomeTap;
  final VoidCallback onTransactionsTap;
  final VoidCallback onQuickAddTap;
  final VoidCallback onStatisticsTap;
  final VoidCallback onProfileTap;
  final int selectedIndex;

  @override
  Widget build(BuildContext context) {
    final colors = context.finoColors;
    final l10n = AppLocalizations.of(context);

    return Container(
      height:
          76 +
          (MediaQuery.textScalerOf(context).scale(12) - 12).clamp(
            0.0,
            double.infinity,
          ),
      decoration: BoxDecoration(
        color: colors.cardBg,
        border: Border(top: BorderSide(color: colors.cardBorder)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(6, 8, 6, 18),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _NavigationItem(
                icon: LucideIcons.house,
                label: l10n.navHome,
                selected: selectedIndex == 0,
                onTap: onHomeTap,
              ),
            ),
            Expanded(
              child: _NavigationItem(
                icon: LucideIcons.list,
                label: l10n.navTransactions,
                selected: selectedIndex == 1,
                onTap: onTransactionsTap,
              ),
            ),
            _QuickAddButton(onTap: onQuickAddTap),
            Expanded(
              child: _NavigationItem(
                icon: LucideIcons.chartColumn,
                label: l10n.navStats,
                selected: selectedIndex == 2,
                onTap: onStatisticsTap,
              ),
            ),
            Expanded(
              child: _NavigationItem(
                icon: LucideIcons.user,
                label: l10n.navProfile,
                selected: selectedIndex == 3,
                onTap: onProfileTap,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavigationItem extends StatelessWidget {
  const _NavigationItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.selected = false,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.finoColors;
    final color = selected ? colors.safe : colors.textSecondary;

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkWell(
        onTap: onTap,
        child: SizedBox.expand(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Icon(icon, size: 20, color: color),
              const SizedBox(height: 3),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.finoText.labelMedium?.copyWith(
                  fontSize: 12,
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickAddButton extends StatelessWidget {
  const _QuickAddButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.finoColors;
    final radius = FinoRadius.all(FinoRadius.fab);
    final l10n = AppLocalizations.of(context);

    return Transform.translate(
      offset: const Offset(0, -16),
      child: Tooltip(
        message: l10n.homeQuickAddTooltip,
        child: Material(
          color: Colors.transparent,
          elevation: 6,
          shadowColor: colors.safe.withValues(alpha: 0.35),
          borderRadius: radius,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            borderRadius: radius,
            child: Ink(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                gradient: colors.fabGradient,
                borderRadius: radius,
              ),
              child: const Icon(
                LucideIcons.plus,
                size: 24,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
