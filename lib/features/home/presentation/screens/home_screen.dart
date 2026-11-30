import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/fino_colors.dart';
import '../../../../core/theme/fino_design_tokens.dart';
import '../../../../core/theme/fino_theme.dart';
import '../../data/home_preview_data.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.finoColors;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: colors.bg,
        statusBarIconBrightness: context.isDarkTheme
            ? Brightness.light
            : Brightness.dark,
        systemNavigationBarColor: colors.cardBg,
        systemNavigationBarIconBrightness: context.isDarkTheme
            ? Brightness.light
            : Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: colors.bg,
        body: SafeArea(
          bottom: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            children: const [
              _GreetingHeader(),
              SizedBox(height: 14),
              _DailyLimitCard(),
              SizedBox(height: 14),
              _MonthlySummaryStrip(),
              SizedBox(height: 14),
              _SavingsGoalsCard(),
              SizedBox(height: 14),
              _SubscriptionsCard(),
              SizedBox(height: 14),
              _RecentTransactionsSection(),
            ],
          ),
        ),
        bottomNavigationBar: const _HomeBottomNavigation(),
      ),
    );
  }
}

class _GreetingHeader extends StatelessWidget {
  const _GreetingHeader();

  @override
  Widget build(BuildContext context) {
    final colors = context.finoColors;
    final textTheme = context.finoText;

    return SizedBox(
      height: 38,
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  HomePreviewData.referenceDate,
                  style: textTheme.labelMedium?.copyWith(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: colors.textSecondary,
                  ),
                ),
                Text(
                  'Merhaba, ${HomePreviewData.userFirstName}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleLarge?.copyWith(
                    fontSize: 19,
                    height: 1.15,
                    letterSpacing: -0.45,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          const _ProButton(),
          const SizedBox(width: 6),
          _HeaderIconButton(
            icon: LucideIcons.sparkles,
            background: colors.aiBg,
            foreground: colors.ai,
            tooltip: 'AI Koç',
          ),
          const SizedBox(width: 6),
          _HeaderIconButton(
            icon: LucideIcons.bell,
            background: colors.cardBg,
            foreground: colors.textPrimary,
            borderColor: colors.cardBorder,
            tooltip: 'Bildirimler',
            badge: HomePreviewData.unreadNotificationCount,
          ),
        ],
      ),
    );
  }
}

class _ProButton extends StatelessWidget {
  const _ProButton();

