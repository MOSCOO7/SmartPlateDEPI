import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartplate/logic/providers.dart';
import 'package:smartplate/logic/repositories/fake_repositories.dart';
import 'package:smartplate/models/meal.dart';
import 'package:smartplate/models/user_profile.dart';

void main() {
  late ProviderContainer container;

  setUp(() {
    container = ProviderContainer(
      overrides: [useFakeRepositoriesProvider.overrideWithValue(true)],
    );
  });

  tearDown(() => container.dispose());

  Meal createMeal() => Meal(
    id: 'test_meal',
    type: MealType.lunch,
    eatenAt: DateTime.now(),
    items: [
      MealItem.fromFood(FakeFoodsRepository.sampleFoods.first, quantity: 200),
    ],
  );

  test('today meals provider reacts to a saved meal', () async {
    final subscription = container.listen(
      todayMealsProvider,
      (_, _) {},
      fireImmediately: true,
    );

    addTearDown(subscription.close);

    final initial = await container
        .read(todayMealsProvider.future)
        .timeout(const Duration(seconds: 5));

    expect(initial, isEmpty);

    final updated = container
        .read(mealRepositoryProvider)
        .watchMealsForDay('demo_user', DateTime.now())
        .firstWhere((meals) => meals.isNotEmpty);

    await Future<void>.delayed(Duration.zero);

    await container
        .read(mealRepositoryProvider)
        .addMeal('demo_user', createMeal());

    await updated.timeout(const Duration(seconds: 5));
    await Future<void>.delayed(Duration.zero);

    expect(container.read(todayMealsProvider).value, hasLength(1));

    expect(
      container.read(todayMealsProvider).value!.first.totals.calories,
      closeTo(260, 0.01),
    );
  });

  test('today meals provider reacts to meal deletion', () async {
    final repository = container.read(mealRepositoryProvider);

    await repository.addMeal('demo_user', createMeal());

    final subscription = container.listen(
      todayMealsProvider,
      (_, _) {},
      fireImmediately: true,
    );

    addTearDown(subscription.close);

    final initial = await container
        .read(todayMealsProvider.future)
        .timeout(const Duration(seconds: 5));

    expect(initial, hasLength(1));

    await Future<void>.delayed(Duration.zero);

    await repository.deleteMeal('demo_user', 'test_meal');

    await Future<void>.delayed(const Duration(milliseconds: 50));

    expect(container.read(todayMealsProvider).value, isEmpty);
  });

  test('daily target reacts to profile updates', () async {
    final subscription = container.listen(
      dailyCalorieTargetProvider,
      (_, _) {},
      fireImmediately: true,
    );

    addTearDown(subscription.close);

    await container
        .read(profileProvider.future)
        .timeout(const Duration(seconds: 5));

    expect(container.read(dailyCalorieTargetProvider).value, 2500);

    await Future<void>.delayed(Duration.zero);

    await container
        .read(profileRepositoryProvider)
        .saveProfile(
          const UserProfile(id: 'demo_user', dailyCalorieTarget: 2200),
        );

    await Future<void>.delayed(const Duration(milliseconds: 50));

    expect(container.read(dailyCalorieTargetProvider).value, 2200);
  });
}
