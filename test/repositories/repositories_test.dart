import 'package:flutter_test/flutter_test.dart';

import 'package:smartplate/logic/repositories/fake_repositories.dart';
import 'package:smartplate/models/user_profile.dart';

void main() {
  group('FakeProfileRepository', () {
    late FakeProfileRepository repository;

    setUp(() {
      repository = FakeProfileRepository();
    });

    tearDown(() => repository.dispose());

    test('returns null for an unknown user', () async {
      expect(await repository.getProfile('unknown'), isNull);
    });

    test('saves and retrieves a profile', () async {
      const profile = UserProfile(
        id: 'user1',
        displayName: 'Test User',
        dailyCalorieTarget: 2200,
      );

      await repository.saveProfile(profile);

      final result = await repository.getProfile('user1');

      expect(result?.displayName, 'Test User');
      expect(result?.dailyCalorieTarget, 2200);
    });

    test('updates an existing profile', () async {
      await repository.saveProfile(
        const UserProfile(id: 'user1', dailyCalorieTarget: 2000),
      );

      await repository.saveProfile(
        const UserProfile(id: 'user1', dailyCalorieTarget: 2300),
      );

      final result = await repository.getProfile('user1');

      expect(result?.dailyCalorieTarget, 2300);
    });

    test('keeps profiles isolated by user ID', () async {
      await repository.saveProfile(
        const UserProfile(id: 'user1', dailyCalorieTarget: 2000),
      );

      expect(await repository.getProfile('user2'), isNull);
    });

    test('profile stream returns saved data', () async {
      await repository.saveProfile(
        const UserProfile(id: 'user1', dailyCalorieTarget: 1800),
      );

      final profile = await repository.watchProfile('user1').first;

      expect(profile?.dailyCalorieTarget, 1800);
    });

    test('profile stream returns null for missing user', () async {
      expect(await repository.watchProfile('unknown').first, isNull);
    });
  });

  group('FakeFoodsRepository', () {
    late FakeFoodsRepository repository;

    setUp(() {
      repository = FakeFoodsRepository();
    });

    test('returns three sample foods', () async {
      expect(await repository.getFoods(), hasLength(3));
    });

    test('retrieves food by ID', () async {
      final food = await repository.getFood('fake_rice');

      expect(food, isNotNull);
      expect(food?.nameEn, 'Cooked rice');
    });

    test('returns null for an unknown food ID', () async {
      expect(await repository.getFood('unknown'), isNull);
    });

    test('searches English food names', () async {
      final results = await repository.searchFoods('rice');

      expect(results, hasLength(1));
      expect(results.first.id, 'fake_rice');
    });

    test('searches Arabic food names', () async {
      final results = await repository.searchFoods('أرز');

      expect(results, hasLength(1));
      expect(results.first.id, 'fake_rice');
    });

    test('search is case insensitive', () async {
      final results = await repository.searchFoods('RICE');

      expect(results, hasLength(1));
    });

    test('unknown food search returns an empty list', () async {
      expect(await repository.searchFoods('unknown_food_xyz'), isEmpty);
    });

    test('food stream exposes sample foods', () async {
      expect(await repository.watchFoods().first, hasLength(3));
    });

    test('supports an empty custom food database', () async {
      final empty = FakeFoodsRepository(foods: []);

      expect(await empty.getFoods(), isEmpty);
    });

    test('returned food list cannot modify repository data', () async {
      final foods = await repository.getFoods();

      expect(() => foods.clear(), throwsUnsupportedError);
      expect(await repository.getFoods(), hasLength(3));
    });
  });
}
