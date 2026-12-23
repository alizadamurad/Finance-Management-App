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

/// Keep actions legible when accessibility text needs a separate line.
class HomeCardRow extends StatelessWidget {
  const HomeCardRow({
    super.key,
    required this.content,
    required this.trailing,
    this.alignBottom = false,
  });

  final Widget content;
  final Widget trailing;
  final bool alignBottom;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.textScalerOf(context).scale(12) > 16) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          content,
          Align(alignment: AlignmentDirectional.centerEnd, child: trailing),
        ],
      );
    }
    return Row(
      crossAxisAlignment: alignBottom
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.center,
      children: [
        Expanded(child: content),
        SizedBox(width: alignBottom ? 8 : 4),
        trailing,
      ],
    );
  }
}
