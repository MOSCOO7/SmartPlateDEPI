import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:smartplate/ai/wellness_advisor.dart';
import 'package:smartplate/logic/repositories/fake_repositories.dart';
import 'package:smartplate/models/meal.dart';
import 'package:smartplate/models/nutrients.dart';
import 'package:smartplate/models/user_profile.dart';

void main() {
  test('profile watch receives a save during its initial event', () async {
    final repository = FakeProfileRepository();
    addTearDown(repository.dispose);
    final updated = Completer<UserProfile>();
    final subscription = repository.watchProfile('u1').listen((profile) {
      if (profile == null) {
        unawaited(
          repository.saveProfile(const UserProfile(id: 'u1', ageYears: 31)),
        );
      } else {
        updated.complete(profile);
      }
    });
    addTearDown(subscription.cancel);
    expect(
      (await updated.future.timeout(const Duration(seconds: 2))).ageYears,
      31,
    );
  });

  test('meal watch receives a write during its initial empty event', () async {
    final repository = FakeMealsRepository();
    addTearDown(repository.dispose);
    final day = DateTime(2026, 12, 6, 12);
    final updated = Completer<List<Meal>>();
    final subscription = repository.watchMealsForDay('u1', day).listen((meals) {
      if (meals.isEmpty) {
        unawaited(
          repository.addMeal(
            'u1',
            Meal(
              id: 'meal',
              type: MealType.lunch,
              eatenAt: day,
              items: const [
                MealItem(
                  name: 'Rice',
                  amount: 100,
                  nutrients: Nutrients(calories: 130),
                ),
              ],
            ),
          ),
        );
      } else {
        updated.complete(meals);
      }
    });
    addTearDown(subscription.cancel);
    expect(
      (await updated.future.timeout(const Duration(seconds: 2))).single.id,
      'meal',
    );
  });

  test('partial profile save preserves omitted fields and allows clearing target weight', () async {
    final repository = FakeProfileRepository();
    addTearDown(repository.dispose);
    await repository.saveProfile(
      const UserProfile(
        id: 'u1',
        email: 'fixture@example.invalid',
        ageYears: 32,
        targetWeightKg: 74,
        restrictions: ['vegetarian'],
      ),
    );
    await repository.saveProfile(
      const UserProfile(
        id: 'u1',
        dailyCalorieTarget: 2200,
        restrictions: ['less_sugar'],
      ),
    );
    final merged = await repository.getProfile('u1');
    expect(merged?.email, 'fixture@example.invalid');
    expect(merged?.ageYears, 32);
    expect(merged?.targetWeightKg, 74);
    expect(merged?.dailyCalorieTarget, 2200);
    expect(merged?.restrictions, ['less_sugar']);
    await repository.saveProfile(
      const UserProfile(id: 'u1'),
      clearTargetWeight: true,
    );
    expect((await repository.getProfile('u1'))?.targetWeightKg, isNull);
  });

  test('reported age 17 selects neutral wellness language', () {
    const profile = UserProfile(id: 'u1', ageYears: 17, goal: Goal.lose);
    final input = buildAdviceInput(profile, arabic: false);
    expect(input, contains('Goal: eat well and stay healthy'));
    expect(input, isNot(contains('lose weight')));
    expect(input, isNot(contains('17')));
  });
}
