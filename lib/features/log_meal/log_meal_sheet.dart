import 'package:flutter/material.dart';

import '../../app/app_motion.dart';
import '../../app/app_strings.dart';
import '../../app/app_theme.dart';
import '../../app/app_typography.dart';
import '../../app/number_format.dart';
import '../../data/mock_smartplate_data.dart';
import '../../widgets/app_segmented.dart';
import '../../widgets/smart_plate_card.dart';

enum MealFlowMode { log, check }

/// Full-screen "Log a meal" / "Check a meal" flow used by the Today and
/// History tabs.
class LogMealScreen extends StatefulWidget {
  const LogMealScreen({this.initialMode = MealFlowMode.check, super.key});

  final MealFlowMode initialMode;

  @override
  State<LogMealScreen> createState() => _LogMealScreenState();
}

class _LogMealScreenState extends State<LogMealScreen> {
  late final TextEditingController _mealController;
  late MealFlowMode _mode;
  String _slot = 'dinner';

  MockMealCheck get _check => MockSmartPlateData.checkMeal;

  @override
  void initState() {
    super.initState();
    _mode = widget.initialMode;
    _mealController = TextEditingController(
      text: _mode == MealFlowMode.check ? _check.text : '',
    );
  }

  @override
  void dispose() {
    _mealController.dispose();
    super.dispose();
  }

  bool get _hasText => _mealController.text.trim().isNotEmpty;

