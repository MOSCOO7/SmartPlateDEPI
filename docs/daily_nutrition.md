# Daily Nutrition and Check Before You Eat

## Overview

DailyNutritionService calculates daily nutritional totals,
remaining calories and projected calorie consumption.

The service separates business logic from UI screens.

## Daily Nutrition Summary

DailyNutritionSummary exposes:

- Total calories consumed
- Total protein, carbohydrates and fat
- Number of meals
- Daily calorie target
- Remaining calories
- Calories above target
- Progress toward the target
- Whether consumption is within the target

Only meals belonging to the selected local calendar date
are included in the calculation.

## Formulas

    consumed = sum of today's meal calories

    remaining = daily target - consumed

    progress = consumed / daily target

    projected = consumed + planned meal calories

    overBy = max(0, projected - daily target)

Negative remaining calories are preserved.

## Check Before You Eat

The service evaluates planned meals without saving them.

Available statuses:

- withinTarget
- overTarget
- targetNotSet

A projected total equal to the daily target is considered
within the target.

## Example

Daily target: 2500 kcal
Consumed: 1800 kcal
Remaining: 700 kcal

Planned meal of 500 kcal:

- Projected total: 2300 kcal
- Remaining: 200 kcal
- Status: Within target

Planned meal of 900 kcal:

- Projected total: 2700 kcal
- Remaining: -200 kcal
- Status: Over by 200 calories

## Riverpod Providers

Import:

    import 'package:smartplate/logic/providers.dart';

Available providers:

| Provider | Purpose |
|---|---|
| dailyNutritionServiceProvider | Nutrition calculation service |
| dailyNutritionSummaryProvider | Complete daily nutrition summary |
| dailyTotalCaloriesProvider | Calories consumed today |
| remainingCaloriesProvider | Remaining daily calories |
| checkBeforeYouEatProvider(calories) | Planned meal evaluation |

## UI Integration

Inside a ConsumerWidget:

    final summary = ref.watch(dailyNutritionSummaryProvider);

    final consumed = ref.watch(dailyTotalCaloriesProvider);

    final remaining = ref.watch(remainingCaloriesProvider);

    final check = ref.watch(
      checkBeforeYouEatProvider(500),
    );

Screens should handle loading, error and data states.

For a meal calculated by MealLoggingService:

    final check = ref.watch(
      checkBeforeYouEatProvider(meal.totals.calories),
    );

The meal is not persisted until the user confirms saving.

## Validation

The service rejects:

- Non-positive calorie targets
- Non-finite calorie targets
- Negative nutritional values
- Non-finite nutritional values
- Invalid planned calorie amounts
- Non-finite projected totals

Missing targets are supported without inventing values.

## Automated Tests

32 automated tests passed:

- Daily nutrition service: 20
- Daily nutrition providers: 12

Tests cover calculations, date filtering, boundary cases,
missing targets, invalid values and reactive meal updates.

## Verification Commands

    flutter test test/services/daily_nutrition_service_test.dart

    flutter test test/providers/daily_nutrition_providers_test.dart

    flutter test

## Known Limitations

- Live Firestore integration requires verification.
- Midnight transitions require dedicated tests.
- Live target changes require additional integration tests.
- Screen integration remains a separate assignment.
- Calorie targets are estimates, not medical recommendations.
- English status messages require localization in the UI.
