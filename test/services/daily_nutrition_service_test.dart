import 'package:flutter_test/flutter_test.dart';
import 'package:smartplate/logic/services/daily_nutrition_service.dart';
import 'package:smartplate/models/meal.dart';
import 'package:smartplate/models/nutrients.dart';

void main() {
  const service = DailyNutritionService();
  final day = DateTime(2026, 12, 4);

  Meal meal(double calories, {DateTime? date}) => Meal(
    id: '',
    type: MealType.lunch,
    eatenAt: date ?? day,
    items: [
      MealItem(
        name: 'Test food',
        amount: 100,
        nutrients: Nutrients(
          calories: calories,
          proteinG: 10,
          carbsG: 20,
          fatG: 5,
        ),
      ),
    ],
  );

  DailyNutritionSummary summarize(List<Meal> meals, {double? target = 2500}) =>
      service.summarize(meals: meals, target: target, day: day);

  MealCheckResult check(
    double consumed,
    double planned, {
    double? target = 2500,
  }) => service.checkCalories(
    consumedCalories: consumed,
    plannedCalories: planned,
    target: target,
  );

  test('empty day has zero calories', () {
    final result = summarize([]);
    expect(result.consumedCalories, 0);
    expect(result.mealCount, 0);
  });

  test('sums calories from multiple meals', () {
    final result = summarize([meal(500), meal(700), meal(300)]);

    expect(result.consumedCalories, 1500);
    expect(result.mealCount, 3);
  });

  test('sums all macronutrients', () {
    final result = summarize([meal(500), meal(600)]);

    expect(result.totals.proteinG, 20);
    expect(result.totals.carbsG, 40);
    expect(result.totals.fatG, 10);
  });

  test('excludes meals from other dates', () {
    final result = summarize([
      meal(500),
      meal(900, date: DateTime(2026, 12, 3)),
      meal(800, date: DateTime(2026, 12, 5)),
    ]);

    expect(result.consumedCalories, 500);
    expect(result.mealCount, 1);
  });

  test('calculates remaining calories', () {
    expect(summarize([meal(1800)]).remainingCalories, 700);
  });

  test('preserves negative remaining calories', () {
    expect(summarize([meal(2800)]).remainingCalories, -300);
  });

  test('calculates calorie progress', () {
    expect(summarize([meal(1250)]).progress, 0.5);
  });

  test('reports calories above target', () {
    final result = summarize([meal(2800)]);

    expect(result.overByCalories, 300);
    expect(result.isWithinTarget, false);
  });

  test('supports a missing daily target', () {
    final result = summarize([meal(500)], target: null);

    expect(result.consumedCalories, 500);
    expect(result.remainingCalories, isNull);
    expect(result.progress, isNull);
    expect(result.isWithinTarget, isNull);
  });

  test('rejects a zero target', () {
    expect(() => summarize([], target: 0), throwsArgumentError);
  });

  test('rejects a negative target', () {
    expect(() => summarize([], target: -100), throwsArgumentError);
  });

  test('rejects invalid stored nutrition', () {
    expect(() => summarize([meal(double.nan)]), throwsArgumentError);
  });

  test('planned meal within target', () {
    final result = check(1800, 500);

    expect(result.status, MealCheckStatus.withinTarget);
    expect(result.projectedCalories, 2300);
    expect(result.remainingCalories, 200);
    expect(result.overByCalories, 0);
    expect(result.message, 'Within target');
  });

  test('exact target is within target', () {
    final result = check(1800, 700);

    expect(result.status, MealCheckStatus.withinTarget);
    expect(result.remainingCalories, 0);
  });

  test('planned meal exceeds target', () {
    final result = check(1800, 900);

    expect(result.status, MealCheckStatus.overTarget);
    expect(result.overByCalories, 200);
    expect(result.remainingCalories, -200);
  });

  test('already over target before planned meal', () {
    final result = check(2700, 300);

    expect(result.status, MealCheckStatus.overTarget);
    expect(result.overByCalories, 500);
  });

  test('meal check handles missing target', () {
    final result = check(1800, 500, target: null);

    expect(result.status, MealCheckStatus.targetNotSet);
    expect(result.projectedCalories, 2300);
    expect(result.overByCalories, isNull);
  });

  test('rejects negative planned calories', () {
    expect(() => check(1800, -100), throwsArgumentError);
  });

  test('rejects infinite planned calories', () {
    expect(() => check(1800, double.infinity), throwsArgumentError);
  });

  test('checks a complete planned meal', () {
    final summary = summarize([meal(1800)]);

    final result = service.checkMeal(summary: summary, plannedMeal: meal(500));

    expect(result.projectedCalories, 2300);
    expect(result.isWithinTarget, true);
    expect(summary.consumedCalories, 1800);
    expect(summary.mealCount, 1);
  });
}
