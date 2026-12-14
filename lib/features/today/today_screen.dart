import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../logic/providers.dart';

import '../../app/app_motion.dart';
import '../../app/app_strings.dart';
import '../../app/app_theme.dart';
import '../../app/number_format.dart';
import '../../logic/services/daily_nutrition_service.dart';
import '../../models/meal.dart';
import '../log_meal/meal_details_sheet.dart';
import '../../widgets/smart_plate_card.dart';

class TodayScreen extends ConsumerWidget {
  const TodayScreen({
    required this.onLogMeal,
    required this.onCheckMeal,
    required this.onOpenHistory,
    this.userName,
    super.key,
  });

  final VoidCallback onLogMeal;
  final VoidCallback onCheckMeal;
  final VoidCallback onOpenHistory;
  final String? userName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppStrings.of(context);
    final profileState = ref.watch(profileProvider);
    final summaryState = ref.watch(dailyNutritionSummaryProvider);
    final mealsState = ref.watch(todayMealsProvider);

    if (profileState.hasError || summaryState.hasError || mealsState.hasError) {
      return Center(
        child: FilledButton(
          onPressed: () {
            ref.invalidate(profileProvider);
            ref.invalidate(todayMealsProvider);
          },
          child: Text(
            strings.text('Retry loading dashboard', 'أعد تحميل ملخص اليوم'),
          ),
        ),
      );
    }

