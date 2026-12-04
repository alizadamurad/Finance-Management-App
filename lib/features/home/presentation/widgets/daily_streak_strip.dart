import 'package:finmanage/core/theme/fino_design_tokens.dart';
import 'package:finmanage/core/theme/fino_theme.dart';
import 'package:finmanage/features/home/data/home_preview_data.dart';
import 'package:finmanage/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class DailyStreakStrip extends StatelessWidget {
  const DailyStreakStrip({super.key, required this.data, required this.onTap});

  final HomePreviewData data;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.finoColors;
    final todayUnderLimit =
        data.dailyLimit > 0 && data.todaySpent <= data.dailyLimit;
    final streak = todayUnderLimit ? data.dailyStreakBeforeToday + 1 : 0;
    final today = DateUtils.dateOnly(data.referenceDate);

    return Material(
      color: colors.subtleBg,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 11, 16, 9),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(
                      color: todayUnderLimit ? colors.warnBg : colors.dangerBg,
                      borderRadius: FinoRadius.all(9),
                    ),
                    child: Icon(
                      todayUnderLimit ? LucideIcons.flame : LucideIcons.shield,
                      size: 14,
                      color: todayUnderLimit ? colors.warn : colors.danger,
                    ),
                  ),
                  const SizedBox(width: 7),
                  Text(
                    todayUnderLimit
                        ? l10n.homeDailyStreak(streak)
                        : l10n.homeDailyStreakBroken,
                    style: context.finoText.labelLarge?.copyWith(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: colors.textPrimary,
                    ),
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      todayUnderLimit
                          ? l10n.homeStreakContinues
                          : l10n.homeStreakRestartTomorrow,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.finoText.labelSmall?.copyWith(
                        fontSize: 10.5,
                        color: colors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        l10n.homeStatistics,
                        style: context.finoText.labelSmall?.copyWith(
                          fontSize: 10.5,
                          color: colors.safe,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(width: 2),
                      Icon(
                        LucideIcons.chevronRight,
                        size: 13,
                        color: colors.safe,
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: List.generate(7, (index) {
                  final date = data.weekStartDate.add(Duration(days: index));
                  final isToday = DateUtils.isSameDay(date, today);
                  final spend = data.weeklySpending[index];
                  final isNoSpend = spend == 0;
                  final isUnder =
                      spend != null && spend > 0 && spend <= data.dailyLimit;
                  final isOver = spend != null && spend > data.dailyLimit;
                  final fill = isNoSpend
                      ? colors.aiBg
                      : isUnder
                      ? colors.safe
                      : isOver
                      ? colors.danger
                      : colors.cardBg;
                  final ink = isNoSpend
                      ? colors.ai
                      : isUnder || isOver
                      ? Colors.white
                      : colors.textSecondary;

                  return Expanded(
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      decoration: BoxDecoration(
                        color: isToday ? colors.cardBg : Colors.transparent,
                        borderRadius: FinoRadius.all(10),
                      ),
                      child: Column(
                        children: [
                          Container(
                            width: 21,
                            height: 21,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: fill,
                              borderRadius: BorderRadius.circular(99),
                              border: Border.all(
                                color: isNoSpend
                                    ? colors.ai
                                    : isUnder
                                    ? colors.safe
                                    : isOver
                                    ? colors.danger
                                    : colors.cardBorder,
                              ),
                            ),
                            child: Text(
                              isNoSpend
                                  ? '0'
                                  : isUnder
                                  ? '✓'
                                  : isOver
                                  ? '!'
                                  : '·',
                              style: context.finoText.labelSmall?.copyWith(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: ink,
                              ),
                            ),
                          ),
                          const SizedBox(height: 3),
                          SizedBox(
                            width: double.infinity,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                isToday
                                    ? l10n.homeTodayShort
                                    : _weekdayLabel(l10n, date.weekday),
                                style: context.finoText.labelSmall?.copyWith(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w700,
                                  color: isToday
                                      ? colors.textPrimary
                                      : colors.textSecondary,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _weekdayLabel(AppLocalizations l10n, int weekday) => switch (weekday) {
  DateTime.monday => l10n.weekdayMondayShort,
  DateTime.tuesday => l10n.weekdayTuesdayShort,
  DateTime.wednesday => l10n.weekdayWednesdayShort,
  DateTime.thursday => l10n.weekdayThursdayShort,
  DateTime.friday => l10n.weekdayFridayShort,
  DateTime.saturday => l10n.weekdaySaturdayShort,
  _ => l10n.weekdaySundayShort,
};
