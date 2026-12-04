import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/nutrition_reports_service.dart';
import 'data_providers.dart';

final nutritionReportsServiceProvider = Provider<NutritionReportsService>((
  ref,
) {
  return const NutritionReportsService();
});

final reportDateProvider = Provider<DateTime>((ref) {
  final now = DateTime.now();

  final midnight = DateTime(now.year, now.month, now.day + 1);

  final timer = Timer(midnight.difference(now), ref.invalidateSelf);

  ref.onDispose(timer.cancel);

  return DateTime(now.year, now.month, now.day);
});

final nutritionReportProvider =
    Provider.family<AsyncValue<NutritionReport>, ReportPeriod>((ref, period) {
      final service = ref.watch(nutritionReportsServiceProvider);

      final end = ref.watch(reportDateProvider);
      final start = service.startDateFor(period, end);

      final meals = ref.watch(mealsForRangeProvider((start: start, end: end)));

      final target = ref.watch(dailyCalorieTargetProvider);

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

      try {
        return AsyncData(
          service.generate(
            period: period,
            meals: meals.requireValue,
            target: target.requireValue,
            endDate: end,
          ),
        );
      } catch (error, stackTrace) {
        return AsyncError(error, stackTrace);
      }
    });

final weeklyReportProvider = Provider<AsyncValue<NutritionReport>>((ref) {
  return ref.watch(nutritionReportProvider(ReportPeriod.weekly));
});

final monthlyReportProvider = Provider<AsyncValue<NutritionReport>>((ref) {
  return ref.watch(nutritionReportProvider(ReportPeriod.monthly));
});
