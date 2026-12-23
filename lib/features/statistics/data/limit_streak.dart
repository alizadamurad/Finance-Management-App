import 'package:finmanage/features/home/data/home_preview_data.dart';

/// Compare recorded calendar days with today's limit. The API provides the
/// current and previous month, but not historical daily limit settings.
class LimitStreak {
  const LimitStreak(this.current, this.best, this.passed, this.days);

  final int current;
  final int best;
  final int passed;
  final int days;

  int get percent => days == 0 ? 0 : (passed * 100 / days).round();

  factory LimitStreak.fromHome(HomePreviewData home) {
    if (home.dailyLimit <= 0) return const LimitStreak(0, 0, 0, 0);
    DateTime day(DateTime d) => DateTime.utc(d.year, d.month, d.day);
    final today = day(home.referenceDate);
    final totals = List.filled(30, 0);
    int? opening;
    var oldest = 0;
    for (final tx in home.transactions) {
      final age = today.difference(day(tx.date)).inDays;
      if (age < 0) continue;
      if (tx.category == TransactionCategory.opening) opening = age;
      if (age > oldest) oldest = age;
      if (age < totals.length && tx.isExpense) {
        totals[age] += (tx.amount * 100).round();
      }
    }
    totals[0] = (home.todaySpent * 100).round();
    final limit = (home.dailyLimit * 100).round();
    final days = ((opening ?? oldest) + 1).clamp(1, totals.length);
    var current = 0;
    var best = 0;
    var passed = 0;
    for (var i = days - 1; i >= 0; i--) {
      if (totals[i] > limit) {
        current = 0;
      } else {
        passed++;
        current++;
        if (current > best) best = current;
      }
    }
    return LimitStreak(current, best, passed, days);
  }
}
