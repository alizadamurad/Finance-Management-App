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

extension FinanceItems on FinanceRepository {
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
