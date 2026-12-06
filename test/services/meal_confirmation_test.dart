import 'package:flutter_test/flutter_test.dart';
import 'package:smartplate/ai/meal_parse_result.dart';
import 'package:smartplate/logic/repositories/fake_repositories.dart';
import 'package:smartplate/logic/services/meal_logging_service.dart';
import 'package:smartplate/models/food.dart';
import 'package:smartplate/models/meal.dart';
import 'package:smartplate/models/nutrients.dart';

const _rice = ParsedFoodItem(food: 'rice', quantity: 100, unit: MealUnit.g);
const _choices = [
  Food(
    id: 'white-rice',
    nameEn: 'Cooked white rice',
    nameAr: 'White rice',
    servingSize: 100,
    servingUnit: 'g',
    perServing: Nutrients(calories: 130),
  ),
  Food(
    id: 'brown-rice',
    nameEn: 'Cooked brown rice',
    nameAr: 'Brown rice',
    servingSize: 100,
    servingUnit: 'g',
    perServing: Nutrients(calories: 110),
  ),
];

void main() {
  late FakeMealsRepository meals;
  late MealLoggingService service;

  setUp(() {
    meals = FakeMealsRepository();
    service = MealLoggingService(
      foodsRepository: FakeFoodsRepository(foods: _choices),
      mealsRepository: meals,
    );
  });

  tearDown(() => meals.dispose());

  test(
    'confirmed candidate determines the preview without saving it',
    () async {
      final preview = await service.buildMeal(
        parsedItems: [_rice],
        type: MealType.lunch,
        confirmFood: (query, choices) async {
          expect(query, 'rice');
          expect(choices.map((food) => food.id), ['white-rice', 'brown-rice']);
          return choices.last;
        },
      );
      expect(preview.items.single.foodId, 'brown-rice');
      expect(preview.totals.calories, 110);
      expect(
        await meals.watchMealsForDay('demo_user', preview.eatenAt).first,
        isEmpty,
      );
    },
  );

  test(
    'cancelling candidate confirmation leaves the ambiguity explicit',
    () async {
      await expectLater(
        service.buildMeal(
          parsedItems: [_rice],
          type: MealType.lunch,
          confirmFood: (query, candidates) async => null,
        ),
        throwsA(
          isA<MealLoggingException>().having(
            (error) => error.kind,
            'kind',
            MealLoggingErrorKind.ambiguousFood,
          ),
        ),
      );
    },
  );
}
