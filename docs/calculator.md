# SmartPlate — Body Calculator Module

**Developer:** Mohamed Hesham Ismail Ibrahim

**Branch:** feature/body-calculator

## Overview

The Body Calculator module provides reusable functions for calculating BMI, basal metabolic rate (BMR), total daily energy expenditure (TDEE), and personalized daily calorie targets based on activity levels and fitness goals.

The calculation logic is implemented in pure Dart without Flutter dependencies.

## File Structure

- `lib/logic/calculator.dart` — Calculator implementation.
- `tool/calculator_example.dart` — Console examples. Run with `dart run tool/calculator_example.dart`.
- `test/calculator_test.dart` — Automated unit tests.
- `docs/calculator.md` — Documentation and integration guide.

## Implemented Features

- Body Mass Index (BMI).
- Adult BMI classification.
- Basal Metabolic Rate using the Mifflin-St Jeor equation.
- Daily calorie expenditure based on five activity levels.
- Weight loss, maintenance, and weight gain calorie targets.
- Maximum calorie deficit of 500 kcal.
- Calorie surplus limits between 300 and 500 kcal.
- Minimum daily calorie floors.
- Input validation and error handling.

## Calculation Formulas

### BMI

BMI = weight (kg) / height (m)²

| BMI range | Category |
|---|---|
| Below 18.5 | Underweight |
| 18.5 to below 25 | Normal |
| 25 to below 30 | Overweight |
| 30 and above | Obese |

### BMR — Mifflin-St Jeor

Male:

BMR = (10 × weight in kg) + (6.25 × height in cm) - (5 × age) + 5

Female:

BMR = (10 × weight in kg) + (6.25 × height in cm) - (5 × age) - 161

### Daily Calorie Burn (TDEE)

TDEE = BMR × activity factor

| Activity level | Factor |
|---|---|
| Sedentary | 1.2 |
| Light | 1.375 |
| Moderate | 1.55 |
| Active | 1.725 |
| Very active | 1.9 |

## Calorie Targets

| Goal | Calculation |
|---|---|
| Lose weight | Daily burn minus 500 kcal by default |
| Maintain weight | Daily burn |
| Gain weight | Daily burn plus 400 kcal by default |

Custom calorie deficits are restricted to 0–500 kcal.

Custom calorie surpluses are restricted to 300–500 kcal.

The final calorie target is rounded to the nearest integer and respects the project's minimum calorie floors.

| Sex | Minimum daily calorie target |
|---|---|
| Male | 1500 kcal |
| Female | 1200 kcal |

These values are approximate project guidelines, not individualized medical recommendations.

## How to Use the Calculator

Import the calculator module:

```dart
import 'package:smartplate/logic/calculator.dart';
```

### Calculate BMI

```dart
final bmi = calculateBmi(
  weightKg: 80,
  heightCm: 180,
);

final category = bmiCategory(bmi);
```

### Calculate BMR

```dart
final bmr = calculateBmr(
  sex: Sex.male,
  weightKg: 80,
  heightCm: 180,
  age: 30,
);
```

### Calculate Daily Calorie Burn

```dart
final dailyBurn = calculateDailyBurn(
  bmr: bmr,
  activity: ActivityLevel.moderate,
);
```

### Calculate Daily Calorie Target

```dart
final target = calculateCalorieTarget(
  dailyBurn: dailyBurn,
  goal: Goal.lose,
  sex: Sex.male,
);
```

For this example, the final calorie target is 2259 kcal/day.

## Input Validation

The calculator rejects:

- Zero or negative weight.
- Zero or negative height.
- Ages below 18 for BMR calculations.
- Invalid BMI values.
- Invalid BMR values.
- Invalid daily calorie burn values.
- NaN and infinite numerical inputs.

Invalid calculation inputs throw an ArgumentError.

The user interface should validate user inputs and handle these errors appropriately.

## Verification Examples

| Calculation | Example 1 | Example 2 | Example 3 |
|---|---:|---:|---:|
| Sex | Male | Female | Female |
| Age | 30 | 25 | 50 |
| Weight (kg) | 80 | 60 | 55 |
| Height (cm) | 180 | 165 | 160 |
| Activity | Moderate | Light | Sedentary |
| BMI | 24.69 | 22.04 | 21.48 |
| BMR | 1780.00 | 1345.25 | 1139.00 |
| Daily burn | 2759.00 | 1849.72 | 1366.80 |
| Weight loss target | 2259 | 1350 | 1200 |

All three examples were executed successfully using Dart.

The developer also confirmed matching results against an external online calculator.

Example 3 demonstrates the minimum calorie floor being applied.

## Automated Testing

Run the calculator tests:

```powershell
flutter test test/calculator_test.dart
```

Run the complete project test suite:

```powershell
flutter test
```

Run the worked examples:

```