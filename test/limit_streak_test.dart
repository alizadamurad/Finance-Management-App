import 'package:finmanage/features/home/data/home_preview_data.dart';
import 'package:finmanage/features/statistics/data/limit_streak.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final day = DateTime(2026, 3, 3);
  TransactionPreview entry(int age, double amount, {bool opening = false}) =>
      TransactionPreview(
        date: DateTime(day.year, day.month, day.day - age),
        title: TransactionPreviewTitle.custom,
        category: opening
            ? TransactionCategory.opening
            : TransactionCategory.market,
        time: '10:00',
        amount: amount,
      );
  final home = HomePreviewData.empty(firstName: 'Ada')
      .copyWith(dailyLimit: 10, referenceDate: day, todaySpent: 10);
  test('does not invent 30 successful days for a new account', () {
    final result = LimitStreak.fromHome(
      home.copyWith(transactions: [entry(0, 10)]),
    );
    expect(result.days, 1);
    expect(result.passed, 1);
  });
  test('counts days without spending and respects the opening date', () {
    final result = LimitStreak.fromHome(
      home.copyWith(
        transactions: [
          entry(20, 1),
          entry(6, 350, opening: true),
          entry(0, 10),
        ],
      ),
    );
    expect(result.days, 7);
    expect(result.current, 7);
    expect(result.best, 7);
  });
  test('adds expenses by date to calculate streaks across months', () {
    final result = LimitStreak.fromHome(
      home.copyWith(
        transactions: [
          entry(6, 1),
          entry(2, 9.99),
          entry(2, .02),
          entry(0, 10),
        ],
      ),
    );
    expect(result.current, 2);
    expect(result.best, 4);
    expect(result.passed, 6);
    expect(result.percent, 86);
  });
}
