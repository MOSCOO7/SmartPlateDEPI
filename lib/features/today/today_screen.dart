import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../logic/providers.dart';

import '../../app/app_motion.dart';
import '../../app/app_strings.dart';
import '../../app/app_theme.dart';
import '../../app/number_format.dart';
import '../../data/mock_smartplate_data.dart';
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
          child: const Text('Retry loading dashboard'),
        ),
      );
    }

    if (profileState.isLoading ||
        summaryState.isLoading ||
        mealsState.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final profile = profileState.value;
    final nutrition = summaryState.requireValue;
    final records = mealsState.requireValue;

    if (nutrition.target == null) {
      return const Center(child: Text('Please complete your calorie profile.'));
    }

    final summary = MockDailySummary(
      consumedCalories: nutrition.consumedCalories.round(),
      targetCalories: nutrition.target!.round(),
      proteinConsumed: nutrition.totals.proteinG.round(),
      proteinTarget: 0,
      carbsConsumed: nutrition.totals.carbsG.round(),
      carbsTarget: 0,
      fatConsumed: nutrition.totals.fatG.round(),
      fatTarget: 0,
      mealsLogged: records.length,
      mealsTotal: records.length,
    );

    final meals = records.map((meal) {
      return MockMealEntry(
        slotKey: meal.type.name,
        time: TimeOfDay.fromDateTime(meal.eatenAt.toLocal()).format(context),
        descriptionEn: meal.items.map((item) => item.name).join(', '),
        descriptionAr: meal.items
            .map((item) => item.nameAr ?? item.name)
            .join(', '),
        calories: meal.totals.calories.round(),
        proteinG: meal.totals.proteinG.round(),
        carbsG: meal.totals.carbsG.round(),
        fatG: meal.totals.fatG.round(),
      );
    }).toList();

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 900;
        final horizontal = constraints.maxWidth >= 700 ? 28.0 : 20.0;

        final header = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            EyebrowLabel(strings.todayEyebrow),
            const SizedBox(height: AppSpacing.sm),
            Text(
              strings.greeting(
                profile?.displayName == null &&
                        userName?.trim().isNotEmpty == true
                    ? userName!.trim()
                    : (profile?.displayName ?? 'User'),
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

        final tip = WellnessTipCard(
          eyebrow: strings.tipOfTheDay,
          text: strings.tipText,
          icon: Icons.eco_outlined,
        );

        final mealsSection = _MealsSection(
          strings: strings,
          meals: meals,
          summary: summary,
          onOpenHistory: onOpenHistory,
          onOpenMeal: onCheckMeal,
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
                        const SizedBox(height: AppSpacing.xl),
                        tip,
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
                        Text(
                          strings.isArabic
                              ? 'بياناتك اليومية'
                              : 'Your daily nutrition data',
                          textAlign: TextAlign.start,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: Theme.of(context)
                                    .extension<SmartPlateColors>()!
                                    .textTertiary,
                              ),
                        ),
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
              tip,
              const SizedBox(height: AppSpacing.lg),
              Text(
                strings.isArabic
                    ? 'بياناتك اليومية'
                    : 'Your daily nutrition data',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context)
                      .extension<SmartPlateColors>()!
                      .textTertiary,
                ),
              ),
            ],
          ],
        );

        return RefreshIndicator(
          onRefresh: () async {
            AppHaptics.light();
            ref.invalidate(profileProvider);
            ref.invalidate(todayMealsProvider);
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
  final MockDailySummary summary;

  @override
  Widget build(BuildContext context) {
    final remaining = summary.remainingCalories;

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
                progress: summary.calorieProgress,
                remaining: remaining,
                label: strings.kcalLeft,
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
                      '${formatThousands(summary.targetCalories)} ${strings.kcal}',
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
                      '${summary.proteinConsumed} g',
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
                      '${summary.carbsConsumed} g',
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
                      '${summary.fatConsumed} g',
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
  final int remaining;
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
                  formatThousands(remaining),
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
    required this.onOpenMeal,
  });

  final AppStrings strings;
  final List<MockMealEntry> meals;
  final MockDailySummary summary;
  final VoidCallback onOpenHistory;
  final VoidCallback onOpenMeal;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<SmartPlateColors>()!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeading(
          strings.todaysMeals,
          trailing: GestureDetector(
            onTap: onOpenHistory,
            child: Text(
              '${summary.mealsLogged} meals logged',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: colors.textTertiary),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        SmartPlateCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              for (var i = 0; i < meals.length; i++) ...[
                _MealRow(strings: strings, meal: meals[i], onTap: onOpenMeal),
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

class _MealRow extends StatelessWidget {
  const _MealRow({
    required this.strings,
    required this.meal,
    required this.onTap,
  });

  final AppStrings strings;
  final MockMealEntry meal;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<SmartPlateColors>()!;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpacing.lg,
          AppSpacing.md,
          AppSpacing.lg,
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
                meal.slotKey == 'snack'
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
                    meal.time.isEmpty
                        ? strings.slotLabel(meal.slotKey)
                        : '${strings.slotLabel(meal.slotKey)} · ${meal.time}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: colors.textTertiary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    meal.description(strings.isArabic),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: meal.logged
                          ? colors.textPrimary
                          : colors.textTertiary,
                      fontWeight: meal.logged
                          ? FontWeight.w600
                          : FontWeight.w500,
                    ),
                  ),
                  if (meal.logged) ...[
                    const SizedBox(height: 3),
                    Text(
                      'P ${meal.proteinG} · C ${meal.carbsG} · F ${meal.fatG}',
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: colors.textTertiary, fontSize: 11),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            if (meal.logged)
              Text(
                '${meal.calories} ${strings.kcal}',
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(fontWeight: FontWeight.w700),
              )
            else
              TextButton(onPressed: onTap, child: Text(strings.addDinner)),
          ],
        ),
      ),
    );
  }
}
