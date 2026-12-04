import '../../models/meal.dart';
import '../../models/nutrients.dart';

class DailyNutritionSummary {
  const DailyNutritionSummary({
    required this.totals,
    required this.target,
    required this.mealCount,
  });

  final Nutrients totals;
  final double? target;
  final int mealCount;

  double get consumedCalories => totals.calories;

  double? get remainingCalories =>
      target == null ? null : target! - consumedCalories;

  bool? get isWithinTarget =>
      target == null ? null : consumedCalories <= target!;

  double? get progress => target == null ? null : consumedCalories / target!;

  double? get overByCalories => target == null
      ? null
      : (consumedCalories - target!).clamp(0.0, double.infinity).toDouble();
}

enum MealCheckStatus { withinTarget, overTarget, targetNotSet }

class MealCheckResult {
  const MealCheckResult({
    required this.status,
    required this.consumedCalories,
    required this.plannedCalories,
    required this.target,
  });

  final MealCheckStatus status;
  final double consumedCalories;
  final double plannedCalories;
  final double? target;

  double get projectedCalories => consumedCalories + plannedCalories;

  double? get remainingCalories =>
      target == null ? null : target! - projectedCalories;

  double? get overByCalories => target == null
      ? null
      : (projectedCalories - target!).clamp(0.0, double.infinity).toDouble();

  bool? get isWithinTarget =>
      target == null ? null : status == MealCheckStatus.withinTarget;

  String get message => switch (status) {
    MealCheckStatus.withinTarget => 'Within target',
    MealCheckStatus.overTarget =>
      'Over by ${overByCalories!.toStringAsFixed(1)} calories',
    MealCheckStatus.targetNotSet =>
      'Please set your daily calorie target first.',
  };
}

class DailyNutritionService {
  const DailyNutritionService();

  void _validateTarget(double? target) {
    if (target != null && (!target.isFinite || target <= 0)) {
      throw ArgumentError.value(
        target,
        'target',
        'Calorie target must be positive and finite.',
      );
    }
  }

  void _validateNutrients(Nutrients nutrients) {
    final values = [
      nutrients.calories,
      nutrients.proteinG,
      nutrients.carbsG,
      nutrients.fatG,
    ];

    if (values.any((value) => !value.isFinite || value < 0)) {
      throw ArgumentError('Invalid nutritional values.');
    }
  }

  DailyNutritionSummary summarize({
    required List<Meal> meals,
    required double? target,
    DateTime? day,
  }) {
    _validateTarget(target);

    final selectedDay = (day ?? DateTime.now()).toLocal();
    final selectedDate = dateKey(selectedDay);

    var totals = Nutrients.zero;
    var mealCount = 0;

    for (final meal in meals) {
      if (dateKey(meal.eatenAt.toLocal()) != selectedDate) {
        continue;
      }

      for (final item in meal.items) {
        _validateNutrients(item.nutrients);
      }

      _validateNutrients(meal.totals);
      totals = totals + meal.totals;
      mealCount++;
    }

    _validateNutrients(totals);

    return DailyNutritionSummary(
      totals: totals,
      target: target,
      mealCount: mealCount,
    );
  }

  MealCheckResult checkCalories({
    required double consumedCalories,
    required double plannedCalories,
    required double? target,
  }) {
    _validateTarget(target);

    if (!consumedCalories.isFinite ||
        consumedCalories < 0 ||
        !plannedCalories.isFinite ||
        plannedCalories < 0) {
      throw ArgumentError('Calories must be non-negative and finite.');
    }

    final projected = consumedCalories + plannedCalories;

    if (!projected.isFinite) {
      throw ArgumentError('Projected calories are invalid.');
    }

    final status = target == null
        ? MealCheckStatus.targetNotSet
        : projected <= target
        ? MealCheckStatus.withinTarget
        : MealCheckStatus.overTarget;

    return MealCheckResult(
      status: status,
      consumedCalories: consumedCalories,
      plannedCalories: plannedCalories,
      target: target,
    );
  }

  MealCheckResult checkMeal({
    required DailyNutritionSummary summary,
    required Meal plannedMeal,
  }) {
    for (final item in plannedMeal.items) {
      _validateNutrients(item.nutrients);
    }

    _validateNutrients(plannedMeal.totals);

    return checkCalories(
      consumedCalories: summary.consumedCalories,
      plannedCalories: plannedMeal.totals.calories,
      target: summary.target,
    );
  }
}
