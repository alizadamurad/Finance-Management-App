import 'package:flutter/foundation.dart';

enum SubscriptionBillingCycle { monthly, yearly, quarterly, weekly }

enum SubscriptionCategory { digital, ai, sport, bill, other }

@immutable
class SubscriptionEntry {
  const SubscriptionEntry({
    required this.id,
    required this.name,
    required this.amount,
    required this.renewDay,
    required this.cycle,
    required this.category,
    this.active = true,
    this.anchorDate,
    this.nextDueOn,
  });

  final String id;
  final String name;
  final double amount;
  final int renewDay;
  final SubscriptionBillingCycle cycle;
  final SubscriptionCategory category;
  final bool active;
  final DateTime? anchorDate;
  final DateTime? nextDueOn;

  double get monthlyEquivalent =>
      amount *
      switch (cycle) {
        SubscriptionBillingCycle.monthly => 1,
        SubscriptionBillingCycle.yearly => 1 / 12,
        SubscriptionBillingCycle.quarterly => 1 / 3,
        SubscriptionBillingCycle.weekly => 52 / 12,
      };

  /// Dates are local calendar days. Always use the original renewal day so
  /// that February's last day never changes a March 31 renewal to March 28.
  DateTime nextRenewal(DateTime reference) =>
      nextDueOn ??
      renewalOnOrAfter(
        reference,
        cycle: cycle,
        renewDay: renewDay,
        start: anchorDate,
      );

  static DateTime renewalOnOrAfter(
    DateTime reference, {
    required SubscriptionBillingCycle cycle,
    required int renewDay,
    DateTime? start,
  }) {
    final today = DateTime(reference.year, reference.month, reference.day);
    if (start != null && today.isBefore(start)) return start;
    if (cycle == SubscriptionBillingCycle.weekly) {
      return DateTime(
        today.year,
        today.month,
        today.day + (start!.weekday - today.weekday) % 7,
      );
    }
    final step = switch (cycle) {
      SubscriptionBillingCycle.yearly => 12,
      SubscriptionBillingCycle.quarterly => 3,
      _ => 1,
    };
    final month =
        today.month + ((start?.month ?? today.month) - today.month) % step;
    DateTime onMonth(int m) {
      final last = DateTime(today.year, m + 1, 0).day;
      return DateTime(today.year, m, renewDay.clamp(1, last));
    }

    final candidate = onMonth(month);
    return candidate.isBefore(today) ? onMonth(month + step) : candidate;
  }

  int daysUntilRenewal(DateTime reference) {
    final next = nextRenewal(reference);
    final days = DateTime.utc(next.year, next.month, next.day)
        .difference(
          DateTime.utc(reference.year, reference.month, reference.day),
        )
        .inDays;
    return days < 0 ? 0 : days;
  }

  SubscriptionEntry copyWith({
    String? name,
    double? amount,
    int? renewDay,
    SubscriptionBillingCycle? cycle,
    SubscriptionCategory? category,
    bool? active,
  }) => SubscriptionEntry(
    id: id,
    name: name ?? this.name,
    amount: amount ?? this.amount,
    renewDay: renewDay ?? this.renewDay,
    cycle: cycle ?? this.cycle,
    category: category ?? this.category,
    active: active ?? this.active,
    anchorDate: anchorDate,
    nextDueOn: (active ?? this.active) && cycle == null && renewDay == null
        ? nextDueOn
        : null,
  );
}

const prototypeSubscriptions = <SubscriptionEntry>[
  SubscriptionEntry(
    id: 's1',
    name: 'Netflix',
    amount: 229,
    renewDay: 12,
    cycle: SubscriptionBillingCycle.monthly,
    category: SubscriptionCategory.digital,
  ),
  SubscriptionEntry(
    id: 's2',
    name: 'Spotify',
    amount: 99,
    renewDay: 29,
    cycle: SubscriptionBillingCycle.monthly,
    category: SubscriptionCategory.digital,
  ),
  SubscriptionEntry(
    id: 's3',
    name: 'ChatGPT Plus',
    amount: 680,
    renewDay: 4,
    cycle: SubscriptionBillingCycle.monthly,
    category: SubscriptionCategory.ai,
  ),
  SubscriptionEntry(
    id: 's4',
    name: 'Spor Salonu',
    amount: 1450,
    renewDay: 1,
    cycle: SubscriptionBillingCycle.monthly,
    category: SubscriptionCategory.sport,
  ),
  SubscriptionEntry(
    id: 's5',
    name: 'Ev İnterneti',
    amount: 520,
    renewDay: 20,
    cycle: SubscriptionBillingCycle.monthly,
    category: SubscriptionCategory.bill,
  ),
  SubscriptionEntry(
    id: 's6',
    name: 'iCloud+',
    amount: 49,
    renewDay: 16,
    cycle: SubscriptionBillingCycle.monthly,
    category: SubscriptionCategory.ai,
  ),
];