  void _setMode(MealFlowMode mode) {
    setState(() {
      _mode = mode;
      if (mode == MealFlowMode.check && _mealController.text.trim().isEmpty) {
        _mealController.text = _check.text;
        _mealController.selection = TextSelection.collapsed(
          offset: _mealController.text.length,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final colors = Theme.of(context).extension<SmartPlateColors>()!;
    final wide = MediaQuery.sizeOf(context).width >= 760;
    final horizontal = wide ? 32.0 : 20.0;
    final isCheck = _mode == MealFlowMode.check;

    final field = TextField(
      controller: _mealController,
      minLines: 2,
      maxLines: 4,
      maxLength: 300,
      textInputAction: TextInputAction.newline,
      onChanged: (_) => setState(() {}),
      buildCounter:
          (
            context, {
            required currentLength,
            required isFocused,
            required maxLength,
          }) {
            return Text(
              strings.charCount(currentLength, maxLength ?? 300),
              style: Theme.of(
                context,
              ).textTheme.labelSmall?.copyWith(color: colors.textTertiary),
            );
          },
      decoration: InputDecoration(
        hintText: strings.mealHint,
        alignLabelWithHint: true,
      ),
    );

    final slotPicker = DropdownButtonFormField<String>(
      initialValue: _slot,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: strings.mealType,
        contentPadding: const EdgeInsetsDirectional.fromSTEB(16, 14, 14, 14),
      ),
      items: [
        for (final slot in const ['breakfast', 'lunch', 'dinner', 'snack'])
          DropdownMenuItem(value: slot, child: Text(strings.slotLabel(slot))),
      ],
      onChanged: (value) {
        if (value != null) setState(() => _slot = value);
      },
    );

    final body = <Widget>[
      Text(strings.whatEating, style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: AppSpacing.sm),
      field,
      const SizedBox(height: AppSpacing.md),
      slotPicker,
      if (isCheck) ...[
        const SizedBox(height: AppSpacing.xl),
        if (!_hasText)
          _EmptyCheckCard(strings: strings)
        else ...[
          Row(
            children: [
              Expanded(
                child: Text(
                  strings.foundFoods(_check.foods.length),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              Text(
                strings.valuesEstimates,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: colors.textTertiary),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          for (final food in _check.foods) ...[
            _FoodCard(food: food, strings: strings),
            const SizedBox(height: AppSpacing.sm),
          ],
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: OutlinedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.add_rounded, size: 18),
              label: Text(strings.addFood),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(0, 42),
                padding: const EdgeInsetsDirectional.symmetric(horizontal: 16),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          _CheckSummary(check: _check, strings: strings),
        ],
      ] else ...[
        const SizedBox(height: AppSpacing.xl),
        Text(
          strings.quickAddTitle,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            _QuickAddChip(
              label: strings.ful,
              onPressed: () => _append(strings.ful),
            ),
            _QuickAddChip(
              label: strings.egg,
              onPressed: () => _append(strings.egg),
            ),
            _QuickAddChip(
              label: strings.baladiBread,
              onPressed: () => _append(strings.baladiBread),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xl),
        Text(
          strings.recentMeals,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: AppSpacing.sm),
        for (final meal in MockSmartPlateData.todayMeals.where(
          (m) => m.logged,
        )) ...[
          SmartPlateCard(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: 14,
              vertical: 10,
            ),
            onTap: () {
              AppHaptics.selection();
              _mealController.text = meal.description(strings.isArabic);
              _mealController.selection = TextSelection.collapsed(
                offset: _mealController.text.length,
              );
              setState(() {});
            },
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    meal.description(strings.isArabic),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.copyWith(color: colors.textPrimary),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  '${formatThousands(meal.calories)} ${strings.kcal}',
                  style: AppTypography.tabular(
                    Theme.of(context).textTheme.labelMedium!.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        const SizedBox(height: AppSpacing.xl),
        _NoteCard(
          icon: Icons.info_outline_rounded,
          text: strings.previewNotConnected,
        ),
      ],
      const SizedBox(height: AppSpacing.xl),
      Text(
        strings.generalWellnessDisclaimer,
        textAlign: TextAlign.center,
        style: Theme.of(
          context,
        ).textTheme.bodySmall?.copyWith(color: colors.textTertiary),
      ),
    ];

    return Scaffold(
      backgroundColor: colors.canvas,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: EdgeInsetsDirectional.fromSTEB(
                horizontal - 8,
                AppSpacing.sm,
                horizontal,
                AppSpacing.xs,
              ),
              child: Row(
                children: [
                  IconButton(
                    tooltip: strings.backAction,
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(Icons.arrow_back_rounded),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      isCheck ? strings.checkAMeal : strings.logMeal,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsetsDirectional.fromSTEB(
                  horizontal,
                  AppSpacing.md,
                  horizontal,
                  AppSpacing.xxl,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 720),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        AppSegmented<MealFlowMode>(
                          expanded: true,
                          options: [
                            AppSegmentOption(
                              value: MealFlowMode.log,
                              label: strings.logTab,
                            ),
                            AppSegmentOption(
                              value: MealFlowMode.check,
                              label: strings.checkFirst,
                            ),
                          ],
                          selected: _mode,
                          onChanged: _setMode,
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        ...body,
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _ActionBar(
        strings: strings,
        primaryLabel: isCheck ? strings.saveAnyway : strings.saveMeal,
        onPrimary: () {
          AppHaptics.medium();
          final messenger = ScaffoldMessenger.of(context);
          Navigator.of(context).maybePop();
          messenger.showSnackBar(
            SnackBar(
              content: Text(strings.previewNotConnected),
              behavior: SnackBarBehavior.floating,
            ),
          );
        },
      ),
    );
  }

  void _append(String value) {
    final current = _mealController.text.trim();
    _mealController.text = current.isEmpty ? value : '$current, $value';
    _mealController.selection = TextSelection.collapsed(
      offset: _mealController.text.length,
    );
    setState(() {});
  }
}

class _ActionBar extends StatelessWidget {
  const _ActionBar({
    required this.strings,
    required this.primaryLabel,
    required this.onPrimary,
  });

  final AppStrings strings;
  final String primaryLabel;
  final VoidCallback onPrimary;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppChrome.forest,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            AppSpacing.xl,
            AppSpacing.md,
            AppSpacing.xl,
            AppSpacing.md,
          ),
          child: Row(
            children: [
              Expanded(
                child: TextButton(
                  onPressed: () {
                    AppHaptics.selection();
                    Navigator.of(context).maybePop();
                  },
                  style: TextButton.styleFrom(
                    foregroundColor: SmartPlateColors.onForestPrimary,
                    minimumSize: const Size(0, 52),
                  ),
                  child: Text(strings.backAction),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                flex: 2,
                child: FilledButton(
                  onPressed: onPrimary,
                  child: Text(primaryLabel, maxLines: 1),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FoodCard extends StatelessWidget {
  const _FoodCard({required this.food, required this.strings});

  final MockParsedFoodItem food;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<SmartPlateColors>()!;
    return SmartPlateCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: colors.statusOnTrackBackground,
              borderRadius: BorderRadius.circular(AppRadii.md),
            ),
            child: Icon(
              Icons.restaurant_rounded,
              size: 20,
              color: colors.statusOnTrackForeground,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  food.name(strings.isArabic),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 2),
                Text(
                  food.portion(strings.isArabic),
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: colors.textTertiary),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Text(
            '${formatThousands(food.calories)} ${strings.kcal}',
            style: AppTypography.tabular(
              Theme.of(
                context,
              ).textTheme.labelLarge!.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class _CheckSummary extends StatelessWidget {
  const _CheckSummary({required this.check, required this.strings});

  final MockMealCheck check;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final over = check.todayAfterCalories > check.targetCalories;
    final delta = (check.todayAfterCalories - check.targetCalories).abs();

    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: AppChrome.forest,
        borderRadius: BorderRadius.circular(AppRadii.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            strings.thisMeal.toUpperCase(),
            style: AppTypography.eyebrow(
              color: AppChrome.mutedOnForest,
              languageCode: Localizations.localeOf(context).languageCode,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                formatThousands(check.totalCalories),
                style: AppTypography.displayHero(
                  color: SmartPlateColors.onForestPrimary,
                  languageCode: Localizations.localeOf(context).languageCode,
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Text(
                strings.kcal,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: SmartPlateColors.onForestSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'P${check.proteinG}g · C${check.carbsG}g · F${check.fatG}g',
            style: AppTypography.tabular(
              Theme.of(context).textTheme.bodySmall!.copyWith(
                color: SmartPlateColors.onForestSecondary,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Divider(color: Colors.white.withValues(alpha: 0.12), height: 1),
          const SizedBox(height: AppSpacing.lg),
          Text(
            strings.todayAfterMeal,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: SmartPlateColors.onForestSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            '${formatThousands(check.todayAfterCalories)} of '
            '${formatThousands(check.targetCalories)} ${strings.kcal}',
            style: AppTypography.tabular(
              Theme.of(context).textTheme.titleMedium!.copyWith(
                color: SmartPlateColors.onForestPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Container(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: 12,
                vertical: 6,
              ),
              decoration: BoxDecoration(
                color: Theme.of(
                  context,
                ).extension<SmartPlateColors>()!.statusOverTargetBackground,
                borderRadius: BorderRadius.circular(AppRadii.pill),
              ),
              child: Text(
                over ? strings.overBy(delta) : strings.underBy(delta),
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: Theme.of(
                    context,
                  ).extension<SmartPlateColors>()!.statusOverTargetForeground,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(AppRadii.lg),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: AppChrome.mint.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(AppRadii.md),
                  ),
                  child: const Icon(
                    Icons.lightbulb_outline_rounded,
                    color: AppChrome.mint,
                    size: 20,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        strings.lighterTip,
                        style: AppTypography.eyebrow(
                          color: AppChrome.mint,
                          languageCode: Localizations.localeOf(
                            context,
                          ).languageCode,
                          fontSize: 10.5,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        strings.lighterTipText,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: SmartPlateColors.onForestPrimary,
                          height: 1.45,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        strings.lighterTipSecondary,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: SmartPlateColors.onForestSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyCheckCard extends StatelessWidget {
  const _EmptyCheckCard({required this.strings});

  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<SmartPlateColors>()!;
    return _NoteCard(
      icon: Icons.fact_check_outlined,
      text: strings.foundFoods(0),
      muted: colors.textTertiary,
    );
  }
}

class _NoteCard extends StatelessWidget {
  const _NoteCard({required this.icon, required this.text, this.muted});

  final IconData icon;
  final String text;
  final Color? muted;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<SmartPlateColors>()!;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: colors.surfaceSecondary,
        borderRadius: BorderRadius.circular(AppRadii.card),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: muted ?? colors.textAccent, size: 20),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              text,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: colors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickAddChip extends StatelessWidget {
  const _QuickAddChip({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      label: Text(label),
      onPressed: onPressed,
      avatar: const Icon(Icons.add_rounded, size: 15),
    );
  }
}