    if (profileState.isLoading ||
        summaryState.isLoading ||
        mealsState.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final profile = profileState.value;
    final summary = summaryState.requireValue;
    final meals = mealsState.requireValue;
    final date = ref.watch(reportDateProvider);

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 900;
        final horizontal = constraints.maxWidth >= 700 ? 28.0 : 20.0;

        final header = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            EyebrowLabel(
              MaterialLocalizations.of(context).formatFullDate(date),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              strings.greeting(
                profile?.displayName == null &&
                        userName?.trim().isNotEmpty == true
                    ? userName!.trim()
                    : (profile?.displayName ??
                          strings.text('User', 'المستخدم')),
                DateTime.now().hour,
              ),
              style: Theme.of(context).textTheme.headlineLarge,
            ),
          ],
        );

        final summaryHero = _SummaryHero(strings: strings, summary: summary);

        final actions = _MealActions(
          strings: strings,
          onLogMeal: onLogMeal,
          onCheckMeal: onCheckMeal,
        );

        final mealsSection = _MealsSection(
          strings: strings,
          meals: meals,
          summary: summary,
          onOpenHistory: onOpenHistory,
          onLogMeal: onLogMeal,
        );

        final content = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            header,
            const SizedBox(height: AppSpacing.xl),
            if (wide)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 6,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        summaryHero,
                        const SizedBox(height: AppSpacing.md),
                        actions,
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xxl),
                  Expanded(
                    flex: 5,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        mealsSection,
                        const SizedBox(height: AppSpacing.lg),
                      ],
                    ),
                  ),
                ],
              )
            else ...[
              summaryHero,
              const SizedBox(height: AppSpacing.md),
              actions,
              const SizedBox(height: AppSpacing.xxl),
              mealsSection,
              const SizedBox(height: AppSpacing.lg),
            ],
          ],
        );

        return RefreshIndicator(
          onRefresh: () async {
            AppHaptics.light();
            ref.invalidate(profileProvider);
            ref.invalidate(todayMealsProvider);
            try {
              await Future.wait([
                ref.read(profileProvider.future),
                ref.read(todayMealsProvider.future),
              ]);
            } catch (_) {
              // The dashboard renders the provider error and offers retry.
            }
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsetsDirectional.fromSTEB(
              horizontal,
              AppSpacing.md,
              horizontal,
              wide ? AppSpacing.xxl : AppSpacing.xxl + 88,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1060),
                child: content,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SummaryHero extends StatelessWidget {
  const _SummaryHero({required this.strings, required this.summary});

  final AppStrings strings;
  final DailyNutritionSummary summary;

  @override
  Widget build(BuildContext context) {
    final remaining = summary.remainingCalories;
    final target = summary.target;

    return SmartPlateCard(
      color: AppChrome.forest,
      borderColor: Colors.transparent,
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              _CalorieRing(
                progress: summary.progress ?? 0,
                remaining: remaining,
                label: remaining == null
                    ? strings.text('No target', 'بدون هدف')
                    : remaining < 0
                    ? strings.text('kcal over target', 'سعرة فوق الهدف')
                    : strings.kcalLeft,
              ),
              const SizedBox(width: AppSpacing.xl),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      strings.eaten,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: SmartPlateColors.onForestSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Flexible(
                          child: Text(
                            formatThousands(summary.consumedCalories),
                            style: TextStyle(
                              fontFamily: 'Space Grotesk',
                              fontSize: 27,
                              fontWeight: FontWeight.w700,
                              color: SmartPlateColors.onForestPrimary,
                              height: 1.05,
                              letterSpacing: -0.5,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          strings.kcal,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: SmartPlateColors.onForestSecondary,
                              ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      strings.dailyTarget,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: SmartPlateColors.onForestSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      target == null
                          ? strings.notSet
                          : '${formatThousands(target)} ${strings.kcal}',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: SmartPlateColors.onForestPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          Container(height: 1, color: Colors.white.withValues(alpha: 0.10)),
          const SizedBox(height: AppSpacing.lg),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  children: [
                    Text(
                      strings.protein,
                      style: const TextStyle(color: Colors.white70),
                    ),
                    Text(
                      '${summary.totals.proteinG.toStringAsFixed(1)} ${strings.grams}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  children: [
                    Text(
                      strings.carbs,
                      style: const TextStyle(color: Colors.white70),
                    ),
                    Text(
                      '${summary.totals.carbsG.toStringAsFixed(1)} ${strings.grams}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  children: [
                    Text(
                      strings.fat,
                      style: const TextStyle(color: Colors.white70),
                    ),
                    Text(
                      '${summary.totals.fatG.toStringAsFixed(1)} ${strings.grams}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CalorieRing extends StatelessWidget {
  const _CalorieRing({
    required this.progress,
    required this.remaining,
    required this.label,
  });

  final double progress;
  final double? remaining;
  final String label;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 146,
      height: 146,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: progress.clamp(0.0, 1.0)),
              duration: AppMotion.duration(context, AppMotion.slow),
              curve: AppMotion.emphasizedDecelerate,
              builder: (context, value, _) => CircularProgressIndicator(
                value: value,
                strokeWidth: 10,
                strokeCap: StrokeCap.round,
                color: AppChrome.mint,
                backgroundColor: Colors.white.withValues(alpha: 0.13),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  remaining == null ? '—' : formatThousands(remaining!.abs()),
                  style: TextStyle(
                    fontFamily: 'Space Grotesk',
                    fontSize: 31,
                    fontWeight: FontWeight.w700,
                    color: SmartPlateColors.onForestPrimary,
                    height: 1,
                    letterSpacing: -0.8,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: SmartPlateColors.onForestSecondary,
                    fontSize: 11,
                    height: 1.2,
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

class _MealActions extends StatelessWidget {
  const _MealActions({
    required this.strings,
    required this.onLogMeal,
    required this.onCheckMeal,
  });

  final AppStrings strings;
  final VoidCallback onLogMeal;
  final VoidCallback onCheckMeal;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final stacked = constraints.maxWidth < 340;
        final logButton = FilledButton.icon(
          onPressed: onLogMeal,
          icon: const Icon(Icons.add_rounded, size: 20),
          label: Text(strings.logAMeal, maxLines: 1),
        );
        final checkButton = OutlinedButton.icon(
          onPressed: onCheckMeal,
          icon: const Icon(Icons.fact_check_outlined, size: 19),
          label: Text(
            strings.checkBeforeEating,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        );

        if (stacked) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              logButton,
              const SizedBox(height: AppSpacing.sm),
              checkButton,
            ],
          );
        }
        return Row(
          children: [
            Expanded(child: logButton),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: checkButton),
          ],
        );
      },
    );
  }
}

class _MealsSection extends StatelessWidget {
  const _MealsSection({
    required this.strings,
    required this.meals,
    required this.summary,
    required this.onOpenHistory,
    required this.onLogMeal,
  });

  final AppStrings strings;
  final List<Meal> meals;
  final DailyNutritionSummary summary;
  final VoidCallback onOpenHistory;
  final VoidCallback onLogMeal;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<SmartPlateColors>()!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeading(
          strings.todaysMeals,
          trailing: TextButton(
            onPressed: onOpenHistory,
            child: Text(
              strings.mealsLogged(summary.mealCount),
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: colors.textTertiary),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        if (meals.isEmpty)
          SmartPlateCard(
            child: ListTile(
              title: Text(strings.noMealsToday),
              trailing: TextButton(
                onPressed: onLogMeal,
                child: Text(strings.addMeal),
              ),
            ),
          )
        else
          SmartPlateCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (var i = 0; i < meals.length; i++) ...[
                  _MealRow(strings: strings, meal: meals[i]),
                  if (i < meals.length - 1)
                    Divider(
                      height: 1,
                      indent: AppSpacing.lg,
                      endIndent: AppSpacing.lg,
                      color: colors.borderSubtle,
                    ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

class _MealRow extends ConsumerWidget {
  const _MealRow({required this.strings, required this.meal});

  final AppStrings strings;
  final Meal meal;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).extension<SmartPlateColors>()!;
    final time = TimeOfDay.fromDateTime(meal.eatenAt.toLocal()).format(context);
    final totals = meal.totals;
    final canDelete =
        ref.watch(currentUserIdProvider).value != null && meal.id.isNotEmpty;
    return InkWell(
      onTap: () => showMealDetails(context, meal),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpacing.lg,
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.md,
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: colors.surfaceSecondary,
                borderRadius: BorderRadius.circular(AppRadii.md),
              ),
              child: Icon(
                meal.type == MealType.snack
                    ? Icons.local_cafe_outlined
                    : Icons.restaurant_outlined,
                size: 20,
                color: colors.textAccent,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${strings.slotLabel(meal.type.name)} · $time',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: colors.textTertiary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    meal.items
                        .map(
                          (item) => strings.isArabic
                              ? item.nameAr ?? item.name
                              : item.name,
                        )
                        .join(', '),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: colors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${strings.protein} ${totals.proteinG.round()} · ${strings.carbs} ${totals.carbsG.round()} · ${strings.fat} ${totals.fatG.round()}',
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: colors.textTertiary, fontSize: 11),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(
              '${totals.calories.round()} ${strings.kcal}',
              style: Theme.of(context).textTheme.labelLarge
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            if (canDelete) ...[
              const SizedBox(width: AppSpacing.xs),
              IconButton(
                tooltip: strings.text('Delete meal', 'حذف الوجبة'),
                visualDensity: VisualDensity.compact,
                icon: Icon(
                  Icons.delete_outline_rounded,
                  size: 20,
                  color: colors.textTertiary,
                ),
                onPressed: () => confirmAndDeleteMeal(context, ref, meal),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
