import 'package:flutter_test/flutter_test.dart';
import 'package:smartplate/ai/meal_parse_result.dart';
import 'package:smartplate/ai/rule_meal_parser.dart';
import 'package:smartplate/logic/repositories/custom_foods_repository.dart';
import 'package:smartplate/logic/repositories/fake_repositories.dart';
import 'package:smartplate/logic/services/meal_logging_service.dart';
import 'package:smartplate/logic/services/recipe_builder.dart';
import 'package:smartplate/models/food.dart';
import 'package:smartplate/models/meal.dart';
import 'package:smartplate/models/nutrients.dart';

const _rice = Food(
  id: 'rice',
  nameEn: 'Cooked rice',
  nameAr: 'أرز مطبوخ',
  servingSize: 100,
  servingUnit: 'g',
  perServing: Nutrients(calories: 130, proteinG: 2.7, carbsG: 28.2),
);

void main() {
  test('one serving is the pot divided by the servings', () {
    final food = buildRecipeFood(
      id: 'r1',
      name: ' Mum rice ',
      servings: 4,
      ingredients: [MealItem.fromFood(_rice, quantity: 400)],
    );
    expect(food.nameEn, 'Mum rice');
    expect(food.servingSize, 100);
    expect(food.perServing.calories, 130);
    expect(food.portionChoices.single.nameEn, 'serving');
  });

  test('a recipe needs a name, ingredients and sensible servings', () {
    final rice = [MealItem.fromFood(_rice, quantity: 100)];
    expect(
      () => buildRecipeFood(id: 'x', name: '', ingredients: rice, servings: 1),
      throwsArgumentError,
    );
    expect(
      () => buildRecipeFood(id: 'x', name: 'a', ingredients: [], servings: 1),
      throwsArgumentError,
    );
    expect(
      () => buildRecipeFood(id: 'x', name: 'a', ingredients: rice, servings: 0),
      throwsArgumentError,
    );
  });

  test('typed numbers are checked', () {
    const ok = Nutrients(calories: 60, proteinG: 3, carbsG: 8, fatG: 1);
    expect(checkCustomFood(amount: 100, nutrients: ok), isNull);
    expect(
      checkCustomFood(amount: 100, nutrients: const Nutrients(calories: 1000)),
      isNotNull,
    );
    expect(
      checkCustomFood(amount: 10, nutrients: const Nutrients(proteinG: 20)),
      isNotNull,
    );
    expect(checkCustomFood(amount: 0, nutrients: ok), isNotNull);
  });

  test('meal logging finds the user\'s recipe by name', () async {
    final custom = FakeCustomFoodsRepository();
    final recipe = buildRecipeFood(
      id: 'user_1',
      name: 'ملوخية ماما',
      servings: 2,
      ingredients: [MealItem.fromFood(_rice, quantity: 300)],
    );
    await custom.saveFood(
      'u1',
      recipe,
      source: FoodSource.recipe,
      sourceName: '',
    );
    final service = MealLoggingService(
      foodsRepository: CombinedFoodsRepository(
        FakeFoodsRepository(foods: const [_rice]),
        custom,
        'u1',
      ),
      mealsRepository: FakeMealsRepository(),
    );
    final item = await service.buildItem(
      const ParsedFoodItem(
        food: 'ملوخية ماما',
        quantity: 1,
        unit: MealUnit.serving,
      ),
    );
    // Written in Arabic, without AI.
    final foods = await CombinedFoodsRepository(
      FakeFoodsRepository(foods: const [_rice]),
      custom,
      'u1',
    ).getFoods();
    final parsed = RuleMealParser(foods).parse('حصة ملوخية ماما');
    expect(parsed, isA<MealParsed>());
    final first = (parsed as MealParsed).items.single;
    expect(first.unit, MealUnit.serving);
    expect((await service.buildItem(first)).amount, 150);

    expect(item.amount, 150);
    expect(item.nutrients.calories, 195);

    // Another user doesn't see it.
    final other = CombinedFoodsRepository(
      FakeFoodsRepository(foods: const [_rice]),
      custom,
      'u2',
    );
    expect((await other.getFoods()).map((f) => f.id), ['rice']);
  });

  test('the combined list updates when a food is saved', () async {
    final custom = FakeCustomFoodsRepository();
    final repo = CombinedFoodsRepository(
      FakeFoodsRepository(foods: const [_rice]),
      custom,
      'u1',
    );
    final updates = repo.watchFoods().map((l) => l.length).take(2).toList();
    await Future<void>.delayed(Duration.zero);
    await custom.saveFood(
      'u1',
      _rice.copyId('user_2'),
      source: 'user',
      sourceName: '',
    );
    expect(await updates, [1, 2]);
  });
}

extension on Food {
  Food copyId(String id) => Food(
    id: id,
    nameEn: 'Own rice',
    nameAr: 'رز بيتي',
    servingSize: servingSize,
    servingUnit: servingUnit,
    perServing: perServing,
  );
}
