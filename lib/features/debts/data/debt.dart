import 'package:finmanage/core/formatting/money_value.dart';
import 'package:flutter/foundation.dart';

@immutable
class Debt {
  const Debt({
    required this.id,
    required this.title,
    required this.total,
    required this.paid,
    required this.due,
    this.receivable = false,
  });
  final String id, title;
  final double total, paid;
  final DateTime due;
  final bool receivable;
  double get remaining => moneyValue(total - paid);
  bool get isSettled => remaining == 0;
  double get progress => total > 0 ? paid / total : 0;

  Debt record(double amount) => Debt(
    id: id,
    title: title,
    total: total,
    paid: moneyValue(paid + amount),
    due: due,
    receivable: receivable,
  );
}

extension DebtTotals on Iterable<Debt> {
  double get amount => moneyValue(fold<double>(0, (sum, d) => sum + d.total));
  double get repaid => moneyValue(fold<double>(0, (sum, d) => sum + d.paid));
  double get outstanding => moneyValue(amount - repaid);
  double get progress => amount == 0 ? 0 : repaid / amount;
}
