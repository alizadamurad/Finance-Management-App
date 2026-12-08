import 'package:finmanage/core/presentation/fino_bottom_sheet.dart';
import 'package:finmanage/core/currency/currency_symbol_scope.dart';
import 'package:finmanage/core/formatting/currency_formatter.dart';
import 'package:finmanage/core/formatting/decimal_amount_input_formatter.dart';
import 'package:finmanage/core/theme/fino_design_tokens.dart';
import 'package:finmanage/core/theme/fino_theme.dart';
import 'package:finmanage/features/home/data/home_preview_data.dart';
import 'package:finmanage/features/home/presentation/home_preview_localizations.dart';
import 'package:finmanage/features/home/providers/home_preview_provider.dart';
import 'package:finmanage/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class SavingsScreen extends ConsumerWidget {
  const SavingsScreen({
    super.key,
    required this.onBack,
    required this.currencySymbol,
  });

  final VoidCallback onBack;
  final String currencySymbol;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.finoColors;
    final data = ref.watch(homePreviewProvider);
    final goals = data.savingsGoals;
    final locale = Localizations.localeOf(context);
    final symbol = currencySymbol;
    final totalSaved = goals.fold<double>(0, (sum, goal) => sum + goal.saved);
    final totalTarget = goals.fold<double>(0, (sum, goal) => sum + goal.target);
    final progress = totalTarget <= 0
        ? 0.0
        : (totalSaved / totalTarget).clamp(0.0, 1.0).toDouble();
    final savedLabel = CurrencyFormatter.format(
      totalSaved,
      locale: locale,
      symbol: symbol,
    );
    final targetLabel = CurrencyFormatter.format(
      totalTarget,
      locale: locale,
      symbol: symbol,
    );

    return CurrencySymbolScope(
      symbol: currencySymbol,
      child: Scaffold(
        backgroundColor: colors.bg,
        body: SafeArea(
          bottom: false,
          child: ListView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            children: [
              Row(
                children: [
                  _IconButton(
                    icon: LucideIcons.arrowLeft,
                    label: MaterialLocalizations.of(context).backButtonTooltip,
                    onTap: onBack,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      l10n.savingsTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.finoText.titleLarge?.copyWith(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.35,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton.icon(
                    onPressed: () => showSavingsGoalEditor(
                      context,
                      ref,
                      currencySymbol: currencySymbol,
                    ),
                    icon: const Icon(LucideIcons.plus, size: 15),
                    label: Text(l10n.savingsCreateGoal),
                    style: FilledButton.styleFrom(
                      backgroundColor: colors.safe,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 9,
                      ),
                      textStyle: context.finoText.labelMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: FinoRadius.all(12),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _SavingsSummaryCard(
                saved: savedLabel,
                target: targetLabel,
                progress: progress,
                goalCount: goals.length,
              ),
              const SizedBox(height: 12),
              if (goals.isEmpty)
                _EmptyGoalsCard(
                  onCreate: () => showSavingsGoalEditor(
                    context,
                    ref,
                    currencySymbol: currencySymbol,
                  ),
                )
              else
                for (final goal in goals) ...[
                  _GoalCard(
                    goal: goal,
                    onEdit: () => showSavingsGoalEditor(
                      context,
                      ref,
                      goal: goal,
                      currencySymbol: currencySymbol,
                    ),
                    onAdd: () => _showAddBudgetSheet(
                      context,
                      ref,
                      goal,
                      currencySymbol: currencySymbol,
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
            ],
          ),
        ),
      ),
    );
  }
}

class _SavingsSummaryCard extends StatelessWidget {
  const _SavingsSummaryCard({
    required this.saved,
    required this.target,
    required this.progress,
    required this.goalCount,
  });

  final String saved;
  final String target;
  final double progress;
  final int goalCount;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [context.finoColors.safe, const Color(0xFF10B981)],
        ),
        borderRadius: FinoRadius.all(FinoRadius.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.savingsTotalBalance,
                  style: context.finoText.labelMedium?.copyWith(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: FinoRadius.all(FinoRadius.pill),
                ),
                child: Text(
                  CurrencyFormatter.formatPercent(
                    progress * 100,
                    locale: Localizations.localeOf(context),
                  ),
                  style: context.finoText.labelSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            saved,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.finoText.headlineMedium?.copyWith(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.6,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: FinoRadius.all(FinoRadius.pill),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: Colors.white.withValues(alpha: 0.24),
              valueColor: const AlwaysStoppedAnimation(Colors.white),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.savingsActiveGoals(goalCount),
                  style: context.finoText.labelSmall?.copyWith(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  l10n.savingsOverallTarget(target),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: context.finoText.labelSmall?.copyWith(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontWeight: FontWeight.w600,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _GoalCard extends StatelessWidget {
  const _GoalCard({
    required this.goal,
    required this.onEdit,
    required this.onAdd,
  });

  final SavingsGoalPreview goal;
  final VoidCallback onEdit;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.finoColors;
    final locale = Localizations.localeOf(context);
    final symbol = CurrencySymbolScope.of(context);
    final remaining = (goal.target - goal.saved).clamp(0.0, double.infinity);
    final estimatedMonths = remaining == 0
        ? 0
        : (remaining / (goal.monthlyPace > 0 ? goal.monthlyPace : 5000))
              .ceil()
              .clamp(1, 9999);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.cardBg,
        borderRadius: FinoRadius.all(FinoRadius.card),
        border: Border.all(color: colors.cardBorder),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: goal.color.withValues(alpha: 0.12),
                  borderRadius: FinoRadius.all(16),
                ),
                child: Icon(goal.icon, size: 20, color: goal.color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            savingsGoalLabel(l10n, goal),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.finoText.bodyMedium?.copyWith(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        _ProgressPill(percent: goal.progressPercent),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${CurrencyFormatter.format(goal.saved, locale: locale, symbol: symbol)} / ${CurrencyFormatter.format(goal.target, locale: locale, symbol: symbol)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.finoText.labelMedium?.copyWith(
                        color: colors.textSecondary,
                        fontWeight: FontWeight.w600,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _IconButton(
                icon: LucideIcons.pencil,
                label: l10n.savingsEditTitle,
                onTap: onEdit,
                subtle: true,
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: FinoRadius.all(FinoRadius.pill),
            child: LinearProgressIndicator(
              value: goal.progress,
              minHeight: 8,
              backgroundColor: colors.subtleBg,
              valueColor: AlwaysStoppedAnimation(goal.color),
            ),
          ),
          const SizedBox(height: 11),
          Row(
            children: [
              Expanded(
                child: Text(
                  remaining <= 0
                      ? l10n.savingsGoalCompleted
                      : l10n.savingsRemaining(
                          CurrencyFormatter.format(
                            remaining,
                            locale: locale,
                            symbol: symbol,
                          ),
                          estimatedMonths,
                        ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.finoText.labelSmall?.copyWith(
                    color: colors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              TextButton.icon(
                onPressed: onAdd,
                icon: const Icon(LucideIcons.plus, size: 14),
                label: Text(l10n.savingsAddBudget),
                style: TextButton.styleFrom(
                  foregroundColor: colors.safe,
                  backgroundColor: colors.safeBg,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 7,
                  ),
                  textStyle: context.finoText.labelSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: FinoRadius.all(12),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ProgressPill extends StatelessWidget {
  const _ProgressPill({required this.percent});

  final int percent;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
    decoration: BoxDecoration(
      color: context.finoColors.safeBg,
      borderRadius: FinoRadius.all(FinoRadius.pill),
    ),
    child: Text(
      CurrencyFormatter.formatPercent(
        percent.toDouble(),
        locale: Localizations.localeOf(context),
      ),
      style: context.finoText.labelSmall?.copyWith(
        color: context.finoColors.safe,
        fontSize: 10.5,
        fontWeight: FontWeight.w800,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    ),
  );
}

class _EmptyGoalsCard extends StatelessWidget {
  const _EmptyGoalsCard({required this.onCreate});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.finoColors;
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: colors.cardBg,
        borderRadius: FinoRadius.all(FinoRadius.card),
        border: Border.all(color: colors.cardBorder),
      ),
      child: Column(
        children: [
          Icon(LucideIcons.piggyBank, size: 30, color: colors.safe),
          const SizedBox(height: 10),
          Text(
            l10n.savingsNoGoalsTitle,
            textAlign: TextAlign.center,
            style: context.finoText.bodyMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.savingsNoGoalsBody,
            textAlign: TextAlign.center,
            style: context.finoText.bodySmall?.copyWith(
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: 14),
          FilledButton(
            onPressed: onCreate,
            style: FilledButton.styleFrom(
              backgroundColor: colors.safe,
              foregroundColor: Colors.white,
            ),
            child: Text(l10n.savingsFirstGoal),
          ),
        ],
      ),
    );
  }
}

class _IconButton extends StatelessWidget {
  const _IconButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.subtle = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool subtle;

  @override
  Widget build(BuildContext context) {
    final colors = context.finoColors;
    return Material(
      color: subtle ? colors.subtleBg : colors.cardBg,
      borderRadius: FinoRadius.all(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: FinoRadius.all(12),
        child: SizedBox(
          width: 36,
          height: 36,
          child: Icon(icon, size: 16, color: colors.textPrimary),
        ),
      ),
    );
  }
}

const _goalOptions = <_GoalOption>[
  _GoalOption('car', LucideIcons.car, Color(0xFF2563EB)),
  _GoalOption('phone', LucideIcons.smartphone, Color(0xFF6366F1)),
  _GoalOption('home', LucideIcons.house, Color(0xFF059669)),
  _GoalOption('land', LucideIcons.mapPin, Color(0xFFD97706)),
  _GoalOption('trip', LucideIcons.plane, Color(0xFFE11D48)),
  _GoalOption('emergency', LucideIcons.shield, Color(0xFF7C3AED)),
];

class _GoalOption {
  const _GoalOption(this.key, this.icon, this.color);
  final String key;
  final IconData icon;
  final Color color;
}

Future<void> showSavingsGoalEditor(
  BuildContext context,
  WidgetRef ref, {
  SavingsGoalPreview? goal,
  required String currencySymbol,
}) async {
  final saved = await showFinoBottomSheet<SavingsGoalPreview>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (_) => CurrencySymbolScope(
      symbol: currencySymbol,
      child: _GoalEditorSheet(goal: goal, currencySymbol: currencySymbol),
    ),
  );
  if (saved == null || !context.mounted) return;
  if (goal == null) {
    ref.read(homePreviewProvider.notifier).addSavingsGoal(saved);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context).savingsCreated(saved.customName ?? ''),
          ),
        ),
      );
  } else {
    ref.read(homePreviewProvider.notifier).updateSavingsGoal(saved);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context).savingsUpdated(saved.customName ?? ''),
          ),
        ),
      );
  }
}

class _GoalEditorSheet extends ConsumerStatefulWidget {
  const _GoalEditorSheet({this.goal, required this.currencySymbol});
  final SavingsGoalPreview? goal;
  final String currencySymbol;

  @override
  ConsumerState<_GoalEditorSheet> createState() => _GoalEditorSheetState();
}

class _GoalEditorSheetState extends ConsumerState<_GoalEditorSheet> {
  late final TextEditingController _nameController;
  late final TextEditingController _targetController;
  late final TextEditingController _savedController;
  late String _iconKey;
  String? _error;

  @override
  void initState() {
    super.initState();
    final goal = widget.goal;
    _nameController = TextEditingController(text: goal?.customName ?? '');
    _targetController = TextEditingController(
      text: goal?.target.toString() ?? '',
    );
    _savedController = TextEditingController(
      text: goal?.saved.toString() ?? '0',
    );
    _iconKey = _iconKeyForGoal(goal);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _targetController.dispose();
    _savedController.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final goal = widget.goal;
    if (goal != null && _nameController.text.isEmpty) {
      _nameController.text = savingsGoalLabel(
        AppLocalizations.of(context),
        goal,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.finoColors;
    final isEditing = widget.goal != null;
    final symbol = CurrencySymbolScope.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Container(
        decoration: BoxDecoration(
          color: colors.cardBg,
          borderRadius: FinoRadius.top(FinoRadius.sheet),
          border: Border.all(color: colors.cardBorder),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 10, 18, 22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _SheetHandle(),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      isEditing ? l10n.savingsEditTitle : l10n.savingsNewTitle,
                      style: context.finoText.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: MaterialLocalizations.of(context)
                        .closeButtonTooltip,
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(LucideIcons.x, size: 18),
                  ),
                ],
              ),
              if (!isEditing) ...[
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _goalOptions.map((option) {
                      final presetName = _optionLabel(l10n, option.key);
                      final selected = _nameController.text == presetName;
                      return Padding(
                        padding: const EdgeInsets.only(right: 7),
                        child: ChoiceChip(
                          label: Text(presetName),
                          selected: selected,
                          onSelected: (_) =>
                              setState(() => _nameController.text = presetName),
                          selectedColor: colors.safeBg,
                          labelStyle: context.finoText.labelSmall?.copyWith(
                            color: selected
                                ? colors.safe
                                : colors.textSecondary,
                            fontWeight: FontWeight.w700,
                          ),
                          side: BorderSide(
                            color: selected ? colors.safe : colors.cardBorder,
                          ),
                          visualDensity: VisualDensity.compact,
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: _goalOptions.map((option) {
                    final selected = _iconKey == option.key;
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 2),
                        child: InkWell(
                          onTap: () => setState(() => _iconKey = option.key),
                          borderRadius: FinoRadius.all(12),
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: selected ? colors.safeBg : colors.subtleBg,
                              borderRadius: FinoRadius.all(12),
                              border: Border.all(
                                color: selected
                                    ? colors.safe
                                    : Colors.transparent,
                                width: 1.5,
                              ),
                            ),
                            child: Icon(
                              option.icon,
                              size: 17,
                              color: option.color,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
              ],
              _LabeledField(
                label: l10n.savingsGoalName,
                controller: _nameController,
                hint: l10n.savingsGoalNameHint,
                onChanged: _clearError,
              ),
              const SizedBox(height: 11),
              Row(
                children: [
                  Expanded(
                    child: _LabeledField(
                      label: l10n.savingsTargetAmount(symbol),
                      controller: _targetController,
                      hint: '150000',
                      numeric: true,
                      onChanged: _clearError,
                    ),
                  ),
                  if (!isEditing) ...[
                    const SizedBox(width: 10),
                    Expanded(
                      child: _LabeledField(
                        label: l10n.savingsStartingBalance,
                        controller: _savedController,
                        hint: '0',
                        numeric: true,
                        onChanged: _clearError,
                      ),
                    ),
                  ],
                ],
              ),
              if (_error != null) ...[
                const SizedBox(height: 8),
                Text(
                  _error!,
                  style: context.finoText.labelSmall?.copyWith(
                    color: colors.danger,
                  ),
                ),
              ],
              const SizedBox(height: 15),
              FilledButton(
                onPressed: _save,
                style: FilledButton.styleFrom(
                  backgroundColor: colors.safe,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(
                    borderRadius: FinoRadius.all(16),
                  ),
                ),
                child: Text(
                  isEditing ? l10n.savingsUpdate : l10n.savingsCreateAccount,
                ),
              ),
              if (isEditing) ...[
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: _confirmDelete,
                  icon: const Icon(LucideIcons.trash2, size: 16),
                  label: Text(l10n.savingsDeleteAccount),
                  style: TextButton.styleFrom(
                    foregroundColor: colors.danger,
                    backgroundColor: colors.dangerBg,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _save() {
    final l10n = AppLocalizations.of(context);
    final name = _nameController.text.trim();
    final target = _parseAmount(_targetController.text);
    final saved = widget.goal?.saved ?? _parseAmount(_savedController.text);
    if (name.isEmpty ||
        target == null ||
        target <= 0 ||
        saved == null ||
        saved < 0) {
      setState(() => _error = l10n.savingsInvalidValues);
      return;
    }
    final old = widget.goal;
    final option = _goalOptions.firstWhere((item) => item.key == _iconKey);
    final created = SavingsGoalPreview(
      id: old?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      kind: old?.kind ?? _kindForIcon(_iconKey),
      icon: old?.icon ?? option.icon,
      color: old?.color ?? option.color,
      saved: saved,
      target: target,
      customName: name,
      monthlyPace:
          old?.monthlyPace ?? (target / 24).clamp(3000, double.infinity),
    );
    Navigator.pop(context, created);
  }

  Future<void> _confirmDelete() async {
    final goal = widget.goal;
    if (goal == null) return;
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final symbol = CurrencySymbolScope.of(context);
    final amount = CurrencyFormatter.format(
      goal.saved,
      locale: locale,
      symbol: symbol,
    );
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          l10n.savingsDeleteTitle,
          style: context.finoText.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        content: Text(
          l10n.savingsDeleteConfirm(savingsGoalLabel(l10n, goal), amount),
        ),
        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        actions: [
          Row(
            children: [
              Expanded(
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: FinoRadius.all(FinoRadius.buttonPrimary),
                    ),
                    backgroundColor: context.finoColors.subtleBg,
                    foregroundColor: context.finoColors.textPrimary,
                  ),
                  onPressed: () => Navigator.pop(dialogContext, false),
                  child: Text(l10n.savingsCancel),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton(
                  onPressed: () => Navigator.pop(dialogContext, true),
                  style: FilledButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: FinoRadius.all(FinoRadius.buttonPrimary),
                    ),
                    backgroundColor: context.finoColors.danger,
                  ),
                  child: Text(l10n.savingsDelete),
                ),
              ),
            ],
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    ref.read(homePreviewProvider.notifier).removeSavingsGoal(goal.id);
    Navigator.pop(context);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.savingsDeleted)));
  }

  void _clearError(String _) {
    if (_error != null) setState(() => _error = null);
  }
}

Future<void> _showAddBudgetSheet(
  BuildContext context,
  WidgetRef ref,
  SavingsGoalPreview goal, {
  required String currencySymbol,
}) async {
  final amount = await showFinoBottomSheet<double>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (_) => CurrencySymbolScope(
      symbol: currencySymbol,
      child: _AddSavingsSheet(goal: goal, currencySymbol: currencySymbol),
    ),
  );
  if (amount == null || !context.mounted) return;
  final l10n = AppLocalizations.of(context);
  final goalName = savingsGoalLabel(l10n, goal);
  ref
      .read(homePreviewProvider.notifier)
      .addSavingsToGoal(
        id: goal.id,
        amount: amount,
        transactionTitle: goalName,
        note: l10n.savingsTransferNote,
      );
  final amountLabel = CurrencyFormatter.format(
    amount,
    locale: Localizations.localeOf(context),
    symbol: currencySymbol,
  );
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(content: Text(l10n.savingsBudgetAdded(goalName, amountLabel))),
    );
}

class _AddSavingsSheet extends StatefulWidget {
  const _AddSavingsSheet({required this.goal, required this.currencySymbol});
  final SavingsGoalPreview goal;
  final String currencySymbol;

  @override
  State<_AddSavingsSheet> createState() => _AddSavingsSheetState();
}

class _AddSavingsSheetState extends State<_AddSavingsSheet> {
  late final TextEditingController _controller;
  String? _error;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.finoColors;
    final locale = Localizations.localeOf(context);
    final symbol = widget.currencySymbol;
    final current = CurrencyFormatter.format(
      widget.goal.saved,
      locale: locale,
      symbol: symbol,
    );
    final target = CurrencyFormatter.format(
      widget.goal.target,
      locale: locale,
      symbol: symbol,
    );
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Container(
        decoration: BoxDecoration(
          color: colors.cardBg,
          borderRadius: FinoRadius.top(FinoRadius.sheet),
          border: Border.all(color: colors.cardBorder),
        ),
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _SheetHandle(),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${savingsGoalLabel(l10n, widget.goal)} · ${l10n.savingsAddBudget}',
                        style: context.finoText.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        l10n.savingsCurrentBalance(current, target),
                        style: context.finoText.labelSmall?.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(LucideIcons.x, size: 18),
                ),
              ],
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _controller,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [DecimalAmountInputFormatter()],
              textAlign: TextAlign.center,
              style: context.finoText.headlineMedium?.copyWith(
                fontSize: 26,
                fontWeight: FontWeight.w800,
              ),
              decoration: InputDecoration(
                hintText: '0',
                suffixText: symbol,
                errorText: _error,
              ),
              onChanged: (_) => setState(() => _error = null),
            ),
            const SizedBox(height: 9),
            Row(
              children: [500, 1000, 2500, 5000]
                  .map(
                    (value) => Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: OutlinedButton(
                          onPressed: () => setState(
                            () => _controller.text = value.toString(),
                          ),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              '+${NumberFormat.decimalPattern(locale.toString()).format(value)}',
                            ),
                          ),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 13),
            FilledButton(
              onPressed: () {
                final amount = _parseAmount(_controller.text);
                if (amount == null || amount <= 0) {
                  setState(() => _error = l10n.savingsInvalidAmount);
                  return;
                }
                Navigator.pop(context, amount);
              },
              style: FilledButton.styleFrom(
                backgroundColor: colors.safe,
                foregroundColor: Colors.white,
              ),
              child: Text(l10n.savingsTransfer),
            ),
          ],
        ),
      ),
    );
  }
}

class _LabeledField extends StatelessWidget {
  const _LabeledField({
    required this.label,
    required this.controller,
    required this.hint,
    required this.onChanged,
    this.numeric = false,
  });

  final String label;
  final TextEditingController controller;
  final String hint;
  final ValueChanged<String> onChanged;
  final bool numeric;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.only(bottom: 5),
        child: Text(
          label,
          style: context.finoText.labelSmall?.copyWith(
            color: context.finoColors.textSecondary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      TextField(
        controller: controller,
        keyboardType: numeric
            ? const TextInputType.numberWithOptions(decimal: true)
            : TextInputType.text,
        inputFormatters: numeric ? [DecimalAmountInputFormatter()] : null,
        onChanged: onChanged,
        decoration: InputDecoration(hintText: hint),
      ),
    ],
  );
}

class _SheetHandle extends StatelessWidget {
  const _SheetHandle();

  @override
  Widget build(BuildContext context) => Center(
    child: Container(
      width: 40,
      height: 4,
      decoration: BoxDecoration(
        color: context.finoColors.cardBorder,
        borderRadius: BorderRadius.circular(99),
      ),
    ),
  );
}

double? _parseAmount(String value) =>
    double.tryParse(value.trim().replaceAll(',', '.'));

String _iconKeyForGoal(SavingsGoalPreview? goal) {
  if (goal == null) return 'car';
  for (final option in _goalOptions) {
    if (option.icon == goal.icon) return option.key;
  }
  return 'car';
}

SavingsGoalKind _kindForIcon(String key) => switch (key) {
  'car' => SavingsGoalKind.car,
  'phone' => SavingsGoalKind.phone,
  'land' => SavingsGoalKind.land,
  _ => SavingsGoalKind.homeDownPayment,
};

String _optionLabel(AppLocalizations l10n, String key) => switch (key) {
  'car' => l10n.homeGoalCar,
  'phone' => l10n.homeGoalPhone,
  'home' => l10n.savingsPresetHome,
  'land' => l10n.homeGoalLand,
  'trip' => l10n.savingsPresetTrip,
  _ => l10n.savingsPresetEmergency,
};
