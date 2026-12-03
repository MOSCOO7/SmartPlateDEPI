import 'package:flutter_test/flutter_test.dart';
import 'package:smartplate/logic/calculator.dart';

void main() {
  // --------------------------------------------------
  // BMI calculations
  // --------------------------------------------------

  group('BMI calculations', () {
    test('calculates BMI correctly', () {
      final result = calculateBmi(weightKg: 80, heightCm: 180);

      expect(result, closeTo(24.6914, 0.001));
    });

    test('rejects zero weight', () {
      expect(
        () => calculateBmi(weightKg: 0, heightCm: 180),
        throwsArgumentError,
      );
    });

    test('rejects negative height', () {
      expect(
        () => calculateBmi(weightKg: 80, heightCm: -180),
        throwsArgumentError,
      );
    });

    test('rejects NaN input', () {
      expect(
        () => calculateBmi(weightKg: double.nan, heightCm: 180),
        throwsArgumentError,
      );
    });

    test('rejects infinite input', () {
      expect(
        () => calculateBmi(weightKg: 80, heightCm: double.infinity),
        throwsArgumentError,
      );
    });
  });

  // --------------------------------------------------
  // BMI categories
  // --------------------------------------------------

  group('BMI categories', () {
    test('classifies underweight correctly', () {
      expect(bmiCategory(18.49), 'Underweight');
    });

    test('classifies normal weight correctly', () {
      expect(bmiCategory(18.5), 'Normal');
      expect(bmiCategory(24.99), 'Normal');
    });

    test('classifies overweight correctly', () {
      expect(bmiCategory(25), 'Overweight');
      expect(bmiCategory(29.99), 'Overweight');
    });

    test('classifies obesity correctly', () {
      expect(bmiCategory(30), 'Obese');
      expect(bmiCategory(35), 'Obese');
    });

    test('rejects invalid BMI values', () {
      expect(() => bmiCategory(0), throwsArgumentError);
      expect(() => bmiCategory(-10), throwsArgumentError);
      expect(() => bmiCategory(double.nan), throwsArgumentError);
    });
  });

  // --------------------------------------------------
  // BMR calculations
  // --------------------------------------------------

  group('BMR calculations', () {
    test('calculates male BMR correctly', () {
      final result = calculateBmr(
        sex: Sex.male,
        weightKg: 80,
        heightCm: 180,
        age: 30,
      );

      expect(result, 1780);
    });

    test('calculates female BMR correctly', () {
      final result = calculateBmr(
        sex: Sex.female,
        weightKg: 60,
        heightCm: 165,
        age: 25,
      );

      expect(result, 1345.25);
    });

    test('rejects users under 18 years old', () {
      expect(
        () => calculateBmr(sex: Sex.male, weightKg: 70, heightCm: 175, age: 17),
        throwsArgumentError,
      );
    });

    test('accepts users aged exactly 18', () {
      final result = calculateBmr(
        sex: Sex.male,
        weightKg: 70,
        heightCm: 175,
        age: 18,
      );

      expect(result, 1708.75);
    });

    test('rejects invalid weight and height', () {
      expect(
        () =>
            calculateBmr(sex: Sex.male, weightKg: -80, heightCm: 180, age: 30),
        throwsArgumentError,
      );

      expect(
        () => calculateBmr(sex: Sex.female, weightKg: 60, heightCm: 0, age: 25),
        throwsArgumentError,
      );
    });

    test('rejects non-finite inputs', () {
      expect(
        () => calculateBmr(
          sex: Sex.male,
          weightKg: double.infinity,
          heightCm: 180,
          age: 30,
        ),
        throwsArgumentError,
      );
    });
  });

  // --------------------------------------------------
  // Activity levels and daily burn
  // --------------------------------------------------

  group('Daily calorie burn', () {
    test('sedentary activity uses factor 1.2', () {
      expect(
        calculateDailyBurn(bmr: 1500, activity: ActivityLevel.sedentary),
        closeTo(1800, 0.001),
      );
    });

    test('light activity uses factor 1.375', () {
      expect(
        calculateDailyBurn(bmr: 1500, activity: ActivityLevel.light),
        closeTo(2062.5, 0.001),
      );
    });

    test('moderate activity uses factor 1.55', () {
      expect(
        calculateDailyBurn(bmr: 1500, activity: ActivityLevel.moderate),
        closeTo(2325, 0.001),
      );
    });

    test('active activity uses factor 1.725', () {
      expect(
        calculateDailyBurn(bmr: 1500, activity: ActivityLevel.active),
        closeTo(2587.5, 0.001),
      );
    });

    test('very active uses factor 1.9', () {
      expect(
        calculateDailyBurn(bmr: 1500, activity: ActivityLevel.veryActive),
        closeTo(2850, 0.001),
      );
    });

    test('rejects zero BMR', () {
      expect(
        () => calculateDailyBurn(bmr: 0, activity: ActivityLevel.moderate),
        throwsArgumentError,
      );
    });

    test('rejects negative BMR', () {
      expect(
        () => calculateDailyBurn(bmr: -1500, activity: ActivityLevel.moderate),
        throwsArgumentError,
      );
    });

    test('rejects non-finite BMR', () {
      expect(
        () => calculateDailyBurn(
          bmr: double.nan,
          activity: ActivityLevel.moderate,
        ),
        throwsArgumentError,
      );

      expect(
        () => calculateDailyBurn(
          bmr: double.infinity,
          activity: ActivityLevel.moderate,
        ),
        throwsArgumentError,
      );
    });
  });

  // --------------------------------------------------
  // Calorie targets
  // --------------------------------------------------

  group('Calorie targets', () {
    test('weight loss subtracts 500 calories by default', () {
      expect(
        calculateCalorieTarget(dailyBurn: 2500, goal: Goal.lose, sex: Sex.male),
        2000,
      );
    });

    test('maintenance preserves daily burn', () {
      expect(
        calculateCalorieTarget(
          dailyBurn: 2500,
          goal: Goal.maintain,
          sex: Sex.male,
        ),
        2500,
      );
    });

    test('weight gain adds 400 calories by default', () {
      expect(
        calculateCalorieTarget(dailyBurn: 2500, goal: Goal.gain, sex: Sex.male),
        2900,
      );
    });

    test('supports a custom calorie deficit', () {
      expect(
        calculateCalorieTarget(
          dailyBurn: 2500,
          goal: Goal.lose,
          sex: Sex.male,
          deficit: 300,
        ),
        2200,
      );
    });

    test('supports a custom calorie surplus', () {
      expect(
        calculateCalorieTarget(
          dailyBurn: 2500,
          goal: Goal.gain,
          sex: Sex.male,
          surplus: 450,
        ),
        2950,
      );
    });

    test('rounds calorie targets correctly', () {
      expect(
        calculateCalorieTarget(
          dailyBurn: 1849.72,
          goal: Goal.lose,
          sex: Sex.female,
        ),
        1350,
      );
    });
  });

  // --------------------------------------------------
  // Calorie safety limits
  // --------------------------------------------------

  group('Calorie safety limits', () {
    test('male calorie target never falls below 1500', () {
      expect(
        calculateCalorieTarget(dailyBurn: 1700, goal: Goal.lose, sex: Sex.male),
        1500,
      );
    });

    test('female calorie target never falls below 1200', () {
      expect(
        calculateCalorieTarget(
          dailyBurn: 1366.8,
          goal: Goal.lose,
          sex: Sex.female,
        ),
        1200,
      );
    });

    test('deficit is limited to 500 calories', () {
      expect(
        calculateCalorieTarget(
          dailyBurn: 2500,
          goal: Goal.lose,
          sex: Sex.male,
          deficit: 2000,
        ),
        2000,
      );
    });

    test('negative deficit is clamped to zero', () {
      expect(
        calculateCalorieTarget(
          dailyBurn: 2500,
          goal: Goal.lose,
          sex: Sex.male,
          deficit: -500,
        ),
        2500,
      );
    });

    test('surplus is limited to a minimum of 300', () {
      expect(
        calculateCalorieTarget(
          dailyBurn: 2000,
          goal: Goal.gain,
          sex: Sex.female,
          surplus: 100,
        ),
        2300,
      );
    });

    test('surplus is limited to a maximum of 500', () {
      expect(
        calculateCalorieTarget(
          dailyBurn: 2000,
          goal: Goal.gain,
          sex: Sex.female,
          surplus: 1000,
        ),
        2500,
      );
    });

    test('calorie floor applies to all goals', () {
      for (final goal in Goal.values) {
        final maleTarget = calculateCalorieTarget(
          dailyBurn: 900,
          goal: goal,
          sex: Sex.male,
        );

        final femaleTarget = calculateCalorieTarget(
          dailyBurn: 700,
          goal: goal,
          sex: Sex.female,
        );

        expect(maleTarget, greaterThanOrEqualTo(1500));
        expect(femaleTarget, greaterThanOrEqualTo(1200));
      }
    });

    test('rejects invalid daily calorie burn values', () {
      for (final value in [0.0, -100.0, double.nan, double.infinity]) {
        expect(
          () => calculateCalorieTarget(
            dailyBurn: value,
            goal: Goal.lose,
            sex: Sex.male,
          ),
          throwsArgumentError,
        );
      }
    });
  });

  // --------------------------------------------------
  // Complete worked examples
  // --------------------------------------------------

  group('Complete worked examples', () {
    test('example 1: male, moderate activity, weight loss', () {
      final bmi = calculateBmi(weightKg: 80, heightCm: 180);

      final bmr = calculateBmr(
        sex: Sex.male,
        weightKg: 80,
        heightCm: 180,
        age: 30,
      );

      final burn = calculateDailyBurn(
        bmr: bmr,
        activity: ActivityLevel.moderate,
      );

      final target = calculateCalorieTarget(
        dailyBurn: burn,
        goal: Goal.lose,
        sex: Sex.male,
      );

      expect(bmi, closeTo(24.69, 0.01));
      expect(bmr, closeTo(1780, 0.01));
      expect(burn, closeTo(2759, 0.01));
      expect(target, 2259);
    });

    test('example 2: female, light activity, weight loss', () {
      final bmi = calculateBmi(weightKg: 60, heightCm: 165);

      final bmr = calculateBmr(
        sex: Sex.female,
        weightKg: 60,
        heightCm: 165,
        age: 25,
      );

      final burn = calculateDailyBurn(bmr: bmr, activity: ActivityLevel.light);

      final target = calculateCalorieTarget(
        dailyBurn: burn,
        goal: Goal.lose,
        sex: Sex.female,
      );

      expect(bmi, closeTo(22.04, 0.01));
      expect(bmr, closeTo(1345.25, 0.01));
      expect(burn, closeTo(1849.72, 0.01));
      expect(target, 1350);
    });

    test('example 3: female, sedentary, calorie floor', () {
      final bmi = calculateBmi(weightKg: 55, heightCm: 160);

      final bmr = calculateBmr(
        sex: Sex.female,
        weightKg: 55,
        heightCm: 160,
        age: 50,
      );

      final burn = calculateDailyBurn(
        bmr: bmr,
        activity: ActivityLevel.sedentary,
      );

      final target = calculateCalorieTarget(
        dailyBurn: burn,
        goal: Goal.lose,
        sex: Sex.female,
      );

      expect(bmi, closeTo(21.48, 0.01));
      expect(bmr, closeTo(1139, 0.01));
      expect(burn, closeTo(1366.8, 0.01));
      expect(target, 1200);
    });
  });
}
