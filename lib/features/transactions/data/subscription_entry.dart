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
  });

  final String id;
  final String name;
  final double amount;
  final int renewDay;
  final SubscriptionBillingCycle cycle;
  final SubscriptionCategory category;
  final bool active;

  double get monthlyEquivalent =>
      amount *
      switch (cycle) {
        SubscriptionBillingCycle.monthly => 1,
        SubscriptionBillingCycle.yearly => 1 / 12,
        SubscriptionBillingCycle.quarterly => 1 / 3,
        SubscriptionBillingCycle.weekly => 4.33,
      };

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
