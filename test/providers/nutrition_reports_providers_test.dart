import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartplate/logic/providers.dart';
import 'package:smartplate/logic/services/nutrition_reports_service.dart';
import 'package:smartplate/models/meal.dart';
import 'package:smartplate/models/nutrients.dart';

void main() {
  final end = DateTime(2026, 12, 4);

  late ProviderContainer container;
  late StreamController<List<Meal>> controller;

  Meal meal(double calories, int daysAgo) => Meal(
    id: 'meal_$daysAgo',
    type: MealType.lunch,
    eatenAt: DateTime(end.year, end.month, end.day - daysAgo, 12),
    items: [
      MealItem(
        name: 'Test food',
        amount: 100,
        nutrients: Nutrients(calories: calories),
      ),
    ],
  );

  void setupContainer({
    ReportPeriod period = ReportPeriod.weekly,
    AsyncValue<double?> target = const AsyncData(2500.0),
  }) {
    controller = StreamController<List<Meal>>();

    container = ProviderContainer(
      overrides: [
        reportDateProvider.overrideWithValue(end),
        dailyCalorieTargetProvider.overrideWithValue(target),
        mealsForRangeProvider.overrideWith((ref, range) {
          final expectedStart = const NutritionReportsService().startDateFor(
            period,
            end,
          );

          expect(range.start, expectedStart);
          expect(range.end, end);

          return controller.stream;
        }),
      ],
    );

    final subscription = container.listen(
      nutritionReportProvider(period),
      (_, _) {},
      fireImmediately: true,
    );

    addTearDown(() async {
      subscription.close();
      container.dispose();
      await controller.close();
    });
  }

  Future<void> emitMeals(
    List<Meal> meals, {
    ReportPeriod period = ReportPeriod.weekly,
  }) async {
    final start = const NutritionReportsService().startDateFor(period, end);

    final provider = mealsForRangeProvider((start: start, end: end));

    final completer = Completer<void>();

    final subscription = container.listen(provider, (_, next) {
      if (next.hasValue &&
          identical(next.value, meals) &&
          !completer.isCompleted) {
        completer.complete();
      }
    });

    try {
      controller.add(meals);

      await completer.future.timeout(const Duration(seconds: 5));

      await container.pump();
    } finally {
      subscription.close();
    }
  }

  test('weekly report starts in loading state', () {
    setupContainer();

    expect(container.read(weeklyReportProvider).isLoading, true);
  });

  test('weekly provider returns seven days', () async {
    setupContainer();
    await emitMeals([]);

    final report = container.read(weeklyReportProvider).requireValue;

    expect(report.totalDays, 7);
    expect(report.entries, hasLength(7));
  });

  test('monthly provider returns thirty days', () async {
    setupContainer(period: ReportPeriod.monthly);

    await emitMeals([], period: ReportPeriod.monthly);

    final report = container.read(monthlyReportProvider).requireValue;

    expect(report.totalDays, 30);
    expect(report.entries, hasLength(30));
  });

  test('weekly provider calculates average calories', () async {
    setupContainer();

    await emitMeals([meal(2100, 0), meal(1400, 1)]);

    final report = container.read(weeklyReportProvider).requireValue;

    expect(report.averageDailyCalories, 500);
    expect(report.averageLoggedCalories, 1750);
  });

  test('monthly provider calculates average calories', () async {
    setupContainer(period: ReportPeriod.monthly);

    await emitMeals([meal(3000, 0)], period: ReportPeriod.monthly);

    final report = container.read(monthlyReportProvider).requireValue;

    expect(report.averageDailyCalories, 100);
  });

  test('provider counts days within target', () async {
    setupContainer();

    await emitMeals([meal(2000, 0), meal(2500, 1), meal(2700, 2)]);

    final report = container.read(weeklyReportProvider).requireValue;

    expect(report.daysWithinTarget, 2);
    expect(report.daysAboveTarget, 1);
  });

  test('provider handles missing calorie target', () async {
    setupContainer(target: const AsyncData(null));

    await emitMeals([meal(2000, 0)]);

    final report = container.read(weeklyReportProvider).requireValue;

    expect(report.daysWithinTarget, isNull);
    expect(report.trend, ReportTrend.insufficientData);
  });

  test('provider handles loading calorie target', () async {
    setupContainer(target: const AsyncLoading());

    await emitMeals([meal(2000, 0)]);

    expect(container.read(weeklyReportProvider).isLoading, true);
  });

  test('provider handles calorie target errors', () async {
    setupContainer(
      target: AsyncError(StateError('Profile unavailable'), StackTrace.current),
    );

    await emitMeals([]);

    expect(container.read(weeklyReportProvider).hasError, true);
  });

  test('invalid target becomes AsyncError', () async {
    setupContainer(target: const AsyncData(-100.0));

    await emitMeals([]);

    expect(container.read(weeklyReportProvider).hasError, true);
  });

  test('weekly report reacts to meal updates', () async {
    setupContainer();

    await emitMeals([meal(1000, 0)]);

    expect(
      container.read(weeklyReportProvider).requireValue.totals.calories,
      1000,
    );

    await emitMeals([meal(1000, 0), meal(1500, 1)]);

    final report = container.read(weeklyReportProvider).requireValue;

    expect(report.totals.calories, 2500);
    expect(report.loggedDays, 2);
  });

  test('provider exposes chart-ready values', () async {
    setupContainer();

    await emitMeals([meal(1800, 0)]);

    final report = container.read(weeklyReportProvider).requireValue;

    expect(report.entries.first.chartX, 0);
    expect(report.entries.first.chartY, isNull);
    expect(report.entries.last.chartX, 6);
    expect(report.entries.last.chartY, 1800);
  });
}
