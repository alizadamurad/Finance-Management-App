import 'package:finmanage/features/finance/data/finance_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/subscription_entry.dart';

final subscriptionProvider =
    NotifierProvider<SubscriptionController, List<SubscriptionEntry>>(
      SubscriptionController.new,
    );

class SubscriptionController extends Notifier<List<SubscriptionEntry>> {
  SubscriptionController([
    this._initial = prototypeSubscriptions,
    this._repository,
  ]);

  final List<SubscriptionEntry> _initial;
  final FinanceRepository? _repository;
  final _pending = <String>{};
  int _revision = 0;
  int get revision => _revision;

  @override
  List<SubscriptionEntry> build() => List.unmodifiable(_initial);

  void applyRefresh(List<SubscriptionEntry> plans, int revision) {
    if (_pending.isNotEmpty || revision != _revision) return;
    state = List.unmodifiable(plans);
  }

  Future<void> _write(
    String id,
    Future<SubscriptionEntry?> Function() request,
  ) async {
    if (!_pending.add(id)) {
      throw const FormatException('Subscription write pending');
    }
    _revision++;
    try {
      final saved = await request();
      if (!ref.mounted) return;
      final items = state.toList();
      final index = items.indexWhere((item) => item.id == id);
      if (saved == null) {
        if (index >= 0) items.removeAt(index);
      } else if (index < 0) {
        items.insert(0, saved);
      } else {
        items[index] = saved;
      }
      state = List.unmodifiable(items);
    } finally {
      _pending.remove(id);
      _revision++;
    }
  }

  Future<void> save(SubscriptionEntry plan, {required bool create}) => _write(
    plan.id,
    () async => _repository == null
        ? plan
        : await _repository.saveSubscription(plan, create: create),
  );

  Future<void> remove(String id) => _write(id, () async {
    await _repository?.removeSubscription(id);
    return null;
  });

  Future<void> toggle(SubscriptionEntry plan) => _write(
    plan.id,
    () async => _repository == null
        ? plan.copyWith(active: !plan.active)
        : await _repository.setSubscriptionActive(plan.id, !plan.active),
  );
}
