import 'package:flutter_test/flutter_test.dart';
import 'package:smartplate/ai/meal_parse_result.dart';
import 'package:smartplate/logic/repositories/fake_repositories.dart';
import 'package:smartplate/logic/services/meal_logging_service.dart';
import 'package:smartplate/models/food.dart';
import 'package:smartplate/models/meal.dart';
import 'package:smartplate/models/nutrients.dart';

void main() {
  late FakeFoodsRepository foods;
  late FakeMealsRepository meals;
  late MealLoggingService service;

  final day = DateTime(2026, 12, 4, 12);

  const rice = ParsedFoodItem(
    food: 'Cooked rice',
    quantity: 200,
    unit: MealUnit.g,
  );

  const chicken = ParsedFoodItem(
    food: 'Chicken breast',
    quantity: 150,
    unit: MealUnit.g,
  );

  ParsedFoodItem item(String food, double quantity, MealUnit unit) =>
      ParsedFoodItem(food: food, quantity: quantity, unit: unit);

  Matcher errorKind(MealLoggingErrorKind kind) =>
      isA<MealLoggingException>().having((error) => error.kind, 'kind', kind);

  setUp(() {
    foods = FakeFoodsRepository();
    meals = FakeMealsRepository();

    service = MealLoggingService(
      foodsRepository: foods,
      mealsRepository: meals,
    );
  });

  tearDown(() => meals.dispose());

  test('matches food by English name', () async {
    final food = await service.resolveFood(rice);
    expect(food.id, 'fake_rice');
  });

  test('matches food by Arabic name', () async {
    final food = await service.resolveFood(item('أرز مطبوخ', 100, MealUnit.g));

    expect(food.id, 'fake_rice');
  });

  test('matches food regardless of English letter case', () async {
    final food = await service.resolveFood(
      item('COOKED RICE', 100, MealUnit.g),
    );

    expect(food.id, 'fake_rice');
  });

  test('matches food using parser food ID', () async {
    final food = await service.resolveFood(
      const ParsedFoodItem(
        food: 'rice',
        quantity: 100,
        unit: MealUnit.g,
        foodId: 'fake_rice',
      ),
    );

    expect(food.id, 'fake_rice');
  });

  test('scales calories by weight', () async {
    final result = await service.buildItem(rice);

    expect(result.amount, 200);
    expect(result.nutrients.calories, closeTo(260, 0.01));
  });

  test('scales all macronutrients', () async {
    final result = await service.buildItem(rice);

    expect(result.nutrients.proteinG, closeTo(5.4, 0.01));
    expect(result.nutrients.carbsG, closeTo(56.4, 0.01));
    expect(result.nutrients.fatG, closeTo(0.6, 0.01));
  });

  test('supports milliliter quantities', () async {
    final result = await service.buildItem(item('Milk', 250, MealUnit.ml));

    expect(result.unit, 'ml');
    expect(result.amount, 250);
    expect(result.nutrients.calories, closeTo(152.5, 0.01));
  });

  test('converts named portions into grams', () async {
    final result = await service.buildItem(
      item('Cooked rice', 2, MealUnit.cup),
    );

    expect(result.amount, 316);
    expect(result.quantity, 2);
    expect(result.nutrients.calories, closeTo(410.8, 0.01));
  });

  test('supports standard servings', () async {
    final result = await service.buildItem(
      item('Cooked rice', 2, MealUnit.serving),
    );

    expect(result.amount, 200);
    expect(result.nutrients.calories, closeTo(260, 0.01));
  });

  test('supports fractional quantities', () async {
    final result = await service.buildItem(
      item('Cooked rice', 0.5, MealUnit.serving),
    );

    expect(result.amount, 50);
    expect(result.nutrients.calories, closeTo(65, 0.01));
  });

  test('rejects zero quantity', () async {
    await expectLater(
      service.buildItem(item('Cooked rice', 0, MealUnit.g)),
      throwsA(errorKind(MealLoggingErrorKind.invalidQuantity)),
    );
  });

  test('rejects negative quantity', () async {
    await expectLater(
      service.buildItem(item('Cooked rice', -10, MealUnit.g)),
      throwsA(errorKind(MealLoggingErrorKind.invalidQuantity)),
    );
  });

  test('rejects non-finite quantity', () async {
    await expectLater(
      service.buildItem(item('Cooked rice', double.nan, MealUnit.g)),
      throwsA(errorKind(MealLoggingErrorKind.invalidQuantity)),
    );
  });

  test('rejects quantities above parser limits', () async {
    await expectLater(
      service.buildItem(item('Cooked rice', 3001, MealUnit.g)),
      throwsA(errorKind(MealLoggingErrorKind.invalidQuantity)),
    );
  });

  test('rejects unknown food', () async {
    await expectLater(
      service.buildItem(item('Unknown food', 100, MealUnit.g)),
      throwsA(errorKind(MealLoggingErrorKind.foodNotFound)),
    );
  });

  test('requires confirmation for partial food matches', () async {
    await expectLater(
      service.buildItem(item('rice', 100, MealUnit.g)),
      throwsA(errorKind(MealLoggingErrorKind.ambiguousFood)),
    );
  });

  test('rejects incompatible measurement units', () async {
    await expectLater(
      service.buildItem(item('Milk', 100, MealUnit.g)),
      throwsA(errorKind(MealLoggingErrorKind.incompatibleUnit)),
    );
  });

  test('rejects undefined portions', () async {
    await expectLater(
      service.buildItem(item('Cooked rice', 1, MealUnit.bottle)),
      throwsA(errorKind(MealLoggingErrorKind.unknownPortion)),
    );
  });

  test('does not guess undefined portion sizes', () async {
    await expectLater(
      service.buildItem(
        const ParsedFoodItem(
          food: 'Cooked rice',
          quantity: 1,
          unit: MealUnit.cup,
          size: PortionSize.large,
        ),
      ),
      throwsA(errorKind(MealLoggingErrorKind.unknownPortion)),
    );
  });

  test('calculates combined meal totals', () async {
    final meal = await service.buildMeal(
      parsedItems: [rice, chicken],
      type: MealType.lunch,
      eatenAt: day,
    );

    expect(meal.items, hasLength(2));
    expect(meal.totals.calories, closeTo(507.5, 0.01));
    expect(meal.totals.proteinG, closeTo(51.9, 0.01));
    expect(meal.totals.carbsG, closeTo(56.4, 0.01));
    expect(meal.totals.fatG, closeTo(6, 0.01));
  });

  test('rejects an empty meal', () async {
    await expectLater(
      service.buildMeal(parsedItems: [], type: MealType.lunch),
      throwsA(errorKind(MealLoggingErrorKind.emptyMeal)),
    );
  });

  test('building a meal does not save it', () async {
    await service.buildMeal(
      parsedItems: [rice],
      type: MealType.lunch,
      eatenAt: day,
    );

    final stored = await meals.watchMealsForDay('user1', day).first;

    expect(stored, isEmpty);
  });

  test('saves a confirmed meal to the repository', () async {
    final meal = await service.buildMeal(
      parsedItems: [rice, chicken],
      type: MealType.lunch,
      eatenAt: day,
    );

    await service.saveMeal(userId: 'user1', meal: meal);

    final stored = await meals.watchMealsForDay('user1', day).first;

    expect(stored, hasLength(1));
    expect(stored.first.totals.calories, closeTo(507.5, 0.01));
  });

  test('rejects saving without a user ID', () async {
    final meal = await service.buildMeal(
      parsedItems: [rice],
      type: MealType.lunch,
    );

    await expectLater(
      service.saveMeal(userId: '', meal: meal),
      throwsA(errorKind(MealLoggingErrorKind.notAuthenticated)),
    );
  });

  test('supports an injected external food search', () async {
    final externalService = MealLoggingService(
      foodsRepository: foods,
      mealsRepository: meals,
      externalFoodSearch: (query) async => [
        const Food(
          id: 'external_apple',
          nameEn: 'Apple',
          nameAr: 'تفاح',
          servingSize: 100,
          servingUnit: 'g',
          perServing: Nutrients(
            calories: 52,
            proteinG: 0.3,
            carbsG: 14,
            fatG: 0.2,
          ),
        ),
      ],
    );

    final result = await externalService.buildItem(
      item('Apple', 200, MealUnit.g),
    );

    expect(result.foodId, 'external_apple');
    expect(result.nutrients.calories, closeTo(104, 0.01));
  });
}
