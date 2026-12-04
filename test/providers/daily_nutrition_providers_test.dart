import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartplate/logic/providers.dart';
import 'package:smartplate/logic/services/daily_nutrition_service.dart';
import 'package:smartplate/models/meal.dart';
import 'package:smartplate/models/nutrients.dart';

void main() {
  late ProviderContainer container;
  late StreamController<List<Meal>> mealsController;

  Meal meal(double calories) => Meal(
    id: 'test_meal',
    type: MealType.lunch,
    eatenAt: DateTime.now(),
    items: [
      MealItem(
        name: 'Test food',
        amount: 100,
        nutrients: Nutrients(calories: calories),
      ),
    ],
  );

  void setupContainer({AsyncValue<double?> target = const AsyncData(2500.0)}) {
    mealsController = StreamController<List<Meal>>();

    container = ProviderContainer(
      overrides: [
        todayMealsProvider.overrideWith((ref) => mealsController.stream),
        dailyCalorieTargetProvider.overrideWithValue(target),
      ],
    );

    final subscription = container.listen(
      dailyNutritionSummaryProvider,
      (_, _) {},
      fireImmediately: true,
    );

    addTearDown(() async {
      subscription.close();
      container.dispose();
      await mealsController.close();
    });
  }

  Future<void> emitMeals(List<Meal> meals) async {
    final completer = Completer<void>();

    final subscription = container.listen(todayMealsProvider, (_, next) {
      if (next.hasValue &&
          identical(next.value, meals) &&
          !completer.isCompleted) {
        completer.complete();
      }
    });

    try {
      mealsController.add(meals);
      await completer.future.timeout(const Duration(seconds: 5));
      await container.pump();
    } finally {
      subscription.close();
    }
  }

  test('summary starts in loading state', () {
    setupContainer();

    expect(container.read(dailyNutritionSummaryProvider).isLoading, true);
  });

  test('empty day returns zero consumed calories', () async {
    setupContainer();
    await emitMeals([]);

    expect(container.read(dailyTotalCaloriesProvider).requireValue, 0);
  });

  test('calculates total calories', () async {
    setupContainer();
    await emitMeals([meal(500), meal(700)]);

    expect(container.read(dailyTotalCaloriesProvider).requireValue, 1200);
  });

  test('calculates remaining calories', () async {
    setupContainer();
    await emitMeals([meal(1800)]);

    expect(container.read(remainingCaloriesProvider).requireValue, 700);
  });

  test('planned meal is within target', () async {
    setupContainer();
    await emitMeals([meal(1800)]);

    final result = container.read(checkBeforeYouEatProvider(500)).requireValue;

    expect(result.status, MealCheckStatus.withinTarget);
    expect(result.projectedCalories, 2300);
  });

  test('planned meal exceeds target', () async {
    setupContainer();
    await emitMeals([meal(1800)]);

    final result = container.read(checkBeforeYouEatProvider(900)).requireValue;

    expect(result.status, MealCheckStatus.overTarget);
    expect(result.overByCalories, 200);
  });

  test('exact target is accepted', () async {
    setupContainer();
    await emitMeals([meal(1800)]);

    final result = container.read(checkBeforeYouEatProvider(700)).requireValue;

    expect(result.isWithinTarget, true);
    expect(result.remainingCalories, 0);
  });

  test('handles a missing target', () async {
    setupContainer(target: const AsyncData(null));
    await emitMeals([meal(500)]);

    expect(container.read(remainingCaloriesProvider).requireValue, isNull);

    expect(
      container.read(checkBeforeYouEatProvider(300)).requireValue.status,
      MealCheckStatus.targetNotSet,
    );
  });

  test('invalid target becomes AsyncError', () async {
    setupContainer(target: const AsyncData(-100.0));
    await emitMeals([]);

    expect(container.read(dailyNutritionSummaryProvider).hasError, true);
  });

  test('invalid planned calories become AsyncError', () async {
    setupContainer();
    await emitMeals([meal(500)]);

    expect(container.read(checkBeforeYouEatProvider(-100)).hasError, true);
  });

  test('daily totals react to meal changes', () async {
    setupContainer();

    await emitMeals([meal(500)]);

    expect(container.read(dailyTotalCaloriesProvider).requireValue, 500);

    await emitMeals([meal(500), meal(700)]);

    expect(container.read(dailyTotalCaloriesProvider).requireValue, 1200);

    expect(container.read(remainingCaloriesProvider).requireValue, 1300);
  });

  test('checking a meal does not change consumed calories', () async {
    setupContainer();
    await emitMeals([meal(1800)]);

    final result = container.read(checkBeforeYouEatProvider(500)).requireValue;

    expect(result.projectedCalories, 2300);

    expect(container.read(dailyTotalCaloriesProvider).requireValue, 1800);
  });
}