  @override
  Widget build(BuildContext context) {
    final colors = context.finoColors;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {},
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
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(LucideIcons.crown, size: 12, color: Colors.white),
              SizedBox(width: 4),
              Text(
                'PRO',
                style: TextStyle(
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
    this.borderColor,
    this.badge,
  });

  final IconData icon;
  final Color background;
  final Color foreground;
  final Color? borderColor;
  final String tooltip;
  final int? badge;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: background,
        shape: RoundedRectangleBorder(
          borderRadius: FinoRadius.all(12),
          side: BorderSide(color: borderColor ?? Colors.transparent),
        ),
        child: InkWell(
          onTap: () {},
          borderRadius: FinoRadius.all(12),
          child: SizedBox(
            width: 36,
            height: 36,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                Icon(icon, size: 18, color: foreground),
                if (badge != null && badge! > 0)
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DailyLimitCard extends StatelessWidget {
  const _DailyLimitCard();

  static const _todaySpent = 530.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.finoColors;
    final textTheme = context.finoText;
    final ratio = _todaySpent / HomePreviewData.dailyLimit;
    final statusColor = colors.limitStatusColor(ratio);
    final statusBackground = colors.limitStatusBg(ratio);
    final remaining = HomePreviewData.dailyLimit - _todaySpent;

    return _CardSurface(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              Flexible(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(
                        'Günlük Harcama Limiti',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.labelLarge?.copyWith(
                          fontSize: 12,
                          color: colors.textSecondary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: statusBackground,
                          borderRadius: FinoRadius.all(FinoRadius.pill),
                        ),
                        child: Text(
                          'Güvenli Bölge',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.labelSmall?.copyWith(
                            fontSize: 10,
                            color: statusColor,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              _AdjustLimitButton(colors: colors),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Bugün Kalan Güvenli Tutar',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.labelSmall?.copyWith(
                        fontSize: 11,
                        color: colors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      _money(remaining),
                      maxLines: 1,
                      style: textTheme.headlineMedium?.copyWith(
                        fontSize: 28,
                        height: 1.15,
                        letterSpacing: -0.6,
                        fontWeight: FontWeight.w800,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '%${(ratio * 100).round()}',
                    style: textTheme.titleSmall?.copyWith(
                      color: statusColor,
                      fontWeight: FontWeight.w800,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${_money(_todaySpent)} / ${_money(HomePreviewData.dailyLimit)}',
                    style: textTheme.labelSmall?.copyWith(
                      fontSize: 10.5,
                      color: colors.textSecondary,
                      fontWeight: FontWeight.w600,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: FinoRadius.all(FinoRadius.pill),
            child: LinearProgressIndicator(
              value: ratio.clamp(0, 1).toDouble(),
              minHeight: 10,
              backgroundColor: colors.subtleBg,
              valueColor: AlwaysStoppedAnimation(statusColor),
            ),
          ),
        ],
      ),
    );
  }
}

class _AdjustLimitButton extends StatelessWidget {
  const _AdjustLimitButton({required this.colors});

  final FinoColors colors;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: colors.subtleBg,
      borderRadius: FinoRadius.all(10),
      child: InkWell(
        onTap: () {},
        borderRadius: FinoRadius.all(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                LucideIcons.slidersHorizontal,
                size: 12,
                color: colors.textPrimary,
              ),
              const SizedBox(width: 4),
              Text(
                'Ayarla',
                style: context.finoText.labelMedium?.copyWith(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MonthlySummaryStrip extends StatelessWidget {
  const _MonthlySummaryStrip();

  @override
  Widget build(BuildContext context) {
    final colors = context.finoColors;

    return Row(
      children: [
        Expanded(
          child: _SummaryCard(
            label: 'Gelir',
            value: _money(HomePreviewData.monthlyIncome),
            valueColor: colors.safe,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _SummaryCard(
            label: 'Gider',
            value: _money(
              HomePreviewData.monthlyExpenses +
                  HomePreviewData.monthlySubscriptions,
            ),
            valueColor: colors.danger,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _SummaryCard(
            label: 'Kalan Bütçe',
            value: _money(HomePreviewData.monthlyBalance),
          ),
        ),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.finoColors;
    final textTheme = context.finoText;

    return _CardSurface(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.labelSmall?.copyWith(
              fontSize: 10.5,
              color: colors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              maxLines: 1,
              style: textTheme.titleSmall?.copyWith(
                fontSize: 13,
                color: valueColor ?? colors.textPrimary,
                fontWeight: FontWeight.w800,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SavingsGoalsCard extends StatelessWidget {
  const _SavingsGoalsCard();

  @override
  Widget build(BuildContext context) {
    final colors = context.finoColors;
    final textTheme = context.finoText;
    final previewGoals = HomePreviewData.goals.take(2);

    return _CardSurface(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Birikim Hedeflerim',
                      style: textTheme.titleSmall?.copyWith(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Toplam ${_money(HomePreviewData.totalSavings)} • ${HomePreviewData.goals.length} hesap',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.labelSmall?.copyWith(
                        fontSize: 11,
                        color: colors.textSecondary,
                        fontWeight: FontWeight.w600,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              _SmallTextButton(
                label: '+ Yeni',
                color: colors.safe,
                backgroundColor: colors.safeBg,
              ),
              const SizedBox(width: 6),
              _SmallTextButton(
                label: 'Tümü',
                color: colors.textSecondary,
                icon: LucideIcons.chevronRight,
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (var index = 0; index < previewGoals.length; index++) ...[
            _SavingsGoalTile(goal: previewGoals.elementAt(index)),
            if (index < previewGoals.length - 1) const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}

class _SmallTextButton extends StatelessWidget {
  const _SmallTextButton({
    required this.label,
    required this.color,
    this.backgroundColor,
    this.icon,
  });

  final String label;
  final Color color;
  final Color? backgroundColor;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: backgroundColor ?? Colors.transparent,
      borderRadius: FinoRadius.all(9),
      child: InkWell(
        onTap: () {},
        borderRadius: FinoRadius.all(9),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: context.finoText.labelMedium?.copyWith(
                  fontSize: 11.5,
                  color: color,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (icon != null) ...[
                const SizedBox(width: 1),
                Icon(icon, size: 14, color: color),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _SavingsGoalTile extends StatelessWidget {
  const _SavingsGoalTile({required this.goal});

  final SavingsGoalPreview goal;

  @override
  Widget build(BuildContext context) {
    final colors = context.finoColors;
    final textTheme = context.finoText;

    return Material(
      color: colors.subtleBg,
      borderRadius: FinoRadius.all(16),
      child: InkWell(
        onTap: () {},
        borderRadius: FinoRadius.all(16),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: goal.iconColor.withValues(alpha: 0.12),
                      borderRadius: FinoRadius.all(11),
                    ),
                    child: Icon(goal.icon, size: 14, color: goal.iconColor),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      goal.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.labelLarge?.copyWith(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '%${goal.progressPercent}',
                    style: textTheme.labelMedium?.copyWith(
                      fontSize: 11.5,
                      color: colors.safe,
                      fontWeight: FontWeight.w800,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: FinoRadius.all(FinoRadius.pill),
                child: LinearProgressIndicator(
                  value: goal.progress,
                  minHeight: 6,
                  backgroundColor: colors.cardBorder,
                  valueColor: AlwaysStoppedAnimation(goal.iconColor),
                ),
              ),
              const SizedBox(height: 5),
              Row(
                children: [
                  Text(
                    _money(goal.saved),
                    style: textTheme.labelSmall?.copyWith(
                      fontSize: 10.5,
                      color: colors.textSecondary,
                      fontWeight: FontWeight.w600,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  const Spacer(),
                  Text(
                    'Hedef: ${_money(goal.target)}',
                    style: textTheme.labelSmall?.copyWith(
                      fontSize: 10.5,
                      color: colors.textSecondary,
                      fontWeight: FontWeight.w600,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SubscriptionsCard extends StatelessWidget {
  const _SubscriptionsCard();

  @override
  Widget build(BuildContext context) {
    final colors = context.finoColors;
    final textTheme = context.finoText;

    return _CardSurface(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: colors.aiBg,
              borderRadius: FinoRadius.all(16),
            ),
            child: Icon(LucideIcons.repeat, size: 18, color: colors.ai),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Abonelikler • ${_money(HomePreviewData.monthlySubscriptions)}/ay',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.labelLarge?.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${HomePreviewData.nextSubscriptionName} • ${HomePreviewData.nextSubscriptionDays} gün kaldı (${_money(HomePreviewData.nextSubscriptionAmount)})',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.labelSmall?.copyWith(
                    fontSize: 11,
                    color: colors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Material(
            color: colors.subtleBg,
            borderRadius: FinoRadius.all(12),
            child: InkWell(
              onTap: () {},
              borderRadius: FinoRadius.all(12),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Yönet',
                      style: textTheme.labelMedium?.copyWith(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 1),
                    const Icon(LucideIcons.chevronRight, size: 13),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RecentTransactionsSection extends StatelessWidget {
  const _RecentTransactionsSection();

  @override
  Widget build(BuildContext context) {
    final colors = context.finoColors;
    final textTheme = context.finoText;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Son İşlemler',
                  style: textTheme.titleSmall?.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Text(
                'Tümünü Gör',
                style: textTheme.labelMedium?.copyWith(
                  fontSize: 11.5,
                  color: colors.safe,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        _CardSurface(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              for (
                var index = 0;
                index < HomePreviewData.transactions.length;
                index++
              ) ...[
                _TransactionRow(
                  transaction: HomePreviewData.transactions[index],
                ),
                if (index < HomePreviewData.transactions.length - 1)
                  Divider(
                    height: 1,
                    thickness: 1,
                    endIndent: 0,
                    color: colors.cardBorder,
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _TransactionRow extends StatelessWidget {
  const _TransactionRow({required this.transaction});

  final TransactionPreview transaction;

  @override
  Widget build(BuildContext context) {
    final colors = context.finoColors;
    final textTheme = context.finoText;

    return InkWell(
      onTap: () {},
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: transaction.categoryColor.withValues(alpha: 0.12),
                borderRadius: FinoRadius.all(16),
              ),
              child: Icon(
                transaction.categoryIcon,
                size: 18,
                color: transaction.categoryColor,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    transaction.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodyMedium?.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${transaction.categoryLabel} · ${transaction.dateLabel}, ${transaction.timeLabel}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.labelSmall?.copyWith(
                      fontSize: 11,
                      color: colors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Text(
              '-${_money(transaction.amount)}',
              style: textTheme.titleSmall?.copyWith(
                fontSize: 13.5,
                fontWeight: FontWeight.w800,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CardSurface extends StatelessWidget {
  const _CardSurface({required this.child, required this.padding});

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final colors = context.finoColors;
    final radius = FinoRadius.all(FinoRadius.card);

    return Material(
      color: colors.cardBg,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: colors.cardBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(padding: padding, child: child),
    );
  }
}

class _HomeBottomNavigation extends StatelessWidget {
  const _HomeBottomNavigation();

  @override
  Widget build(BuildContext context) {
    final colors = context.finoColors;

    return Container(
      height: 76,
      decoration: BoxDecoration(
        color: colors.cardBg,
        border: Border(top: BorderSide(color: colors.cardBorder)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(6, 8, 6, 18),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Expanded(
              child: _NavigationItem(
                icon: LucideIcons.house,
                label: 'Ana Sayfa',
                selected: true,
              ),
            ),
            Expanded(
              child: _NavigationItem(icon: LucideIcons.list, label: 'İşlemler'),
            ),
            Expanded(child: _QuickAddButton()),
            Expanded(
              child: _NavigationItem(
                icon: LucideIcons.chartColumn,
                label: 'İstatistik',
              ),
            ),
            Expanded(
              child: _NavigationItem(icon: LucideIcons.user, label: 'Profil'),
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
    this.selected = false,
  });

  final IconData icon;
  final String label;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final colors = context.finoColors;
    final color = selected ? colors.safe : colors.textSecondary;

    return Column(
      children: [
        Icon(icon, size: 20, color: color),
        const SizedBox(height: 3),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.finoText.labelMedium?.copyWith(
            fontSize: 10.5,
            color: color,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _QuickAddButton extends StatelessWidget {
  const _QuickAddButton();

  @override
  Widget build(BuildContext context) {
    final colors = context.finoColors;
    final radius = FinoRadius.all(FinoRadius.fab);

    return Transform.translate(
      offset: const Offset(0, -16),
      child: Tooltip(
        message: 'Hızlı Harcama Ekle',
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {},
            borderRadius: radius,
            child: Ink(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                gradient: colors.fabGradient,
                borderRadius: radius,
                boxShadow: [
                  BoxShadow(
                    color: colors.safe.withValues(alpha: 0.45),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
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

String _money(num amount) =>
    '${NumberFormat.decimalPattern('tr_TR').format(amount.round())} ${HomePreviewData.currencySymbol}';
