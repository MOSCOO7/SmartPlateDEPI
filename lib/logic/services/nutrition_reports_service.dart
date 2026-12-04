import '../../models/meal.dart';
import '../../models/nutrients.dart';
import 'daily_nutrition_service.dart';

enum ReportPeriod {
  weekly(7),
  monthly(30);

  const ReportPeriod(this.days);

  final int days;
}

enum ReportTrend { improving, worsening, stable, insufficientData }

class DailyReportEntry {
  const DailyReportEntry({
    required this.dayIndex,
    required this.date,
    required this.totals,
    required this.mealCount,
    required this.target,
  });

  final int dayIndex;
  final DateTime date;
  final Nutrients totals;
  final int mealCount;
  final double? target;

  double get calories => totals.calories;

  bool get hasMeals => mealCount > 0;

  bool? get isWithinTarget =>
      !hasMeals || target == null ? null : calories <= target!;

  double get chartX => dayIndex.toDouble();

  double? get chartY => hasMeals ? calories : null;
}

class NutritionReport {
  const NutritionReport({
    required this.period,
    required this.startDate,
    required this.endDate,
    required this.entries,
    required this.totals,
    required this.target,
    required this.trend,
  });

  final ReportPeriod period;
  final DateTime startDate;
  final DateTime endDate;
  final List<DailyReportEntry> entries;
  final Nutrients totals;
  final double? target;
  final ReportTrend trend;

  int get totalDays => period.days;

  int get loggedDays => entries.where((entry) => entry.hasMeals).length;

  int get unloggedDays => totalDays - loggedDays;

  int get mealCount => entries.fold(0, (sum, entry) => sum + entry.mealCount);

  int? get daysWithinTarget => target == null
      ? null
      : entries.where((entry) => entry.isWithinTarget == true).length;

  int? get daysAboveTarget => target == null
      ? null
      : entries.where((entry) => entry.isWithinTarget == false).length;

  double get averageDailyCalories => totals.calories / totalDays;

  double? get averageLoggedCalories =>
      loggedDays == 0 ? null : totals.calories / loggedDays;

  double get averageDailyProtein => totals.proteinG / totalDays;

  double get averageDailyCarbs => totals.carbsG / totalDays;

  double get averageDailyFat => totals.fatG / totalDays;

  double get loggingRate => loggedDays / totalDays;

  double? get targetComplianceRate =>
      target == null || loggedDays == 0 ? null : daysWithinTarget! / loggedDays;
}

class NutritionReportsService {
  const NutritionReportsService();

  DateTime startDateFor(ReportPeriod period, DateTime endDate) {
    final local = endDate.toLocal();

    return DateTime(local.year, local.month, local.day - period.days + 1);
  }

  NutritionReport generate({
    required ReportPeriod period,
    required List<Meal> meals,
    required double? target,
    DateTime? endDate,
  }) {
    if (target != null && (!target.isFinite || target <= 0)) {
      throw ArgumentError.value(
        target,
        'target',
        'Target must be positive and finite.',
      );
    }

    final localEnd = (endDate ?? DateTime.now()).toLocal();

    final end = DateTime(localEnd.year, localEnd.month, localEnd.day);

    final start = startDateFor(period, end);

    final groupedMeals = <String, List<Meal>>{};

    for (final meal in meals) {
      final key = dateKey(meal.eatenAt.toLocal());

      groupedMeals.putIfAbsent(key, () => []).add(meal);
    }

    const dailyService = DailyNutritionService();

    final entries = <DailyReportEntry>[];

    var totals = Nutrients.zero;

    for (var index = 0; index < period.days; index++) {
      final date = DateTime(start.year, start.month, start.day + index);

      final dailyMeals = groupedMeals[dateKey(date)] ?? [];

      final summary = dailyService.summarize(
        meals: dailyMeals,
        target: target,
        day: date,
      );

      entries.add(
        DailyReportEntry(
          dayIndex: index,
          date: date,
          totals: summary.totals,
          mealCount: summary.mealCount,
          target: target,
        ),
      );

      totals = totals + summary.totals;
    }

    if ([
      totals.calories,
      totals.proteinG,
      totals.carbsG,
      totals.fatG,
    ].any((value) => !value.isFinite)) {
      throw ArgumentError('Report totals are invalid.');
    }

    return NutritionReport(
      period: period,
      startDate: start,
      endDate: end,
      entries: List.unmodifiable(entries),
      totals: totals,
      target: target,
      trend: _calculateTrend(entries, target),
    );
  }

  ReportTrend _calculateTrend(List<DailyReportEntry> entries, double? target) {
    if (target == null) {
      return ReportTrend.insufficientData;
    }

    final midpoint = entries.length ~/ 2;

    final firstHalf = entries
        .take(midpoint)
        .where((entry) => entry.hasMeals)
        .toList();

    final secondHalf = entries
        .skip(midpoint)
        .where((entry) => entry.hasMeals)
        .toList();

    if (firstHalf.length < 2 || secondHalf.length < 2) {
      return ReportTrend.insufficientData;
    }

    double averageDeviation(List<DailyReportEntry> days) {
      final sum = days.fold<double>(
        0,
        (total, day) => total + (day.calories - target).abs(),
      );

      return sum / days.length;
    }

    final firstDeviation = averageDeviation(firstHalf);
    final secondDeviation = averageDeviation(secondHalf);

    final difference = firstDeviation - secondDeviation;

    const tolerance = 50.0;

    if (difference > tolerance) {
      return ReportTrend.improving;
    }

    if (difference < -tolerance) {
      return ReportTrend.worsening;
    }

    return ReportTrend.stable;
  }
}
