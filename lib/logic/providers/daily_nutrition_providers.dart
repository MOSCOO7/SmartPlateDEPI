import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/daily_nutrition_service.dart';
import 'data_providers.dart';

AsyncValue<T> _guardSync<T>(T Function() operation) {
  try {
    return AsyncData<T>(operation());
  } catch (error, stackTrace) {
    return AsyncError<T>(error, stackTrace);
  }
}

final dailyNutritionServiceProvider = Provider<DailyNutritionService>((ref) {
  return const DailyNutritionService();
});

final dailyNutritionSummaryProvider =
    Provider<AsyncValue<DailyNutritionSummary>>((ref) {
      final meals = ref.watch(todayMealsProvider);
      final target = ref.watch(dailyCalorieTargetProvider);
      final service = ref.watch(dailyNutritionServiceProvider);

      if (meals.hasError) {
        return AsyncError(meals.error!, meals.stackTrace ?? StackTrace.current);
      }

      if (target.hasError) {
        return AsyncError(
          target.error!,
          target.stackTrace ?? StackTrace.current,
        );
      }

      if (meals.isLoading || target.isLoading) {
        return const AsyncLoading();
      }

      return _guardSync<DailyNutritionSummary>(() {
        return service.summarize(
          meals: meals.requireValue,
          target: target.requireValue,
        );
      });
    });

final dailyTotalCaloriesProvider = Provider<AsyncValue<double>>((ref) {
  return ref
      .watch(dailyNutritionSummaryProvider)
      .whenData((summary) => summary.consumedCalories);
});

final remainingCaloriesProvider = Provider<AsyncValue<double?>>((ref) {
  return ref
      .watch(dailyNutritionSummaryProvider)
      .whenData((summary) => summary.remainingCalories);
});

final checkBeforeYouEatProvider =
    Provider.family<AsyncValue<MealCheckResult>, double>((
      ref,
      plannedCalories,
    ) {
      final summary = ref.watch(dailyNutritionSummaryProvider);
      final service = ref.watch(dailyNutritionServiceProvider);

      if (summary.hasError) {
        return AsyncError(
          summary.error!,
          summary.stackTrace ?? StackTrace.current,
        );
      }

      if (summary.isLoading) {
        return const AsyncLoading();
      }

      return _guardSync<MealCheckResult>(() {
        final data = summary.requireValue;

        return service.checkCalories(
          consumedCalories: data.consumedCalories,
          plannedCalories: plannedCalories,
          target: data.target,
        );
      });
    });
