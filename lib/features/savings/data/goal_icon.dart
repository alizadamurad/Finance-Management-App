import 'package:finmanage/features/home/data/home_preview_data.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

enum GoalIcon {
  car(LucideIcons.car, Color(0xFF2563EB), SavingsGoalKind.car),
  phone(LucideIcons.smartphone, Color(0xFF6366F1), SavingsGoalKind.phone),
  home(LucideIcons.house, Color(0xFF059669), SavingsGoalKind.homeDownPayment),
  land(LucideIcons.mapPin, Color(0xFFD97706), SavingsGoalKind.land),
  trip(LucideIcons.plane, Color(0xFFE11D48), SavingsGoalKind.homeDownPayment),
  emergency(
    LucideIcons.shield,
    Color(0xFF7C3AED),
    SavingsGoalKind.homeDownPayment,
  );

  const GoalIcon(this.icon, this.color, this.kind);
  final IconData icon;
  final Color color;
  final SavingsGoalKind kind;

  static GoalIcon forGoal(SavingsGoalPreview? goal) =>
      values.firstWhere((item) => item.icon == goal?.icon, orElse: () => car);
}
