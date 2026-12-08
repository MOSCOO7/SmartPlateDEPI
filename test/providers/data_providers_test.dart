import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:smartplate/logic/providers.dart';
import 'package:smartplate/logic/repositories/custom_foods_repository.dart';
import 'package:smartplate/logic/repositories/fake_repositories.dart';

void main() {
  late ProviderContainer container;

  setUp(() {
    container = ProviderContainer(
      overrides: [useFakeRepositoriesProvider.overrideWithValue(true)],
    );
  });

  tearDown(() => container.dispose());

  test('fake repositories are disabled by default', () {
    final production = ProviderContainer();
    addTearDown(production.dispose);

    expect(production.read(useFakeRepositoriesProvider), isFalse);
  });

  test('fake mode exposes a demo user ID', () {
    final user = container.read(currentUserIdProvider);
    expect(user.value, 'demo_user');
  });

  test('fake mode provides FakeProfileRepository', () {
    expect(
      container.read(profileRepositoryProvider),
      isA<FakeProfileRepository>(),
    );
  });

  test('fake mode provides FakeFoodsRepository', () {
    // The user's own foods are added on top of the fake shared list.
    final foods = container.read(foodsRepositoryProvider);
    expect(foods, isA<CombinedFoodsRepository>());
    expect(
      (foods as CombinedFoodsRepository).catalog,
      isA<FakeFoodsRepository>(),
    );
  });

  test('fake mode provides FakeMealsRepository', () {
    expect(container.read(mealRepositoryProvider), isA<FakeMealsRepository>());
  });

  test('meal repository aliases share the same instance', () {
    expect(
      identical(
        container.read(mealRepositoryProvider),
        container.read(mealsRepositoryProvider),
      ),
      isTrue,
    );
  });

  test('profile provider returns demo profile', () async {
    final subscription = container.listen(
      profileProvider,
      (_, _) {},
      fireImmediately: true,
    );

    addTearDown(subscription.close);

    final profile = await container
        .read(profileProvider.future)
        .timeout(const Duration(seconds: 5));

    expect(profile?.id, 'demo_user');
    expect(profile?.displayName, 'Demo User');
  });

  test('daily target provider exposes profile target', () async {
    final subscription = container.listen(
      profileProvider,
      (_, _) {},
      fireImmediately: true,
    );

    addTearDown(subscription.close);

    await container
        .read(profileProvider.future)
        .timeout(const Duration(seconds: 5));

    final target = container.read(dailyCalorieTargetProvider);

    expect(target.value, 2500);
  });

  test('foods provider exposes sample foods', () async {
    final subscription = container.listen(
      foodsProvider,
      (_, _) {},
      fireImmediately: true,
    );

    addTearDown(subscription.close);

    final foods = await container
        .read(foodsProvider.future)
        .timeout(const Duration(seconds: 5));

    expect(foods, hasLength(3));
  });

  test('food search provider filters foods', () async {
    final subscription = container.listen(
      foodsProvider,
      (_, _) {},
      fireImmediately: true,
    );

    addTearDown(subscription.close);

    await container
        .read(foodsProvider.future)
        .timeout(const Duration(seconds: 5));

    final result = container.read(foodSearchProvider('rice'));

    expect(result.value, hasLength(1));
    expect(result.value?.first.id, 'fake_rice');
  });

  test('today meals provider starts empty', () async {
    final subscription = container.listen(
      todayMealsProvider,
      (_, _) {},
      fireImmediately: true,
    );

    addTearDown(subscription.close);

    final meals = await container
        .read(todayMealsProvider.future)
        .timeout(const Duration(seconds: 5));

    expect(meals, isEmpty);
  });

  test('meals for a selected day starts empty', () async {
    final provider = mealsForDayProvider(DateTime(2026, 12, 4));

    final subscription = container.listen(
      provider,
      (_, _) {},
      fireImmediately: true,
    );

    addTearDown(subscription.close);

    final meals = await container
        .read(provider.future)
        .timeout(const Duration(seconds: 5));

    expect(meals, isEmpty);
  });

  test('meals for a date range starts empty', () async {
    final provider = mealsForRangeProvider((
      start: DateTime(2026, 12, 1),
      end: DateTime(2026, 12, 4),
    ));

    final subscription = container.listen(
      provider,
      (_, _) {},
      fireImmediately: true,
    );

    addTearDown(subscription.close);

    final meals = await container
        .read(provider.future)
        .timeout(const Duration(seconds: 5));

    expect(meals, isEmpty);
  });
}
