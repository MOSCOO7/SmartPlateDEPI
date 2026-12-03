import 'dart:io';

// Pure Dart body calculator.
// No Flutter dependencies are required.

enum Sex { male, female }

enum ActivityLevel {
  sedentary(1.2),
  light(1.375),
  moderate(1.55),
  active(1.725),
  veryActive(1.9);

  const ActivityLevel(this.factor);

  final double factor;
}

enum Goal { lose, maintain, gain }

/// Approximate adult calorie floors required by the project.
/// These are not individualized medical recommendations.
const int minCaloriesFemale = 1200;
const int minCaloriesMale = 1500;

/// Default daily calorie adjustments.
const int defaultDeficit = 500;
const int defaultSurplus = 400;

/// Supported calorie adjustment limits.
const int maxDeficit = 500;
const int minSurplus = 300;
const int maxSurplus = 500;

/// Validates positive, finite numerical inputs.
void _validatePositive(double value, String name) {
  if (!value.isFinite || value <= 0) {
    throw ArgumentError.value(
      value,
      name,
      'Must be a positive, finite number.',
    );
  }
}

/// BMI = weight in kilograms / height in meters squared.
double calculateBmi({required double weightKg, required double heightCm}) {
  _validatePositive(weightKg, 'weightKg');
  _validatePositive(heightCm, 'heightCm');

  final heightM = heightCm / 100;
  final bmi = weightKg / (heightM * heightM);

  _validatePositive(bmi, 'BMI');

  return bmi;
}

/// Standard adult BMI category labels.
String bmiCategory(double bmi) {
  _validatePositive(bmi, 'bmi');

  if (bmi < 18.5) return 'Underweight';
  if (bmi < 25) return 'Normal';
  if (bmi < 30) return 'Overweight';

  return 'Obese';
}

/// Calculates BMR using the Mifflin-St Jeor equation.
///
/// Male:   10 × kg + 6.25 × cm - 5 × age + 5
/// Female: 10 × kg + 6.25 × cm - 5 × age - 161
double calculateBmr({
  required Sex sex,
  required double weightKg,
  required double heightCm,
  required int age,
}) {
  _validatePositive(weightKg, 'weightKg');
  _validatePositive(heightCm, 'heightCm');

  if (age < 18) {
    throw ArgumentError.value(
      age,
      'age',
      'This calculator supports adults aged 18 or older.',
    );
  }

  final base = 10 * weightKg + 6.25 * heightCm - 5 * age;

  final bmr = sex == Sex.male ? base + 5 : base - 161;

  _validatePositive(bmr, 'BMR');

  return bmr;
}

/// Calculates total daily energy expenditure (TDEE).
///
/// TDEE = BMR × activity factor.
double calculateDailyBurn({
  required double bmr,
  required ActivityLevel activity,
}) {
  _validatePositive(bmr, 'bmr');

  final dailyBurn = bmr * activity.factor;

  _validatePositive(dailyBurn, 'dailyBurn');

  return dailyBurn;
}

/// Calculates the daily calorie target based on the user's goal.
///
/// Lose: subtract up to 500 kcal.
/// Maintain: use daily calorie burn.
/// Gain: add between 300 and 500 kcal.
///
/// The final target respects the project's minimum calorie floor.
int calculateCalorieTarget({
  required double dailyBurn,
  required Goal goal,
  required Sex sex,
  int deficit = defaultDeficit,
  int surplus = defaultSurplus,
}) {
  _validatePositive(dailyBurn, 'dailyBurn');

  final minimum = sex == Sex.male ? minCaloriesMale : minCaloriesFemale;

  final double raw;

  switch (goal) {
    case Goal.lose:
      final adjustedDeficit = deficit.clamp(0, maxDeficit);
      raw = dailyBurn - adjustedDeficit;
      break;

    case Goal.maintain:
      raw = dailyBurn;
      break;

    case Goal.gain:
      final adjustedSurplus = surplus.clamp(minSurplus, maxSurplus);

      raw = dailyBurn + adjustedSurplus;
      break;
  }

  final rounded = raw.round();

  return rounded < minimum ? minimum : rounded;
}

// ------------------------------------------------------------
// Worked examples.
// Run using: dart run lib/logic/calculator.dart
// ------------------------------------------------------------

void main() {
  _run(
    title: 'Example 1: Male, 30y, 80kg, 180cm, moderate, lose',
    sex: Sex.male,
    age: 30,
    weightKg: 80,
    heightCm: 180,
    activity: ActivityLevel.moderate,
    goal: Goal.lose,
  );

  _run(
    title: 'Example 2: Female, 25y, 60kg, 165cm, light, lose',
    sex: Sex.female,
    age: 25,
    weightKg: 60,
    heightCm: 165,
    activity: ActivityLevel.light,
    goal: Goal.lose,
  );

  _run(
    title: 'Example 3: Female, 50y, 55kg, 160cm, sedentary, lose',
    sex: Sex.female,
    age: 50,
    weightKg: 55,
    heightCm: 160,
    activity: ActivityLevel.sedentary,
    goal: Goal.lose,
  );
}

void _run({
  required String title,
  required Sex sex,
  required int age,
  required double weightKg,
  required double heightCm,
  required ActivityLevel activity,
  required Goal goal,
}) {
  final bmi = calculateBmi(weightKg: weightKg, heightCm: heightCm);

  final bmr = calculateBmr(
    sex: sex,
    weightKg: weightKg,
    heightCm: heightCm,
    age: age,
  );

  final burn = calculateDailyBurn(bmr: bmr, activity: activity);

  final target = calculateCalorieTarget(dailyBurn: burn, goal: goal, sex: sex);

  stdout.writeln(title);

  stdout.writeln('  BMI    : ${bmi.toStringAsFixed(2)} (${bmiCategory(bmi)})');

  stdout.writeln('  BMR    : ${bmr.toStringAsFixed(2)} kcal');

  stdout.writeln('  Burn   : ${burn.toStringAsFixed(2)} kcal');

  stdout.writeln('  Target : $target kcal\n');
}
