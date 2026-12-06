import 'dart:io';

import 'package:smartplate/logic/calculator.dart';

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
