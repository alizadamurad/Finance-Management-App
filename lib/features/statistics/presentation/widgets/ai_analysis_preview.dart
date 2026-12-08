import 'dart:ui' show ImageFilter;

import 'package:finmanage/core/theme/fino_design_tokens.dart';
import 'package:finmanage/core/theme/fino_theme.dart';
import 'package:finmanage/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'ai_analysis_components.dart';

class AiAnalysisPreview extends StatelessWidget {
  const AiAnalysisPreview({super.key, required this.onExplore});

  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.finoColors;
    final percent = NumberFormat.decimalPercentPattern(
      locale: Localizations.localeOf(context).toString(),
      decimalDigits: 1,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 11,
      children: [
        AiReportHero(
          icon: LucideIcons.crown,
          label: l10n.statsPremiumBrand,
          badge: l10n.statsAiSamplePreview,
          title: l10n.statsAiPreviewTitle,
          body: l10n.statsAiPreviewBody,
        ),
        Container(
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                colors.cardBg,
                Color.lerp(colors.cardBg, colors.aiBg, 0.8)!,
              ],
            ),
            borderRadius: FinoRadius.all(19),
            border: Border.all(color: colors.cardBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 9,
            children: [
              AiCardHeading(
                icon: LucideIcons.globe,
                label: l10n.statsAiSampleComparison,
                title: l10n.statsAiPreviewGroceries,
              ),
              AiMeasurePair(
                first: (l10n.statsAiSampleGroup, Text(percent.format(0.064))),
                second: (
                  l10n.statsAiSampleResult,
                  ExcludeSemantics(
                    child: Row(
                      spacing: 5,
                      children: [
                        Flexible(
                          child: ImageFiltered(
                            imageFilter: ImageFilter.blur(
                              sigmaX: 3.5,
                              sigmaY: 3.5,
                            ),
                            child: Text(percent.format(0.081)),
                          ),
                        ),
                        Icon(
                          LucideIcons.lockKeyhole,
                          size: 12,
                          color: colors.ai,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Stack(
                children: [
                  const Positioned.fill(
                    child: Padding(
                      padding: EdgeInsets.all(7),
                      child: _PreviewLines(),
                    ),
                  ),
                  ClipRRect(
                    borderRadius: FinoRadius.all(13),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 9, sigmaY: 9),
                      child: Container(
                        padding: const EdgeInsets.all(11),
                        decoration: BoxDecoration(
                          color: colors.cardBg.withValues(alpha: 0.77),
                          borderRadius: FinoRadius.all(13),
                          border: Border.all(color: colors.cardBorder),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: 8,
                          children: [
                            Row(
                              children: [
                                const AiCardIcon(LucideIcons.lockKeyhole),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    spacing: 3,
                                    children: [
                                      Text(
                                        l10n.statsAiPremiumLocked,
                                        style: context.finoText.labelMedium
                                            ?.copyWith(
                                              fontWeight: FontWeight.w800,
                                            ),
                                      ),
                                      Text(
                                        l10n.statsAiPremiumUnlock,
                                        style: context.finoText.labelSmall
                                            ?.copyWith(
                                              color: colors.textSecondary,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            FilledButton.icon(
                              style: FilledButton.styleFrom(
                                backgroundColor: colors.aiDark2,
                                foregroundColor: Colors.white,
                              ),
                              onPressed: onExplore,
                              icon: const Icon(LucideIcons.sparkles, size: 15),
                              label: Text(l10n.statsPremiumExplore),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        _PreviewStrip(
          icon: LucideIcons.repeat,
          tone: AiCardTone.mint,
          title: l10n.statsAiSubscriptionPreview,
          description: l10n.statsAiSubscriptionPreviewBody,
        ),
        _PreviewStrip(
          icon: LucideIcons.calendar,
          tone: AiCardTone.amber,
          title: l10n.statsAiHabitPreview,
          description: l10n.statsAiHabitPreviewBody,
        ),
      ],
    );
  }
}

class _PreviewStrip extends StatelessWidget {
  const _PreviewStrip({
    required this.icon,
    required this.tone,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final AiCardTone tone;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) => AiReportCard(
    children: [
      Row(
        children: [
          AiCardIcon(icon, tone: tone),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 3,
              children: [
                Text(
                  title,
                  style: context.finoText.labelMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  description,
                  style: context.finoText.labelSmall?.copyWith(
                    color: context.finoColors.textSecondary,
                  ),
                ),
                const _PreviewLines(),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Icon(LucideIcons.lockKeyhole, size: 14, color: context.finoColors.ai),
        ],
      ),
    ],
  );
}

class _PreviewLines extends StatelessWidget {
  const _PreviewLines();

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: ImageFiltered(
      imageFilter: ImageFilter.blur(sigmaX: 2, sigmaY: 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 4,
        children: [
          for (final (width, alpha) in [(0.75, 0.45), (0.49, 0.25)])
            FractionallySizedBox(
              widthFactor: width,
              child: Container(
                height: 4,
                decoration: BoxDecoration(
                  color: context.finoColors.ai.withValues(alpha: alpha),
                  borderRadius: FinoRadius.all(FinoRadius.pill),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}
