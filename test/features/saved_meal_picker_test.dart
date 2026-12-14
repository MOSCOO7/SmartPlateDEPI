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
import 'package:smartplate/models/food.dart';
import 'package:smartplate/models/meal.dart';
import 'package:smartplate/models/nutrients.dart';
import 'package:smartplate/models/user_profile.dart';

class _NoKey extends ApiKeyStore {
  @override
  Future<String?> read(AiProvider provider) async => null;
}

Future<void> _tap(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f.first);
  await tester.pumpAndSettle();
  await tester.tap(f.first);
  await tester.pumpAndSettle();
}

Future<FakeMealsRepository> _openLogScreen(WidgetTester tester) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(428, 1400);
  addTearDown(tester.view.reset);

  final profiles = FakeProfileRepository(
    profiles: {
      'demo_user': const UserProfile(
        id: 'demo_user',
        displayName: 'Mona',
        dailyCalorieTarget: 2000,
      ),
    },
  );
  final meals = FakeMealsRepository();
  final custom = FakeCustomFoodsRepository();
  addTearDown(profiles.dispose);
  addTearDown(meals.dispose);

  final now = DateTime.now();
  // The same meal on two days must be listed once.
  for (final daysAgo in [1, 2]) {
    await meals.addMeal(
      'demo_user',
      Meal(
        id: 'old-$daysAgo',
        type: MealType.dinner,
        eatenAt: DateTime(now.year, now.month, now.day - daysAgo, 12),
        items: const [
          MealItem(
            name: 'Grilled fish',
            amount: 200,
            nutrients: Nutrients(calories: 320),
          ),
          MealItem(
            name: 'Salad',
            amount: 100,
            nutrients: Nutrients(calories: 30),
          ),
        ],
      ),
    );
  }
  await custom.saveFood(
    'demo_user',
    const Food(
      id: 'user_molokhia',
      nameEn: 'molokhia',
      nameAr: 'molokhia',
      servingSize: 100,
      servingUnit: 'g',
      perServing: Nutrients(calories: 60),
    ),
    source: FoodSource.user,
    sourceName: 'molokhia',
  );

  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        useFakeRepositoriesProvider.overrideWithValue(true),
        profileRepositoryProvider.overrideWithValue(profiles),
        mealRepositoryProvider.overrideWithValue(meals),
        customFoodsRepositoryProvider.overrideWithValue(custom),
        apiKeyStoreProvider.overrideWithValue(_NoKey()),
      ],
      child: const SmartPlateApp(showSplashInitially: false),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text('Log a meal').hitTestable());
  await tester.pumpAndSettle();
  return meals;
}

Future<List<Meal>> _today(WidgetTester tester, FakeMealsRepository meals) async =>
    (await tester.runAsync(
      () => meals.watchMealsForDay('demo_user', DateTime.now()).first,
    ))!;

final _choose = find.text('Choose from saved meals and library');
final _saveMeal = find.widgetWithText(FilledButton, 'Save meal');

void main() {
  testWidgets('logs a recent meal again without typing', (tester) async {
    final meals = await _openLogScreen(tester);

    await _tap(tester, _choose);
    expect(find.text('Grilled fish, Salad'), findsOneWidget);
    await _tap(tester, find.text('Grilled fish, Salad'));
    expect(find.text('350.0 kcal'), findsOneWidget);

    await _tap(tester, _saveMeal);
    final today = await _today(tester, meals);
    expect(today, hasLength(1));
    expect(today.single.totals.calories, 350);
    expect(today.single.type, MealType.lunch);
  });

  testWidgets('adds saved and library foods, and removes one', (tester) async {
    final meals = await _openLogScreen(tester);

    await _tap(tester, _choose);
    expect(find.text('My foods and recipes').hitTestable(), findsOneWidget);
    expect(find.text('Food library'), findsOneWidget);
    await _tap(tester, find.text('molokhia'));
    await _tap(tester, find.textContaining('Add ·'));

    await _tap(tester, _choose);
    await tester.enterText(find.byType(TextField).last, 'rice');
    await tester.pumpAndSettle();
    expect(find.text('Recent meals'), findsNothing);
    await _tap(tester, find.text('Cooked rice'));
    await _tap(tester, find.textContaining('Add ·'));
    expect(find.byTooltip('Remove'), findsNWidgets(2));

    await _tap(tester, find.byTooltip('Remove').last);
    await _tap(tester, _saveMeal);
    final today = await _today(tester, meals);
    expect(today.single.items.single.name, 'molokhia');
  });

  testWidgets('typed text is added to the chosen foods, never dropped', (
    tester,
  ) async {
    final meals = await _openLogScreen(tester);

    await _tap(tester, _choose);
    await _tap(tester, find.text('molokhia'));
    await _tap(tester, find.textContaining('Add ·'));
    await tester.enterText(find.byType(TextField).first, '100 g cooked rice');
    await tester.pumpAndSettle();
    expect(tester.widget<FilledButton>(_saveMeal).onPressed, isNull);

    await _tap(
      tester,
      find.widgetWithText(FilledButton, 'Calculate nutrition'),
    );
    await _tap(tester, _saveMeal);
    final today = await _today(tester, meals);
    expect(today.single.items.map((i) => i.name), ['molokhia', 'Cooked rice']);
  });
}
