import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/subscription_entry.dart';

final subscriptionProvider =
    NotifierProvider<SubscriptionController, List<SubscriptionEntry>>(
      SubscriptionController.new,
    );

class SubscriptionController extends Notifier<List<SubscriptionEntry>> {
  SubscriptionController([this._initialSubscriptions = prototypeSubscriptions]);

  final List<SubscriptionEntry> _initialSubscriptions;

  @override
  List<SubscriptionEntry> build() => _initialSubscriptions;

  void add(SubscriptionEntry subscription) {
    final saved = SubscriptionEntry(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: subscription.name,
      amount: subscription.amount,
      renewDay: subscription.renewDay,
      cycle: subscription.cycle,
      category: subscription.category,
      active: subscription.active,
    );
    state = List.unmodifiable([saved, ...state]);
  }

  void update(SubscriptionEntry updated) {
    state = List.unmodifiable([
      for (final subscription in state)
        if (subscription.id == updated.id) updated else subscription,
    ]);
  }

  void remove(String id) {
    state = List.unmodifiable(
      state.where((subscription) => subscription.id != id),
    );
  }

  void toggle(String id) {
    state = List.unmodifiable([
      for (final subscription in state)
        if (subscription.id == id)
          subscription.copyWith(active: !subscription.active)
        else
          subscription,
    ]);
  }
}
