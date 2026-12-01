import 'package:flutter_test/flutter_test.dart';
import 'package:smartplate/models/food.dart';
import 'package:smartplate/models/meal.dart';
import 'package:smartplate/models/nutrients.dart';

void main() {
  test('meal totals add up all items', () {
    final meal = Meal(
      id: 'm1',
      type: MealType.lunch,
      eatenAt: DateTime(2026, 12, 1, 13, 5),
      items: const [
        MealItem(
          name: 'Rice',
          amount: 150,
          nutrients: Nutrients(calories: 195, carbsG: 42),
        ),
        MealItem(
          name: 'Chicken',
          amount: 100,
          nutrients: Nutrients(calories: 165, proteinG: 31),
        ),
      ],
    );

    expect(meal.totals.calories, 360);
    expect(meal.totals.proteinG, 31);
    expect(meal.date, '2026-12-01');
  });

  test('food search ignores Arabic spelling variants; amounts scale', () {
    const taameya = Food(
      id: 'taameya',
      nameEn: 'Taameya (Egyptian Falafel)',
      nameAr: 'طعمية',
      servingSize: 17,
      servingUnit: 'g',
      perServing: Nutrients(calories: 57, proteinG: 2.3),
    );
    const rice = Food(
      id: 'food-4',
      nameEn: 'Rice, cooked',
      nameAr: 'أرز مطبوخ',
      servingSize: 100,
      servingUnit: 'g',
      perServing: Nutrients(calories: 130),
    );

    expect(taameya.matches('طعميه'), isTrue); // ه instead of ة
    expect(taameya.matches('falafel'), isTrue);
    expect(rice.matches('ارز'), isTrue); // ا instead of أ
    expect(rice.matches('koshary'), isFalse);
    expect(taameya.forAmount(34).calories, 114); // 2 pieces
  });

  test('log by portion or by grams gives the same calories', () {
    const bread = Food(
      id: 'food-2',
      nameEn: 'Baladi bread',
      nameAr: 'عيش بلدي',
      servingSize: 100,
      servingUnit: 'g',
      perServing: Nutrients(calories: 240),
      portions: [Portion(nameAr: 'رغيف', nameEn: 'loaf', size: 90)],
    );
    final loaf = bread.portions.first;

    final byPortion = MealItem.fromFood(bread, quantity: 2, portion: loaf);
    final byGrams = MealItem.fromFood(bread, quantity: 180);

    expect(byPortion.amount, 180);
    expect(byPortion.nutrients.calories, closeTo(432, 0.001));
    expect(byGrams.nutrients.calories, closeTo(432, 0.001));
    expect(byPortion.amountLabel(arabic: true), '2 × رغيف (180 g)');
    expect(byGrams.amountLabel(arabic: false), '180 g');

    // Survives a round trip through Firestore's map format.
    final back = MealItem.fromMap(byPortion.toMap());
    expect(back.portion?.nameEn, 'loaf');
    expect(back.quantity, 2);

    // "serving" is offered because no portion is 100 g.
    expect(bread.portionChoices.map((p) => p.nameEn), ['loaf', 'serving']);
  });

  test('toFirestore writes the fields from the data model', () {
    final map = Meal(
      id: 'm1',
      type: MealType.snack,
      eatenAt: DateTime(2026, 1, 9),
      items: const [],
      source: MealSource.aiPhoto,
    ).toFirestore();

    expect(map['mealType'], 'snack');
    expect(map['date'], '2026-01-09');
    expect(map['source'], 'ai_photo');
  });
}
