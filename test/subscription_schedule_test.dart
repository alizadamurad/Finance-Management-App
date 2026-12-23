import 'package:finmanage/features/transactions/data/subscription_entry.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  SubscriptionEntry plan(SubscriptionBillingCycle cycle, [DateTime? anchor]) =>
      SubscriptionEntry(
        id: 'test',
        name: 'Music',
        amount: 12,
        renewDay: anchor?.day ?? 31,
        cycle: cycle,
        category: SubscriptionCategory.digital,
        anchorDate: anchor,
      );

  test('short months and midnight keep the original monthly day', () {
    final p = plan(SubscriptionBillingCycle.monthly);
    expect(p.nextRenewal(DateTime(2027, 2, 1)), DateTime(2027, 2, 28));
    expect(p.daysUntilRenewal(DateTime(2027, 2, 28, 23, 59)), 0);
    expect(p.nextRenewal(DateTime(2027, 3, 1)), DateTime(2027, 3, 31));
    expect(p.daysUntilRenewal(DateTime(2027, 12, 30, 23)), 1);
  });

  test(
    'annual plans keep leap day and quarterly plans keep the original month',
    () {
      final annual = plan(
        SubscriptionBillingCycle.yearly,
        DateTime(2024, 2, 29),
      );
      expect(annual.nextRenewal(DateTime(2027, 1)), DateTime(2027, 2, 28));
      expect(annual.nextRenewal(DateTime(2027, 3)), DateTime(2028, 2, 29));
      final quarterly = plan(
        SubscriptionBillingCycle.quarterly,
        DateTime(2026, 11, 30),
      );
      expect(
        quarterly.nextRenewal(DateTime(2026, 12, 11)),
        DateTime(2027, 2, 28),
      );
      expect(
        quarterly.nextRenewal(DateTime(2027, 3, 2)),
        DateTime(2027, 5, 30),
      );
      expect(quarterly.monthlyEquivalent, 4);
      expect(annual.monthlyEquivalent, 1);
    },
  );

  test(
    'weekly plans start on the chosen day and estimate 52 payments a year',
    () {
      final p = plan(SubscriptionBillingCycle.weekly, DateTime(2026, 12, 30));
      expect(p.daysUntilRenewal(DateTime(2026, 12, 20)), 10);
      expect(p.daysUntilRenewal(DateTime(2026, 12, 31)), 6);
      expect(p.daysUntilRenewal(DateTime(2027, 1, 6)), 0);
      expect(p.monthlyEquivalent, 52);
    },
  );
}
