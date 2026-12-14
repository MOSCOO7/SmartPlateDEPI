import 'dart:math';

import '../../models/meal.dart';

/// Outcome of the Anti-Cheat Protocol & Health Risk Control check before saving.
enum MealGuardDecision { allow, warn, block }

enum MealGuardReason {
  rapidDuplicate,
  excessiveDailyRepetitions,
  maxDailyMealsReached,
  extremeSingleMealCalories,
  extremeDailyCalories,
  repeatedMealToday,
  highDailyCalorieSurplus,
}

class MealGuardResult {
  const MealGuardResult({
    required this.decision,
    this.reason,
    this.duplicateCount = 0,
    this.projectedCalories = 0,
  });

  const MealGuardResult.allow({this.projectedCalories = 0})
    : decision = MealGuardDecision.allow,
      reason = null,
      duplicateCount = 0;

  final MealGuardDecision decision;
  final MealGuardReason? reason;
  final int duplicateCount;
  final double projectedCalories;

  bool get isBlocked => decision == MealGuardDecision.block;
  bool get isWarning => decision == MealGuardDecision.warn;

  String title({required bool arabic}) {
    if (isBlocked) {
      return arabic
          ? 'تم إيقاف التسجيل — بروتوكول الحماية والتحكم الصحي'
          : 'Action Blocked — Anti-Cheat & Health Control';
    }
    return arabic
        ? 'تنبيه صحة وحماية الحسابات'
        : 'Health & Integrity Warning';
  }

  String message({required bool arabic}) {
    return switch (reason) {
      MealGuardReason.rapidDuplicate =>
        arabic
            ? 'تم تسجيل نفس الوجبة منذ أقل من 5 دقائق. التكرار السريع المتطابق محظور لحماية دقة حساباتك اليومية.'
            : 'You already logged this exact meal less than 5 minutes ago. Rapid duplicate logging is blocked to protect your daily totals.',
      MealGuardReason.excessiveDailyRepetitions =>
        arabic
            ? 'تم تكرار نفس الوجبة $duplicateCount مرات اليوم بشكل غير منطقي. تم إيقاف التسجيل للحفاظ على نظام حسابات البرنامج.'
            : 'This exact meal has already been logged $duplicateCount times today. Excessive identical repetition is blocked by the anti-cheat protocol.',
      MealGuardReason.maxDailyMealsReached =>
        arabic
            ? 'تم الوصول للحد الأقصى المنطقي للوجبات اليومية (12 وجبة في اليوم). احذف وجبة قديمة أو تواصل للمراجعة.'
            : 'You have reached the logical daily limit of 12 logged meals per day.',
      MealGuardReason.extremeSingleMealCalories =>
        arabic
            ? 'السعرات الحرارية لهذه الوجبة تتجاوز 4,000 سعرة، وهو رقم غير منطقي أو يشكل خطراً صحياً على التوازن الغذائي.'
            : 'This single meal exceeds 4,000 kcal, which is flagged as a health risk and blocked from saving.',
      MealGuardReason.extremeDailyCalories =>
        arabic
            ? 'إجمالي سعرات اليوم سيصل إلى ${projectedCalories.round()} سعرة، وهو مستوى مفرط يضر بصحتك وبحسابات التقارير.'
            : 'Your daily total would reach ${projectedCalories.round()} kcal, exceeding safe daily limits.',
      MealGuardReason.repeatedMealToday =>
        arabic
            ? 'سجّلت نفس هذه الوجبة من قبل اليوم. هل أنت متأكد أنك أكلت نفس الحصة مرة أخرى؟'
            : 'You already logged this exact meal earlier today. Confirm only if you ate another identical portion.',
      MealGuardReason.highDailyCalorieSurplus =>
        arabic
            ? 'هذه الوجبة سترفع إجمالي اليوم إلى ${projectedCalories.round()} سعرة (أكثر من ضعف هدفك اليومي). هل تريد المتابعة؟'
            : 'This meal brings today\'s total to ${projectedCalories.round()} kcal (well above your daily target). Continue anyway?',
      null => '',
    };
  }
}

