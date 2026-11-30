import 'package:flutter/material.dart';

import '../../../../core/theme/fino_design_tokens.dart';
import '../../../../core/theme/fino_theme.dart';

class HomeTextAction extends StatelessWidget {
  const HomeTextAction({
    super.key,
    required this.label,
    required this.color,
    required this.onTap,
    this.backgroundColor,
    this.icon,
    this.padding = const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
  });

  final String label;
  final Color color;
  final Color? backgroundColor;
  final IconData? icon;
  final VoidCallback onTap;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final radius = FinoRadius.all(9);
    final actionIcon = icon;

    return Material(
      color: backgroundColor ?? Colors.transparent,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Padding(
          padding: padding,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: context.finoText.labelMedium?.copyWith(
                  fontSize: 11.5,
                  color: color,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (actionIcon != null) ...[
                const SizedBox(width: 1),
                Icon(actionIcon, size: 14, color: color),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
