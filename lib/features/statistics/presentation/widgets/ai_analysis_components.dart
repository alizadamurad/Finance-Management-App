import 'package:finmanage/core/theme/fino_design_tokens.dart';
import 'package:finmanage/core/theme/fino_theme.dart';
import 'package:flutter/material.dart';

class AiReportHero extends StatelessWidget {
  const AiReportHero({
    super.key,
    required this.icon,
    required this.label,
    required this.badge,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String label;
  final String badge;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final colors = context.finoColors;
    final text = context.finoText;
    const foreground = Color(0xFFEEE6FF);
    final small = text.labelSmall?.copyWith(
      color: foreground,
      fontWeight: FontWeight.w800,
    );
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            colors.aiDark1,
            colors.aiDark2,
            Color.lerp(colors.aiDark2, colors.ai, 0.32)!,
          ],
        ),
        borderRadius: FinoRadius.all(22),
        border: Border.all(color: colors.ai.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 14, color: foreground),
              const SizedBox(width: 5),
              Expanded(child: Text(label.toUpperCase(), style: small)),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                decoration: BoxDecoration(
                  borderRadius: FinoRadius.all(FinoRadius.pill),
                  color: Colors.white.withValues(alpha: 0.09),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.23),
                  ),
                ),
                child: Text(badge, style: small?.copyWith(fontSize: 9)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: text.headlineSmall?.copyWith(
              color: Colors.white,
              fontSize: 24,
              height: 1.18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            body,
            style: text.bodySmall?.copyWith(color: foreground, height: 1.5),
          ),
        ],
      ),
    );
  }
}

enum AiCardTone { purple, mint, amber }

class AiCardIcon extends StatelessWidget {
  const AiCardIcon(this.icon, {super.key, this.tone = AiCardTone.purple});

  final IconData icon;
  final AiCardTone tone;

  @override
  Widget build(BuildContext context) {
    final colors = context.finoColors;
    final (foreground, background) = switch (tone) {
      AiCardTone.purple => (colors.ai, colors.aiBg),
      AiCardTone.mint => (colors.safe, colors.safeBg),
      AiCardTone.amber => (colors.warn, colors.warnBg),
    };
    return Container(
      alignment: Alignment.center,
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        color: background,
        borderRadius: FinoRadius.all(11),
      ),
      child: Icon(icon, size: 17, color: foreground),
    );
  }
}

class AiCardHeading extends StatelessWidget {
  const AiCardHeading({
    super.key,
    required this.icon,
    required this.label,
    required this.title,
    this.tone = AiCardTone.purple,
  });

  final IconData icon;
  final String label;
  final String title;
  final AiCardTone tone;

  @override
  Widget build(BuildContext context) {
    final text = context.finoText;
    return Row(
      children: [
        AiCardIcon(icon, tone: tone),
        const SizedBox(width: 9),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label.toUpperCase(),
                style: text.labelSmall?.copyWith(
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.6,
                  color: context.finoColors.textSecondary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                title,
                style: text.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class AiReportCard extends StatelessWidget {
  const AiReportCard({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = context.finoColors;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.cardBg,
        borderRadius: FinoRadius.all(19),
        border: Border.all(color: colors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 9,
        children: children,
      ),
    );
  }
}

class AiAdviceBox extends StatelessWidget {
  const AiAdviceBox({
    super.key,
    required this.title,
    required this.body,
    this.mint = false,
  });

  final String title;
  final String body;
  final bool mint;

  @override
  Widget build(BuildContext context) {
    final colors = context.finoColors;
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: mint ? colors.safeBg : colors.aiBg,
        borderRadius: FinoRadius.all(11),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 3,
        children: [
          Text(
            title,
            style: context.finoText.labelMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(body, style: context.finoText.bodySmall?.copyWith(height: 1.45)),
        ],
      ),
    );
  }
}

class AiMeasurePair extends StatelessWidget {
  const AiMeasurePair({super.key, required this.first, required this.second});

  final (String, Widget) first;
  final (String, Widget) second;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: context.finoColors.subtleBg,
      borderRadius: FinoRadius.all(12),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 9,
      children: [
        for (final item in [first, second])
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 3,
              children: [
                Text(
                  item.$1,
                  style: context.finoText.labelSmall?.copyWith(
                    color: context.finoColors.textSecondary,
                  ),
                ),
                DefaultTextStyle.merge(
                  style:
                      context.finoText.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ) ??
                      const TextStyle(),
                  child: item.$2,
                ),
              ],
            ),
          ),
      ],
    ),
  );
}

class AiOptionRow<T> extends StatelessWidget {
  const AiOptionRow({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
  });

  final Map<T, String> options;
  final T value;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.finoColors;
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: colors.subtleBg,
        borderRadius: FinoRadius.all(11),
        border: Border.all(color: colors.cardBorder),
      ),
      child: Row(
        spacing: 4,
        children: [
          for (final entry in options.entries)
            Expanded(
              child: Semantics(
                selected: entry.key == value,
                child: TextButton(
                  onPressed: () => onChanged(entry.key),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 7,
                    ),
                    backgroundColor: entry.key == value
                        ? colors.cardBg
                        : Colors.transparent,
                    foregroundColor: entry.key == value
                        ? colors.ai
                        : colors.textSecondary,
                    shape: RoundedRectangleBorder(
                      borderRadius: FinoRadius.all(8),
                    ),
                    minimumSize: const Size(0, 40),
                    textStyle: context.finoText.labelSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  child: Text(entry.value, textAlign: TextAlign.center),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class AiReportDetails extends StatelessWidget {
  const AiReportDetails({
    super.key,
    required this.title,
    required this.children,
  });

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => ExpansionTile(
    tilePadding: EdgeInsets.zero,
    childrenPadding: const EdgeInsets.only(bottom: 6),
    expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
    shape: const Border(),
    collapsedShape: const Border(),
    iconColor: context.finoColors.ai,
    collapsedIconColor: context.finoColors.ai,
    title: Text(
      title,
      style: context.finoText.labelMedium?.copyWith(
        color: context.finoColors.ai,
        fontWeight: FontWeight.w800,
      ),
    ),
    children: children,
  );
}
