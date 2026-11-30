import 'package:flutter/material.dart';

import '../../../../core/theme/fino_design_tokens.dart';
import '../../../../core/theme/fino_theme.dart';

class HomeCard extends StatelessWidget {
  const HomeCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final colors = context.finoColors;
    final borderRadius = FinoRadius.all(FinoRadius.card);

    return Material(
      color: colors.cardBg,
      shape: RoundedRectangleBorder(
        borderRadius: borderRadius,
        side: BorderSide(color: colors.cardBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(padding: padding, child: child),
    );
  }
}
