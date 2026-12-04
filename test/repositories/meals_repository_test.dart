import 'package:flutter_test/flutter_test.dart';
import 'package:smartplate/logic/repositories/fake_repositories.dart';
import 'package:smartplate/models/meal.dart';

void main() {
  late FakeMealsRepository repository;

  final day = DateTime(2026, 12, 4);

  Meal createMeal({String id = '', DateTime? eatenAt, double amount = 100}) {
    return Meal(
      id: id,
      type: MealType.lunch,
      eatenAt: eatenAt ?? day,
      items: [
        MealItem.fromFood(
          FakeFoodsRepository.sampleFoods.first,
          quantity: amount,
        ),
      ],
    );
  }

  setUp(() {
    repository = FakeMealsRepository();
  });

  tearDown(() => repository.dispose());

  test('new repository starts empty', () async {
    final meals = await repository.watchMealsForDay('user1', day).first;

    expect(meals, isEmpty);
  });

  test('saves and retrieves a meal', () async {
    await repository.addMeal('user1', createMeal());

    final meals = await repository.watchMealsForDay('user1', day).first;

    expect(meals, hasLength(1));
    expect(meals.first.type, MealType.lunch);
  });

  test('generates an ID for a new meal', () async {
    await repository.addMeal('user1', createMeal());

    final meals = await repository.watchMealsForDay('user1', day).first;

    expect(meals.first.id, isNotEmpty);
  });

  test('preserves an existing meal ID', () async {
    await repository.addMeal('user1', createMeal(id: 'meal1'));

    final meals = await repository.watchMealsForDay('user1', day).first;

    expect(meals.first.id, 'meal1');
  });

  test('preserves nutritional totals', () async {
    await repository.addMeal('user1', createMeal(amount: 200));

    final meals = await repository.watchMealsForDay('user1', day).first;

    expect(meals.first.totals.calories, closeTo(260, 0.01));
    expect(meals.first.totals.proteinG, closeTo(5.4, 0.01));
    expect(meals.first.totals.carbsG, closeTo(56.4, 0.01));
    expect(meals.first.totals.fatG, closeTo(0.6, 0.01));
  });

  test('updates a meal without creating a duplicate', () async {
    await repository.addMeal('user1', createMeal(id: 'meal1'));

    await repository.addMeal('user1', createMeal(id: 'meal1', amount: 200));

    final meals = await repository.watchMealsForDay('user1', day).first;

    expect(meals, hasLength(1));
    expect(meals.first.totals.calories, closeTo(260, 0.01));
  });

  test('deletes an existing meal', () async {
    await repository.addMeal('user1', createMeal(id: 'meal1'));

    await repository.deleteMeal('user1', 'meal1');

    final meals = await repository.watchMealsForDay('user1', day).first;

    expect(meals, isEmpty);
  });

  test('isolates meals belonging to different users', () async {
    await repository.addMeal('user1', createMeal());

    final meals = await repository.watchMealsForDay('user2', day).first;

    expect(meals, isEmpty);
  });

  test('filters meals by selected day', () async {
    await repository.addMeal(
      'user1',
      createMeal(eatenAt: DateTime(2026, 12, 3)),
    );

    await repository.addMeal('user1', createMeal());

    final meals = await repository.watchMealsForDay('user1', day).first;

    expect(meals, hasLength(1));
    expect(meals.first.date, '2026-12-04');
  });

  test('date range includes both boundary dates', () async {
    for (var d = 1; d <= 5; d++) {
      await repository.addMeal(
        'user1',
        createMeal(eatenAt: DateTime(2026, 12, d)),
      );
    }

    final meals = await repository
        .watchMealsForRange(
          'user1',
          DateTime(2026, 12, 2),
          DateTime(2026, 12, 4),
        )
        .first;

    expect(meals, hasLength(3));
    expect(meals.first.date, '2026-12-02');
    expect(meals.last.date, '2026-12-04');
  });

  test('returns meals in chronological order', () async {
    await repository.addMeal(
      'user1',
      createMeal(eatenAt: DateTime(2026, 12, 4, 18)),
    );

    await repository.addMeal(
      'user1',
      createMeal(eatenAt: DateTime(2026, 12, 4, 8)),
    );

    final meals = await repository.watchMealsForDay('user1', day).first;

    expect(meals.first.eatenAt.hour, 8);
    expect(meals.last.eatenAt.hour, 18);
  });

  test('rejects an invalid date range', () async {
    await expectLater(
      repository.watchMealsForRange(
        'user1',
        DateTime(2026, 12, 5),
        DateTime(2026, 12, 1),
      ),
      emitsError(isA<ArgumentError>()),
    );
  });
}
