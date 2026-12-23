part of 'finance_repository.dart';

SavingsGoalPreview _goal(Map<String, dynamic> row) {
  final option = GoalIcon.values.byName(row['iconKey'] as String);
  final target = (row['targetMinor'] as int) / 100;
  return SavingsGoalPreview(
    id: row['id'] as String,
    customName: row['title'] as String,
    kind: option.kind,
    color: option.color,
    icon: option.icon,
    target: target,
    saved: (row['savedMinor'] as int) / 100,
    completed: row['completed'] as bool,
    monthlyPace: (target / 24).clamp(3000, double.infinity),
  );
}

Debt _debt(Map<String, dynamic> row) => Debt(
  id: row['id'] as String,
  title: row['title'] as String,
  receivable: row['receivable'] as bool,
  total: (row['totalMinor'] as int) / 100,
  paid: (row['paidMinor'] as int) / 100,
  due: DateTime.parse(row['dueDate'] as String),
);

SubscriptionEntry _subscription(Map<String, dynamic> row) => SubscriptionEntry(
  id: row['id'] as String,
  name: row['name'] as String,
  amount: (row['amountMinor'] as int) / 100,
  cycle: SubscriptionBillingCycle.values.byName(row['cycle'] as String),
  category: SubscriptionCategory.values.byName(row['category'] as String),
  renewDay: row['renewDay'] as int,
  active: row['active'] as bool,
  nextDueOn: DateTime.tryParse(row['nextDueOn'] as String? ?? ''),
  anchorDate: row['anchorDate'] == null
      ? null
      : DateTime.parse(row['anchorDate'] as String),
);

extension FinanceItems on FinanceRepository {
  // A server error can arrive after a commit. Reconcile by id and the exact
  // fields sent, without repeating a write or overwriting concurrent changes.
  Future<SubscriptionEntry?> _writeSubscription(
    String method,
    String id, [
    Map<String, Object?>? fields,
  ]) async {
    final path = method == 'POST' ? 'subscriptions' : 'subscriptions/$id';
    try {
      final row = await _send(method, path, fields);
      return method == 'DELETE' ? null : _subscription(row);
    } on AuthFailure catch (error) {
      final status = error.statusCode;
      if (status != null && status < 500 && status != 408) rethrow;
      final account = await _send('GET', 'account');
      final plans = account['subscriptions'];
      if (plans is! List) rethrow;
      final row = plans
          .whereType<Map<String, dynamic>>()
          .where((item) => item['id'] == id)
          .firstOrNull;
      if (method == 'DELETE' && row == null) return null;
      if (row != null &&
          fields != null &&
          fields.entries.every((entry) => row[entry.key] == entry.value)) {
        return _subscription(row);
      }
      rethrow;
    }
  }

  Future<SubscriptionEntry> saveSubscription(
    SubscriptionEntry plan, {
    required bool create,
  }) async => (await _writeSubscription(create ? 'POST' : 'PATCH', plan.id, {
    if (create) 'id': plan.id,
    'name': plan.name,
    'amountMinor': (plan.amount * 100).round(),
    'cycle': plan.cycle.name,
    'category': plan.category.name,
    'renewDay': plan.renewDay,
    'anchorDate': plan.anchorDate?.toIso8601String().split('T').first,
  }))!;

  Future<SubscriptionEntry> setSubscriptionActive(
    String id,
    bool active,
  ) async => (await _writeSubscription('PATCH', id, {'active': active}))!;

  Future<void> removeSubscription(String id) async {
    await _writeSubscription('DELETE', id);
  }

  Future<SavingsGoalPreview> saveGoal(
    SavingsGoalPreview goal, {
    required bool create,
  }) async => _goal(
    await _send(
      create ? 'POST' : 'PATCH',
      create ? 'savings-goals' : 'savings-goals/${goal.id}',
      {
        if (create) 'id': goal.id,
        'title': goal.customName,
        'targetMinor': (goal.target * 100).round(),
        'iconKey': GoalIcon.forGoal(goal).name,
        if (create)
          'savedMinor': (goal.saved * 100).round()
        else
          'completed': goal.completed,
      },
    ),
  );

  Future<Debt> saveDebt(Debt debt, {required bool create}) async => _debt(
    await _send(
      create ? 'POST' : 'PATCH',
      create ? 'debts' : 'debts/${debt.id}',
      {
        'title': debt.title,
        'totalMinor': (debt.total * 100).round(),
        'dueDate': debt.due.toIso8601String().split('T').first,
        if (create) ...{
          'id': debt.id,
          'receivable': debt.receivable,
          'paidMinor': (debt.paid * 100).round(),
        },
      },
    ),
  );

  Future<void> removeGoal(String id) async {
    await _send('DELETE', 'savings-goals/$id');
  }

  Future<void> removeDebt(String id) async {
    await _send('DELETE', 'debts/$id');
  }
}
