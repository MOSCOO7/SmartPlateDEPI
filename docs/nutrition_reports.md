# Weekly and Monthly Nutrition Reports

## Overview

NutritionReportsService generates nutritional reports
from meals stored through MealsRepository.

The service separates report calculations from UI code
and provides chart-ready data.

## Report Periods

- Weekly: Last 7 calendar days, including today.
- Monthly: Last 30 calendar days, including today.

Dates are calculated using local calendar dates.

## Report Metrics

NutritionReport exposes:

- Total calories and macronutrients
- Average daily calories
- Average calories across logged days
- Average daily protein, carbohydrates and fat
- Number of logged meals
- Number of logged and unlogged days
- Days within and above target
- Logging rate
- Target compliance rate
- Calorie adherence trend
- Ordered daily chart entries

## Calculations

Average daily calories:

    total calories / number of calendar days

Average logged calories:

    total calories / number of logged days

Logging rate:

    logged days / total days

Target compliance rate:

    days within target / logged days

Unlogged days are excluded from target compliance.

A logged day is within target when its total calories
are less than or equal to the daily calorie target.

## Trend Calculation

The report is divided into two chronological halves.

For each half, calculate the average absolute difference
between logged daily calories and the calorie target.

    deviation = abs(daily calories - target)

The trend is classified as:

- Improving: deviation decreases by more than 50 kcal.
- Worsening: deviation increases by more than 50 kcal.
- Stable: deviation changes by 50 kcal or less.
- Insufficient data: target is missing or either half
  contains fewer than two logged days.

The trend measures calorie-target adherence rather than
actual changes in body weight.

## Riverpod Integration

Import:

    import 'package:smartplate/logic/providers.dart';

Available providers:

| Provider | Purpose |
|---|---|
| nutritionReportsServiceProvider | Report calculation service |
| reportDateProvider | Current local report date |
| nutritionReportProvider(period) | Report for a selected period |
| weeklyReportProvider | Last seven days |
| monthlyReportProvider | Last thirty days |

Example inside a ConsumerWidget:

    final weekly = ref.watch(weeklyReportProvider);
    final monthly = ref.watch(monthlyReportProvider);

Handle loading, error and data states in the UI.

## Chart Integration

Each DailyReportEntry contains:

- date
- dayIndex
- chartX
- chartY
- calories
- target
- hasMeals
- mealCount
- totals
- isWithinTarget

Example conversion for fl_chart:

    final spots = report.entries.map((entry) {
      final y = entry.chartY;

      return y == null
          ? FlSpot.nullSpot
          : FlSpot(entry.chartX, y);
    }).toList();

Missing records should appear as gaps rather than
confirmed zero-calorie days.

The UI can display the target using a horizontal line
when report.target is not null.

## Reactive Updates

Report providers watch the selected date range and
the current daily calorie target.

Meal changes trigger report recalculation.

A midnight timer invalidates the current report date.

## Validation

The service rejects invalid calorie targets,
negative nutritional values and non-finite totals.

Missing targets and missing meal records are supported.

## Testing

Run:

    flutter test test/services/nutrition_reports_service_test.dart

    flutter test test/providers/nutrition_reports_providers_test.dart

The test suite contains 25 service tests and 12 provider
tests covering report calculations, dates, missing data,
trends, chart coordinates and reactive meal updates.

## Known Limitations

- Historical calorie targets are not stored.
- Reports use the current target for historical days.
- A logged day does not guarantee complete food logging.
- Calendar-day averages can underestimate actual intake
  when meal records are missing.
- Today's data may be incomplete.
- Live Firestore integration remains unverified.
- Midnight refresh requires dedicated integration testing.
- Live calorie target updates require additional tests.
- Chart rendering remains part of UI integration.
- The trend does not measure actual weight loss or gain.