/// Evaluates a meal before saving to prevent spam/cheat repetitions and
/// dangerous or system-breaking caloric inputs.
class MealGuardService {
  const MealGuardService();

  static const double maxSingleMealCalories = 4000;
  static const double maxDailyCaloriesFloor = 4500;
  static const double absoluteMaxDailyCalories = 6000;
  static const int maxMealsPerDay = 12;
  static const int maxSameMealPerDay = 3;
  static const Duration duplicateWindow = Duration(minutes: 5);

  MealGuardResult evaluate({
    required Meal meal,
    required List<Meal> todayMeals,
    double? dailyTarget,
    DateTime? now,
  }) {
    final currentTime = (now ?? meal.eatenAt).toLocal();
    final consumedToday = todayMeals.fold<double>(
      0,
      (sum, entry) => sum + entry.totals.calories,
    );
    final mealCalories = meal.totals.calories;
    final projected = consumedToday + mealCalories;

    // 1. Health risk control: extreme single meal or daily calorie overload.
    if (mealCalories > maxSingleMealCalories) {
      return MealGuardResult(
        decision: MealGuardDecision.block,
        reason: MealGuardReason.extremeSingleMealCalories,
        projectedCalories: projected,
      );
    }

    final safeDailyCeiling = dailyTarget != null && dailyTarget > 0
        ? min(absoluteMaxDailyCalories, max(maxDailyCaloriesFloor, dailyTarget * 2.5))
        : absoluteMaxDailyCalories;

    if (projected > safeDailyCeiling) {
      return MealGuardResult(
        decision: MealGuardDecision.block,
        reason: MealGuardReason.extremeDailyCalories,
        projectedCalories: projected,
      );
    }

    // 2. Anti-cheat protocol: excessive daily meal count or identical spam.
    if (todayMeals.length >= maxMealsPerDay) {
      return MealGuardResult(
        decision: MealGuardDecision.block,
        reason: MealGuardReason.maxDailyMealsReached,
        projectedCalories: projected,
      );
    }

    final targetSignature = signature(meal);
    var duplicateCount = 0;
    var hasRapidDuplicate = false;

    for (final existing in todayMeals) {
      if (signature(existing) != targetSignature) continue;
      duplicateCount++;
      final diff = currentTime.difference(existing.eatenAt.toLocal()).abs();
      if (diff <= duplicateWindow) {
        hasRapidDuplicate = true;
      }
    }

    if (hasRapidDuplicate) {
      return MealGuardResult(
        decision: MealGuardDecision.block,
        reason: MealGuardReason.rapidDuplicate,
        duplicateCount: duplicateCount,
        projectedCalories: projected,
      );
    }

    if (duplicateCount >= maxSameMealPerDay) {
      return MealGuardResult(
        decision: MealGuardDecision.block,
        reason: MealGuardReason.excessiveDailyRepetitions,
        duplicateCount: duplicateCount,
        projectedCalories: projected,
      );
    }

    // 3. Soft warning for a second identical meal later in the day or big surplus.
    if (duplicateCount >= 1) {
      return MealGuardResult(
        decision: MealGuardDecision.warn,
        reason: MealGuardReason.repeatedMealToday,
        duplicateCount: duplicateCount,
        projectedCalories: projected,
      );
    }

    if (dailyTarget != null &&
        dailyTarget > 0 &&
        projected > dailyTarget * 2.0) {
      return MealGuardResult(
        decision: MealGuardDecision.warn,
        reason: MealGuardReason.highDailyCalorieSurplus,
        projectedCalories: projected,
      );
    }

    return MealGuardResult.allow(projectedCalories: projected);
  }

  /// Two meals with the same foods and amounts have the same signature.
  static String signature(Meal meal) {
    final parts = meal.items.map((item) {
      final key = (item.foodId != null && item.foodId!.isNotEmpty)
          ? item.foodId!
          : item.name.trim().toLowerCase();
      return '$key:${item.amount.toStringAsFixed(1)}:${item.unit}';
    }).toList()..sort();
    return parts.join('|');
  }
}
