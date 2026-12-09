import 'package:finmanage/core/theme/fino_theme.dart';
import 'package:finmanage/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class DemoModeBanner extends StatelessWidget {
  const DemoModeBanner({
    super.key,
    required this.onExit,
    required this.onCreateAccount,
  });

  final VoidCallback onExit;
  final VoidCallback onCreateAccount;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.finoColors;
    final text = context.finoText;
    final actions = Wrap(
      spacing: 4,
      runAlignment: WrapAlignment.center,
      children: [
        TextButton(
          onPressed: onExit,
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 7),
            foregroundColor: colors.textPrimary,
          ),
          child: Text(l10n.entryDemoExit, style: TextStyle(fontSize: 11)),
        ),
        FilledButton(
          onPressed: onCreateAccount,
          style: FilledButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 9),
            backgroundColor: const Color(0xFF087256),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: Text(l10n.entrySignUp, style: TextStyle(fontSize: 11)),
        ),
      ],
    );
    final label = Row(
      spacing: 6,
      children: [
        Container(
          width: 27,
          height: 27,
          decoration: BoxDecoration(
            color: colors.cardBg,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(LucideIcons.layers, size: 15, color: colors.safe),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.entryDemoMode,
                style: text.labelMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
              Text(
                l10n.entryDemoData,
                style: text.labelSmall?.copyWith(
                  color: colors.textSecondary,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ),
      ],
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(11, 3, 11, 6),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.safeBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: colors.cardBorder),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final compact =
                  constraints.maxWidth < 306 ||
                  MediaQuery.textScalerOf(context).scale(12) > 15;
              return compact
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 5),
                          child: label,
                        ),
                        Align(
                          alignment: AlignmentDirectional.centerEnd,
                          child: actions,
                        ),
                      ],
                    )
                  : Row(
                      children: [
                        Expanded(child: label),
                        actions,
                      ],
                    );
            },
          ),
        ),
      ),
    );
  }
}
