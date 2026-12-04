import 'package:flutter_test/flutter_test.dart';
import 'package:smartplate/ai/meal_parse_result.dart';
import 'package:smartplate/logic/repositories/fake_repositories.dart';
import 'package:smartplate/logic/services/meal_logging_service.dart';
import 'package:smartplate/models/food.dart';
import 'package:smartplate/models/meal.dart';
import 'package:smartplate/models/nutrients.dart';

void main() {
  late FakeMealsRepository meals;
  late MealLoggingService service;

  final day = DateTime(2026, 12, 4);

  Matcher errorKind(MealLoggingErrorKind kind) =>
      isA<MealLoggingException>().having((error) => error.kind, 'kind', kind);

  Meal manualMeal({
    double amount = 100,
    double calories = 130,
    String unit = 'g',
  }) => Meal(
    id: 'manual_meal',
    type: MealType.lunch,
    eatenAt: day,
    items: [
      MealItem(
        name: 'Rice',
        amount: amount,
        unit: unit,
        nutrients: Nutrients(calories: calories),
      ),
    ],
  );

  setUp(() {
    meals = FakeMealsRepository();

    service = MealLoggingService(
      foodsRepository: FakeFoodsRepository(),
      mealsRepository: meals,
    );
  });

  tearDown(() => meals.dispose());

  test('rejects manually constructed negative amounts', () async {
    await expectLater(
      service.saveMeal(userId: 'user1', meal: manualMeal(amount: -100)),
      throwsA(errorKind(MealLoggingErrorKind.invalidQuantity)),
    );
  });

  test('rejects manually constructed infinite amounts', () async {
    await expectLater(
      service.saveMeal(
        userId: 'user1',
        meal: manualMeal(amount: double.infinity),
      ),
      throwsA(errorKind(MealLoggingErrorKind.invalidQuantity)),
    );
  });

  test('rejects unsupported storage units', () async {
    await expectLater(
      service.saveMeal(
        userId: 'user1',
        meal: manualMeal(unit: 'unknown'),
      ),
      throwsA(errorKind(MealLoggingErrorKind.invalidQuantity)),
    );
  });

  test('rejects negative nutritional values', () async {
    await expectLater(
      service.saveMeal(userId: 'user1', meal: manualMeal(calories: -130)),
      throwsA(errorKind(MealLoggingErrorKind.invalidNutrition)),
    );
  });

  test('rejects non-finite nutritional values', () async {
    await expectLater(
      service.saveMeal(
        userId: 'user1',
        meal: manualMeal(calories: double.nan),
      ),
      throwsA(errorKind(MealLoggingErrorKind.invalidNutrition)),
    );
  });

  test('rejects saving a manually constructed empty meal', () async {
    await expectLater(
      service.saveMeal(
        userId: 'user1',
        meal: Meal(id: '', type: MealType.lunch, eatenAt: day, items: []),
      ),
      throwsA(errorKind(MealLoggingErrorKind.emptyMeal)),
    );
  });

  test('invalid meals are not persisted', () async {
    await expectLater(
      service.saveMeal(userId: 'user1', meal: manualMeal(calories: -1)),
      throwsA(errorKind(MealLoggingErrorKind.invalidNutrition)),
    );

    final stored = await meals.watchMealsForDay('user1', day).first;

    expect(stored, isEmpty);
  });

  test('rejects foods with an invalid serving size', () async {
    final externalService = MealLoggingService(
      foodsRepository: FakeFoodsRepository(),
      mealsRepository: meals,
      externalFoodSearch: (_) async => [
        const Food(
          id: 'invalid_food',
          nameEn: 'Invalid food',
          nameAr: '',
          servingSize: 0,
          servingUnit: 'g',
          perServing: Nutrients(calories: 100),
        ),
      ],
    );

    await expectLater(
      externalService.buildItem(
        const ParsedFoodItem(
          food: 'Invalid food',
          quantity: 100,
          unit: MealUnit.g,
        ),
      ),
      throwsA(errorKind(MealLoggingErrorKind.invalidNutrition)),
    );
  });
}
