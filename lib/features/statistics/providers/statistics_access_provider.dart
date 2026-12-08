import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Preview entitlement for this session, until purchase verification is connected.
final statisticsPremiumDemoProvider =
    NotifierProvider<StatisticsPremiumDemo, bool>(StatisticsPremiumDemo.new);

class StatisticsPremiumDemo extends Notifier<bool> {
  @override
  bool build() => false;

  void setEnabled(bool enabled) => state = enabled;
}
