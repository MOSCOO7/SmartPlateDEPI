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
import 'package:smartplate/models/user_profile.dart';

class _NoKey extends ApiKeyStore {
  @override
  Future<String?> read(AiProvider provider) async => null;
}

Finder _field(String label) => find.byWidgetPredicate(
  (w) => w is TextField && w.decoration?.labelText == label,
);

Future<void> _tap(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f.first);
  await tester.pumpAndSettle();
  await tester.tap(f.first);
  await tester.pumpAndSettle();
}

Future<void> _enter(WidgetTester tester, String label, String value) async {
  await tester.ensureVisible(_field(label));
  await tester.enterText(_field(label), value);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a saved food and a recipe can be logged by name', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(428, 1000);
    addTearDown(tester.view.reset);
    final custom = FakeCustomFoodsRepository();
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          useFakeRepositoriesProvider.overrideWithValue(true),
          customFoodsRepositoryProvider.overrideWithValue(custom),
          apiKeyStoreProvider.overrideWithValue(_NoKey()),
          profileRepositoryProvider.overrideWithValue(
            FakeProfileRepository(
              profiles: {
                'demo_user': const UserProfile(
                  id: 'demo_user',
                  displayName: 'Mona',
                  dailyCalorieTarget: 2000,
                ),
              },
            ),
          ),
        ],
        child: const SmartPlateApp(
          showSplashInitially: false,
          initialTabIndex: 3,
        ),
      ),
    );
    await tester.pumpAndSettle();

    // A food from a package label: 100 g = 60 kcal.
    await _tap(tester, find.text('My foods and recipes'));
    await _tap(tester, find.text('Add food'));
    await _enter(tester, 'Name', 'molokhia');
    await _enter(tester, 'Calories (kcal)', '60');
    await _enter(tester, 'Protein (g)', '3');
    await _tap(tester, find.widgetWithText(FilledButton, 'Save'));
    expect(find.text('molokhia'), findsOneWidget);

    // Nonsense numbers can't be saved.
    await _tap(tester, find.text('Add food'));
    await _enter(tester, 'Name', 'bad');
    await _enter(tester, 'Calories (kcal)', '5000');
    expect(
      tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, 'Save'))
          .onPressed,
      isNull,
    );
    await tester.pageBack();
    await tester.pumpAndSettle();

    // A recipe: 200 g rice (260 kcal) + 300 g molokhia (180 kcal), 2 servings.
    await _tap(tester, find.text('Add recipe'));
    await _enter(tester, 'Recipe name', 'rice with molokhia');
    await _enter(tester, 'How many servings does it make?', '2');
    for (final (food, grams) in [('Cooked rice', '200'), ('molokhia', '300')]) {
      await _tap(tester, find.text('Add ingredient'));
      await _tap(tester, find.text(food).last);
      await _tap(tester, find.widgetWithText(ChoiceChip, 'g'));
      await _enter(tester, 'Amount', grams);
      await _tap(tester, find.textContaining('Add ·'));
    }
    expect(find.text('One serving: 220 kcal, 250 g'), findsOneWidget);
    await _tap(tester, find.widgetWithText(FilledButton, 'Save'));
    expect(find.text('rice with molokhia'), findsOneWidget);
    expect(custom.saved, hasLength(2));

    // Both are now in the food list the meal screens use.
    final container = ProviderScope.containerOf(
      tester.element(find.byType(Scaffold).first),
    );
    final foods = await tester.runAsync(
      () => container.read(foodsRepositoryProvider).getFoods(),
    );
    final names = foods!.map((f) => f.nameEn).toList();
    expect(
      names,
      containsAll(['molokhia', 'rice with molokhia', 'Cooked rice']),
    );

    // And they can be logged by writing their names.
    await tester.pageBack();
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Today').last);
    for (final (text, kcal) in [
      ('300 g molokhia', '180'),
      ('1 serving rice with molokhia', '220'),
    ]) {
      await _tap(tester, find.text('Log a meal').hitTestable());
      await _enter(tester, 'Describe your meal', text);
      await tester.tap(
        find.widgetWithText(FilledButton, 'Calculate nutrition'),
      );
      await tester.pumpAndSettle();
      expect(find.text('$kcal.0 kcal'), findsWidgets, reason: text);
      await tester.pageBack();
      await tester.pumpAndSettle();
    }
  });
}
