import 'package:flutter_test/flutter_test.dart';
import 'package:smartplate/logic/services/nutrition_reports_service.dart';
import 'package:smartplate/models/meal.dart';
import 'package:smartplate/models/nutrients.dart';

void main() {
  const service = NutritionReportsService();

  final end = DateTime(2026, 12, 4);

  Meal meal(double calories, int daysAgo) => Meal(
    id: '',
    type: MealType.lunch,
    eatenAt: DateTime(end.year, end.month, end.day - daysAgo, 12),
    items: [
      MealItem(
        name: 'Test food',
        amount: 100,
        nutrients: Nutrients(
          calories: calories,
          proteinG: 20,
          carbsG: 30,
          fatG: 10,
        ),
      ),
    ],
  );

  NutritionReport report(
    List<Meal> meals, {
    ReportPeriod period = ReportPeriod.weekly,
    double? target = 2500,
  }) => service.generate(
    period: period,
    meals: meals,
    target: target,
    endDate: end,
  );

  test('weekly report contains seven calendar days', () {
    final result = report([]);

    expect(result.totalDays, 7);
    expect(result.entries, hasLength(7));
  });

  test('monthly report contains thirty calendar days', () {
    final result = report([], period: ReportPeriod.monthly);

    expect(result.totalDays, 30);
    expect(result.entries, hasLength(30));
  });

  test('weekly date range includes today', () {
    final result = report([]);

    expect(result.startDate, DateTime(2026, 11, 28));
    expect(result.endDate, end);
  });

  test('monthly date range includes today', () {
    final result = report([], period: ReportPeriod.monthly);

    expect(result.startDate, DateTime(2026, 11, 5));
    expect(result.endDate, end);
  });

  test('empty report contains zero calories', () {
    final result = report([]);

    expect(result.totals.calories, 0);
    expect(result.averageDailyCalories, 0);
    expect(result.averageLoggedCalories, isNull);
  });

  test('sums all calories in the report', () {
    final result = report([meal(500, 0), meal(700, 0), meal(800, 1)]);

    expect(result.totals.calories, 2000);
    expect(result.mealCount, 3);
  });

  test('calculates average over all seven days', () {
    final result = report([meal(2100, 0), meal(1400, 1)]);

    expect(result.averageDailyCalories, 500);
  });

  test('calculates average over logged days only', () {
    final result = report([meal(2100, 0), meal(1400, 1)]);

    expect(result.averageLoggedCalories, 1750);
  });

  test('calculates monthly daily average', () {
    final result = report([meal(3000, 0)], period: ReportPeriod.monthly);

    expect(result.averageDailyCalories, 100);
  });

  test('counts logged and unlogged days', () {
    final result = report([meal(500, 0), meal(700, 0), meal(800, 1)]);

    expect(result.loggedDays, 2);
    expect(result.unloggedDays, 5);
  });

  test('counts days within target', () {
    final result = report([meal(2000, 0), meal(2500, 1), meal(2700, 2)]);

    expect(result.daysWithinTarget, 2);
    expect(result.daysAboveTarget, 1);
  });

  test('unlogged days do not count as within target', () {
    final result = report([]);

    expect(result.daysWithinTarget, 0);
    expect(result.daysAboveTarget, 0);
    expect(result.targetComplianceRate, isNull);
  });

  test('calculates logging rate', () {
    final result = report([meal(1000, 0), meal(1000, 1)]);

    expect(result.loggingRate, closeTo(2 / 7, 0.001));
  });

  test('calculates target compliance among logged days', () {
    final result = report([meal(2000, 0), meal(2700, 1)]);

    expect(result.targetComplianceRate, 0.5);
  });

  test('excludes meals outside the report date range', () {
    final result = report([meal(500, 0), meal(900, 7), meal(800, -1)]);

    expect(result.totals.calories, 500);
  });

  test('includes meals on the first report day', () {
    final result = report([meal(1000, 6)]);

    expect(result.totals.calories, 1000);
    expect(result.entries.first.calories, 1000);
  });

  test('calculates total and average macronutrients', () {
    final result = report([meal(500, 0), meal(500, 1)]);

    expect(result.totals.proteinG, 40);
    expect(result.totals.carbsG, 60);
    expect(result.totals.fatG, 20);

    expect(result.averageDailyProtein, closeTo(40 / 7, 0.01));
    expect(result.averageDailyCarbs, closeTo(60 / 7, 0.01));
    expect(result.averageDailyFat, closeTo(20 / 7, 0.01));
  });

  test('handles missing calorie target', () {
    final result = report([meal(2000, 0)], target: null);

    expect(result.daysWithinTarget, isNull);
    expect(result.daysAboveTarget, isNull);
    expect(result.trend, ReportTrend.insufficientData);
  });

  test('rejects invalid calorie targets', () {
    expect(() => report([], target: 0), throwsArgumentError);

    expect(() => report([], target: double.nan), throwsArgumentError);
  });

  test('rejects invalid stored nutrition', () {
    expect(() => report([meal(-500, 0)]), throwsArgumentError);
  });

  test('provides ordered chart coordinates', () {
    final result = report([meal(1800, 0)]);

    expect(result.entries.first.chartX, 0);
    expect(result.entries.last.chartX, 6);
    expect(result.entries.last.chartY, 1800);
    expect(result.entries.first.chartY, isNull);
  });

  test('detects improving calorie trend', () {
    final result = report([
      meal(3200, 6),
      meal(3100, 5),
      meal(2600, 1),
      meal(2500, 0),
    ]);

    expect(result.trend, ReportTrend.improving);
  });

  test('detects worsening calorie trend', () {
    final result = report([
      meal(2500, 6),
      meal(2600, 5),
      meal(3200, 1),
      meal(3300, 0),
    ]);

    expect(result.trend, ReportTrend.worsening);
  });

  test('detects stable calorie trend', () {
    final result = report([
      meal(2400, 6),
      meal(2600, 5),
      meal(2400, 1),
      meal(2600, 0),
    ]);

    expect(result.trend, ReportTrend.stable);
  });

  test('requires sufficient data to calculate a trend', () {
    final result = report([meal(3000, 6), meal(2500, 0)]);

    expect(result.trend, ReportTrend.insufficientData);
  });
}
