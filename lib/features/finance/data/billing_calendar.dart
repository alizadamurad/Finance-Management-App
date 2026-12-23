// Schedule dates are calendar days in Asia/Baku, regardless of the device zone.
DateTime billingDay(DateTime instant, {int daysAhead = 0}) {
  final baku = instant.toUtc().add(const Duration(hours: 4));
  return DateTime(baku.year, baku.month, baku.day + daysAhead);
}

DateTime nextPayday(DateTime now, int day) {
  DateTime forMonth(int month) => DateTime(
    now.year,
    month,
    day.clamp(1, DateTime(now.year, month + 1, 0).day),
  );
  final current = forMonth(now.month);
  return current.isAfter(now) ? current : forMonth(now.month + 1);
}
