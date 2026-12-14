import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartplate/ai/ai_provider.dart';
import 'package:smartplate/ai/api_key_store.dart';
import 'package:smartplate/app/smart_plate_app.dart';
import 'package:smartplate/logic/api_key_controller.dart';
import 'package:smartplate/logic/providers.dart';
import 'package:smartplate/logic/repositories/custom_foods_repository.dart';
import 'package:smartplate/logic/repositories/fake_repositories.dart';
import 'package:smartplate/logic/services/meal_guard_service.dart';
import 'package:smartplate/models/meal.dart';
import 'package:smartplate/models/nutrients.dart';
import 'package:smartplate/models/user_profile.dart';

void main() {
  group('MealGuardService (Anti-Cheat & Health Risk Control)', () {
    const guard = MealGuardService();
    final baseTime = DateTime(2026, 12, 12, 13, 0);

    Meal sampleMeal({
      String id = 'm1',
      double calories = 400,
      DateTime? eatenAt,
      String foodId = 'rice',
      double amount = 100,
    }) {
      return Meal(
        id: id,
        type: MealType.lunch,
        eatenAt: eatenAt ?? baseTime,
        items: [
          MealItem(
            foodId: foodId,
            name: 'Cooked rice',
            amount: amount,
            nutrients: Nutrients(calories: calories),
          ),
        ],
      );
    }

    test('blocks rapid duplicate meal within 5 minutes', () {
      final existing = [
        sampleMeal(id: 'm1', eatenAt: baseTime.subtract(const Duration(minutes: 2))),
      ];
      final result = guard.evaluate(
        meal: sampleMeal(id: 'm2', eatenAt: baseTime),
        todayMeals: existing,
        dailyTarget: 2200,
      );
      expect(result.isBlocked, isTrue);
      expect(result.reason, MealGuardReason.rapidDuplicate);
    });

    test('warns on 2nd identical meal after 5 minutes, blocks on 4th attempt (3+ logged)', () {
      final twoMeals = [
        sampleMeal(id: 'm1', eatenAt: baseTime.subtract(const Duration(hours: 4))),
        sampleMeal(id: 'm2', eatenAt: baseTime.subtract(const Duration(hours: 2))),
      ];
      final warn = guard.evaluate(
        meal: sampleMeal(id: 'm3', eatenAt: baseTime),
        todayMeals: twoMeals,
        dailyTarget: 2500,
      );
      expect(warn.isWarning, isTrue);
      expect(warn.reason, MealGuardReason.repeatedMealToday);

      final threeMeals = [
        ...twoMeals,
        sampleMeal(id: 'm3', eatenAt: baseTime.subtract(const Duration(hours: 1))),
      ];
      final block = guard.evaluate(
        meal: sampleMeal(id: 'm4', eatenAt: baseTime),
        todayMeals: threeMeals,
        dailyTarget: 2500,
      );
      expect(block.isBlocked, isTrue);
      expect(block.reason, MealGuardReason.excessiveDailyRepetitions);
    });

    test('blocks extreme single meal calories (> 4000 kcal)', () {
      final result = guard.evaluate(
        meal: sampleMeal(calories: 4500),
        todayMeals: const [],
        dailyTarget: 2200,
      );
      expect(result.isBlocked, isTrue);
      expect(result.reason, MealGuardReason.extremeSingleMealCalories);
    });

    test('blocks extreme daily overload and 12+ meals/day', () {
      final overloaded = guard.evaluate(
        meal: sampleMeal(id: 'm2', calories: 2500, foodId: 'chicken'),
        todayMeals: [sampleMeal(id: 'm1', calories: 3800)],
        dailyTarget: 2000,
      );
      expect(overloaded.isBlocked, isTrue);
      expect(overloaded.reason, MealGuardReason.extremeDailyCalories);

      final twelve = List.generate(
        12,
        (i) => sampleMeal(
          id: 'm$i',
          foodId: 'f$i',
          calories: 100,
          eatenAt: baseTime.subtract(Duration(minutes: (i + 1) * 20)),
        ),
      );
      final capped = guard.evaluate(
        meal: sampleMeal(id: 'm13', foodId: 'f13', calories: 100),
        todayMeals: twelve,
        dailyTarget: 2200,
      );
      expect(capped.isBlocked, isTrue);
      expect(capped.reason, MealGuardReason.maxDailyMealsReached);
    });
  });

  group('UI: Delete meal, Anti-cheat block & Register unfamiliar food', () {
    const profile = UserProfile(
      id: 'demo_user',
      displayName: 'Test User',
      dailyCalorieTarget: 2200,
    );

    final emptyKeys = _MemoryKeyStore();

    testWidgets('deletes a meal from Today screen with confirmation', (
      tester,
    ) async {
      final profiles = FakeProfileRepository(profiles: {'demo_user': profile});
      final meals = FakeMealsRepository();
      addTearDown(profiles.dispose);
      addTearDown(meals.dispose);

      await meals.addMeal(
        'demo_user',
        Meal(
          id: 'meal-1',
          type: MealType.lunch,
          eatenAt: DateTime.now(),
          items: const [
            MealItem(
              name: 'Grilled fish',
              amount: 200,
              nutrients: Nutrients(calories: 320),
            ),
          ],
        ),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            useFakeRepositoriesProvider.overrideWithValue(true),
            profileRepositoryProvider.overrideWithValue(profiles),
            mealRepositoryProvider.overrideWithValue(meals),
            foodsRepositoryProvider.overrideWithValue(FakeFoodsRepository()),
            apiKeyStoreProvider.overrideWithValue(emptyKeys),
          ],
          child: const SmartPlateApp(showSplashInitially: false),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Grilled fish'), findsOneWidget);
      await tester.ensureVisible(find.byTooltip('Delete meal'));
      await tester.tap(find.byTooltip('Delete meal'));
      await tester.pumpAndSettle();
      expect(find.text('Delete meal?'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
      await tester.pumpAndSettle();

      expect(find.text('Grilled fish'), findsNothing);
      expect(find.text('No meals today'), findsOneWidget);
    });

    testWidgets('blocks rapid duplicate save in LogMealScreen', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(428, 1000);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      final profiles = FakeProfileRepository(profiles: {'demo_user': profile});
      final meals = FakeMealsRepository();
      addTearDown(profiles.dispose);
      addTearDown(meals.dispose);

      await meals.addMeal(
        'demo_user',
        Meal(
          id: 'existing-rice',
          type: MealType.lunch,
          eatenAt: DateTime.now(),
          items: const [
            MealItem(
              foodId: 'fake_rice',
              name: 'Cooked rice',
              amount: 100,
              nutrients: Nutrients(calories: 130, proteinG: 2.7, carbsG: 28.2, fatG: 0.3),
            ),
          ],
        ),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            useFakeRepositoriesProvider.overrideWithValue(true),
            profileRepositoryProvider.overrideWithValue(profiles),
            mealRepositoryProvider.overrideWithValue(meals),
            foodsRepositoryProvider.overrideWithValue(FakeFoodsRepository()),
            apiKeyStoreProvider.overrideWithValue(emptyKeys),
          ],
          child: const SmartPlateApp(showSplashInitially: false),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Log a meal').hitTestable());
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byWidgetPredicate(
          (w) => w is TextField && w.decoration?.labelText == 'Describe your meal',
        ),
        '100 g cooked rice',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Calculate nutrition'));
      await tester.pumpAndSettle();

      final saveBtn = find.widgetWithText(FilledButton, 'Save meal');
      await tester.ensureVisible(saveBtn);
      await tester.tap(saveBtn);
      await tester.pumpAndSettle();

      expect(
        find.text('Action Blocked — Anti-Cheat & Health Control'),
        findsOneWidget,
      );
      expect(
        await tester.runAsync(
          () => meals.watchMealsForDay('demo_user', DateTime.now()).first,
        ),
        hasLength(1),
      );
    });

    testWidgets(
      'registers an unfamiliar food from LogMealScreen and calculates immediately',
      (tester) async {
        final profiles = FakeProfileRepository(
          profiles: {'demo_user': profile},
        );
        final meals = FakeMealsRepository();
        final customFoods = FakeCustomFoodsRepository();
        addTearDown(profiles.dispose);
        addTearDown(meals.dispose);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              useFakeRepositoriesProvider.overrideWithValue(true),
              profileRepositoryProvider.overrideWithValue(profiles),
              mealRepositoryProvider.overrideWithValue(meals),
              customFoodsRepositoryProvider.overrideWithValue(customFoods),
              apiKeyStoreProvider.overrideWithValue(emptyKeys),
            ],
            child: const SmartPlateApp(showSplashInitially: false),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Log a meal').hitTestable());
        await tester.pumpAndSettle();

        await tester.enterText(
          find.byWidgetPredicate(
            (w) =>
                w is TextField &&
                w.decoration?.labelText == 'Describe your meal',
          ),
          '100 g sushi',
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.widgetWithText(FilledButton, 'Calculate nutrition'),
        );
        await tester.pumpAndSettle();

        final registerBtn = find.textContaining('Register "sushi"');
        expect(registerBtn, findsOneWidget);
        await tester.ensureVisible(registerBtn);
        await tester.tap(registerBtn);
        await tester.pumpAndSettle();

        await tester.enterText(
          find.byWidgetPredicate(
            (w) => w is TextField && w.decoration?.labelText == 'kcal',
          ),
          '180',
        );
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(FilledButton, 'Save & calculate'));
        await tester.pumpAndSettle();

        final savedCustom = await customFoods.watchFoods('demo_user').first;
        expect(savedCustom, hasLength(1));
        expect(savedCustom.first.food.nameAr, 'sushi');
        expect(savedCustom.first.food.perServing.calories, 180);
        expect(find.text('180.0 kcal'), findsWidgets);
      },
    );
  });
}

class _MemoryKeyStore implements ApiKeyStore {
  String? key;

  @override
  Future<String?> read(AiProvider provider) async => key;

  @override
  Future<void> save(AiProvider provider, String value) async => key = value;

  @override
  Future<void> delete(AiProvider provider) async => key = null;
}
