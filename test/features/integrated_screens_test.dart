import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartplate/ai/ai_provider.dart';
import 'package:smartplate/ai/api_key_store.dart';
import 'package:smartplate/ai/api_key_tester.dart';
import 'package:smartplate/app/smart_plate_app.dart';
import 'package:smartplate/features/history/history_screen.dart';
import 'package:smartplate/features/log_meal/log_meal_sheet.dart';
import 'package:smartplate/features/settings/api_key_settings_card.dart';
import 'package:smartplate/features/today/today_screen.dart';
import 'package:smartplate/logic/api_key_controller.dart';
import 'package:smartplate/logic/providers.dart';
import 'package:smartplate/logic/repositories/fake_repositories.dart';
import 'package:smartplate/models/meal.dart';
import 'package:smartplate/models/nutrients.dart';
import 'package:smartplate/models/user_profile.dart';
import 'package:smartplate/ui/login_screen.dart';
import 'package:smartplate/widgets/app_nav.dart';
import 'package:smartplate/widgets/charts.dart';

const _profile = UserProfile(
  id: 'demo_user',
  displayName: 'Development User',
  email: 'profile@example.invalid',
  sex: 'male',
  ageYears: 30,
  heightCm: 180,
  weightKg: 80,
  targetWeightKg: 75,
  activityLevel: ActivityLevel.veryActive,
  goal: Goal.lose,
  dailyCalorieTarget: 2500,
  restrictions: ['vegetarian', 'household preference'],
);

class _MemoryKeyStore implements ApiKeyStore {
  String? key;

  @override
  Future<String?> read(AiProvider provider) async => key;

  @override
  Future<void> save(AiProvider provider, String value) async => key = value;

  @override
  Future<void> delete(AiProvider provider) async => key = null;
}

class _KeyTester extends ApiKeyTester {
  KeyTestResult result = KeyTestResult.works;

  @override
  Future<KeyTestResult> test(AiProvider provider, String key) async => result;
}

class _DelayedMeals extends FakeMealsRepository {
  final allowSave = Completer<void>();
  int writes = 0;

  @override
  Future<void> addMeal(String userId, Meal meal) async {
    writes++;
    await allowSave.future;
    await super.addMeal(userId, meal);
  }
}

class _TestUser extends Fake implements User {
  _TestUser(this.uid);

  @override
  final String uid;

  @override
  String get displayName => uid;
}

Future<void> _mount(
  WidgetTester tester, {
  required FakeProfileRepository profiles,
  required FakeMealsRepository meals,
  _MemoryKeyStore? keys,
  _KeyTester? keyTester,
  Stream<User?>? auth,
  Stream<List<Meal>>? today,
  int initialTab = 0,
  bool settle = true,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(428, 1000);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(profiles.dispose);
  addTearDown(meals.dispose);

  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        useFakeRepositoriesProvider.overrideWithValue(auth == null),
        profileRepositoryProvider.overrideWithValue(profiles),
        mealRepositoryProvider.overrideWithValue(meals),
        foodsRepositoryProvider.overrideWithValue(FakeFoodsRepository()),
        apiKeyStoreProvider.overrideWithValue(keys ?? _MemoryKeyStore()),
        if (keyTester != null)
          apiKeyTesterProvider.overrideWithValue(keyTester),
        if (auth != null) authStateProvider.overrideWith((ref) => auth),
        if (today != null) todayMealsProvider.overrideWith((ref) => today),
      ],
      child: SmartPlateApp(
        showSplashInitially: false,
        initialTabIndex: initialTab,
      ),
    ),
  );
  if (settle) await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder control) async {
  await tester.ensureVisible(control.first);
  await tester.tap(control.first);
  await tester.pumpAndSettle();
}

Future<void> _tab(WidgetTester tester, String label) {
  return _tap(
    tester,
    find.descendant(of: find.byType(AppBottomNav), matching: find.text(label)),
  );
}

Finder _field(String label) => find.byWidgetPredicate(
  (widget) => widget is TextField && widget.decoration?.labelText == label,
);

Finder _filled(String label) => find.widgetWithText(FilledButton, label);

Future<void> _enter(WidgetTester tester, String label, String value) async {
  final field = _field(label);
  await tester.ensureVisible(field);
  await tester.enterText(field, value);
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pumpAndSettle();
}

Future<void> _preview(WidgetTester tester, String description) async {
  await _enter(tester, 'Describe your meal', description);
  await tester.tap(_filled('Calculate nutrition'));
  await tester.pumpAndSettle(
    const Duration(milliseconds: 100),
    EnginePhase.sendSemanticsUpdate,
    const Duration(seconds: 5),
  );
}

void registerDevelopmentFlow() {
  testWidgets('development flow connects setup, meals, history and reports', (
    tester,
  ) async {
    final profiles = FakeProfileRepository();
    final meals = FakeMealsRepository();
    await _mount(tester, profiles: profiles, meals: meals);

    expect(tester.widget<FilledButton>(_filled('Continue')).onPressed, isNull);
    await _enter(tester, 'Your name', 'Integration User');
    await _enter(tester, 'Age', '17');
    await _enter(tester, 'Height (cm)', '180');
    await _enter(tester, 'Weight (kg)', '80');
    await _tap(tester, find.byType(Checkbox));
    expect(tester.widget<FilledButton>(_filled('Continue')).onPressed, isNull);

    await _enter(tester, 'Age', '30');
    await _enter(tester, 'Target weight (kg), optional', '74');
    await _tap(tester, find.text('Male'));
    await _tap(tester, _filled('Continue'));
    await _tap(tester, find.text('Moderately active'));
    await _tap(tester, _filled('Continue'));
    expect(find.text('2259 kcal'), findsOneWidget);
    expect(find.text('24.7 · Healthy range'), findsOneWidget);
    await _tap(tester, _filled('Start SmartPlate'));

    final profile = await profiles.getProfile('demo_user');
    expect(profile?.ageYears, 30);
    expect(profile?.birthDate, isNull);
    expect(profile?.dailyCalorieTarget, 2259);
    expect(profile?.targetWeightKg, 74);
    expect(find.text('No meals today'), findsOneWidget);

    await _tap(tester, find.text('Log a meal').hitTestable());
    expect(
      tester.widget<FilledButton>(_filled('Calculate nutrition')).onPressed,
      isNull,
    );
    await _preview(tester, '100 g cooked rice, 150 g chicken breast');
    expect(find.text('377.5 kcal'), findsOneWidget);
    expect(find.text('Protein 49.2 g'), findsOneWidget);
    expect(find.text('Carbs 28.2 g'), findsOneWidget);
    expect(find.text('Fat 5.7 g'), findsOneWidget);
    await _tap(tester, _filled('Save meal'));
    expect(find.text('1 meals logged').hitTestable(), findsOneWidget);

    await _tap(tester, find.text('Check before eating').hitTestable());
    await _preview(tester, '100 g cooked rice');
    expect(find.textContaining('507.5 kcal'), findsOneWidget);
    expect(find.text('Within target'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(
      await tester.runAsync(
        () => meals.watchMealsForDay('demo_user', DateTime.now()).first,
      ),
      hasLength(1),
    );

    await _tab(tester, 'History');
    final history = find.byType(HistoryScreen);
    final search = find.descendant(
      of: history,
      matching: find.byType(TextField),
    );
    await tester.enterText(search, 'missing food');
    await tester.pumpAndSettle();
    expect(find.text('No matching meals'), findsOneWidget);
    final editor = find.descendant(
      of: search,
      matching: find.byType(EditableText),
    );
    final searchFocus = tester.widget<EditableText>(editor).focusNode;
    expect(searchFocus.hasFocus, isTrue);
    await _tab(tester, 'Today');
    expect(searchFocus.hasFocus, isFalse);
    await _tab(tester, 'History');
    expect(tester.widget<TextField>(search).controller?.text, 'missing food');
    await _tap(
      tester,
      find.descendant(of: history, matching: find.byTooltip('Close')),
    );
    await _tap(tester, search);
    await tester.enterText(search, 'chicken');
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(search).controller?.text, 'chicken');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();

    final mealCard = find.descendant(
      of: history,
      matching: find.textContaining('Chicken breast'),
    );
    if (mealCard.evaluate().isEmpty) {
      await tester.scrollUntilVisible(
        mealCard,
        100,
        scrollable: find
            .descendant(of: history, matching: find.byType(Scrollable))
            .first,
      );
    }
    await _tap(tester, mealCard);
    expect(find.text('377.5 kcal').hitTestable(), findsOneWidget);
    Navigator.of(tester.element(find.text('377.5 kcal').hitTestable())).pop();
    await tester.pumpAndSettle();

    await _tab(tester, 'Reports');
    final chart = find.byType(WeeklyBarChart);
    final week = tester.widget<WeeklyBarChart>(chart).points;
    expect(week, hasLength(7));
    expect(week.where((point) => point.value == null), hasLength(6));
    await _tap(tester, find.text('Month'));
    expect(tester.widget<WeeklyBarChart>(chart).points, hasLength(30));

    await _tab(tester, 'Swaps');
    await _tap(tester, find.text('Generate suggestion'));
    expect(
      find.text('Add your Gemini API key in Settings first.'),
      findsOneWidget,
    );
    await _tab(tester, 'Reports');
    await tester.ensureVisible(find.byType(ApiKeySettingsCard));
    expect(find.text('No key saved').hitTestable(), findsOneWidget);
    await _tap(tester, find.text('Dark'));
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.dark,
    );
    await _tap(tester, find.text('العربية'));
    expect(
      Directionality.of(tester.element(find.byType(AppBottomNav))),
      TextDirection.rtl,
    );
    expect(tester.takeException(), isNull);
  });
}

void main() {
  registerDevelopmentFlow();

  testWidgets('profile editing prefills values and preserves metadata', (
    tester,
  ) async {
    final profiles = FakeProfileRepository(profiles: {'demo_user': _profile});
    await _mount(
      tester,
      profiles: profiles,
      meals: FakeMealsRepository(),
      initialTab: 3,
    );
    await _tap(tester, find.text('Edit'));
    expect(
      tester.widget<TextField>(_field('Your name')).controller?.text,
      _profile.displayName,
    );
    expect(tester.widget<TextField>(_field('Age')).controller?.text, '30');
    expect(
      tester.widget<TextField>(_field('Height (cm)')).controller?.text,
      '180.0',
    );
    expect(
      tester.widget<TextField>(_field('Weight (kg)')).controller?.text,
      '80.0',
    );
    expect(
      tester
          .widget<TextField>(_field('Target weight (kg), optional'))
          .controller
          ?.text,
      '75.0',
    );
    await _enter(tester, 'Your name', 'Temporary draft');
    await _tap(tester, find.byTooltip('Cancel'));
    expect(
      (await profiles.getProfile('demo_user'))?.displayName,
      _profile.displayName,
    );

    await _tap(tester, find.text('Edit'));
    await _enter(tester, 'Your name', 'Updated User');
    await _enter(tester, 'Target weight (kg), optional', '');
    await _tap(tester, _filled('Continue'));
    expect(find.text('Very active'), findsOneWidget);
    await _tap(tester, _filled('Continue'));
    expect(
      tester
          .widget<FilterChip>(find.widgetWithText(FilterChip, 'Vegetarian'))
          .selected,
      isTrue,
    );
    await _tap(tester, _filled('Save'));
    final saved = await profiles.getProfile('demo_user');
    expect(saved?.displayName, 'Updated User');
    expect(saved?.activityLevel, ActivityLevel.veryActive);
    expect(saved?.email, _profile.email);
    expect(saved?.restrictions, _profile.restrictions);
    expect(saved?.targetWeightKg, isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'over-target preview waits for explicit save and prevents duplicate writes',
    (tester) async {
      final profiles = FakeProfileRepository(
        profiles: {
          'demo_user': const UserProfile(
            id: 'demo_user',
            dailyCalorieTarget: 100,
          ),
        },
      );
      final meals = _DelayedMeals();
      await _mount(tester, profiles: profiles, meals: meals);
      await _tap(tester, find.text('Check before eating').hitTestable());
      await _preview(tester, '100 g cooked rice');
      expect(find.text('Over by 30 kcal'), findsOneWidget);
      expect(meals.writes, 0);

      final save = _filled('Save anyway');
      await tester.ensureVisible(save);
      await tester.tap(save);
      await tester.tap(save);
      await tester.pump();
      expect(meals.writes, 1);
      meals.allowSave.complete();
      await tester.pumpAndSettle();
      expect(
        await tester.runAsync(
          () => meals.watchMealsForDay('demo_user', DateTime.now()).first,
        ),
        hasLength(1),
      );
      expect(find.byType(LogMealScreen), findsNothing);
    },
  );

  testWidgets('key settings show outcomes and require deletion confirmation', (
    tester,
  ) async {
    final keys = _MemoryKeyStore();
    final keyTester = _KeyTester()..result = KeyTestResult.invalidKey;
    await _mount(
      tester,
      profiles: FakeProfileRepository(profiles: {'demo_user': _profile}),
      meals: FakeMealsRepository(),
      keys: keys,
      keyTester: keyTester,
      initialTab: 3,
    );
    final settings = find.byType(ApiKeySettingsCard);
    final input = find.descendant(
      of: settings,
      matching: find.byType(TextField),
    );
    expect(tester.widget<TextField>(input).obscureText, isTrue);
    await _tap(tester, _filled('Save key'));
    expect(find.text('Paste your Gemini API key first.'), findsOneWidget);
    const key = 'AIza-test-placeholder';
    await tester.ensureVisible(input);
    await tester.enterText(input, key);
    FocusManager.instance.primaryFocus?.unfocus();
    await _tap(tester, _filled('Save key'));
    expect(find.text(maskApiKey(key)), findsOneWidget);
    expect(find.text(key), findsNothing);

    await _tap(tester, find.widgetWithText(OutlinedButton, 'Test key'));
    expect(find.text(KeyTestResult.invalidKey.messageEn()), findsOneWidget);
    keyTester.result = KeyTestResult.works;
    await _tap(tester, find.widgetWithText(OutlinedButton, 'Test key'));
    expect(find.text(KeyTestResult.works.messageEn()), findsOneWidget);

    final delete = find.widgetWithText(TextButton, 'Delete key');
    await tester.ensureVisible(delete);
    await tester.tap(delete);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(AlertDialog), findsOneWidget);
    await _tap(tester, find.widgetWithText(TextButton, 'Cancel'));
    expect(keys.key, key);
    await tester.ensureVisible(delete);
    await tester.tap(delete);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await _tap(tester, _filled('Delete key'));
    expect(keys.key, isNull);
    expect(find.text('No key saved'), findsOneWidget);
  });

  testWidgets('appearance and Arabic RTL apply across navigation', (
    tester,
  ) async {
    await _mount(
      tester,
      profiles: FakeProfileRepository(profiles: {'demo_user': _profile}),
      meals: FakeMealsRepository(),
      initialTab: 3,
    );
    final app = find.byType(MaterialApp);
    await _tap(tester, find.text('Light'));
    expect(tester.widget<MaterialApp>(app).themeMode, ThemeMode.light);
    await _tap(tester, find.text('Dark'));
    expect(tester.widget<MaterialApp>(app).themeMode, ThemeMode.dark);
    final dark = tester
        .widget<MaterialApp>(app)
        .darkTheme!
        .scaffoldBackgroundColor;
    await _tap(tester, find.text('OLED'));
    expect(
      tester.widget<MaterialApp>(app).darkTheme!.scaffoldBackgroundColor,
      isNot(dark),
    );
    await _tap(tester, find.text('System'));
    expect(tester.widget<MaterialApp>(app).themeMode, ThemeMode.system);
    await _tap(tester, find.text('العربية'));
    final nav = find.byType(AppBottomNav);
    expect(Directionality.of(tester.element(nav)), TextDirection.rtl);
    expect(
      find.descendant(of: nav, matching: find.text('اليوم')),
      findsOneWidget,
    );
    await _tap(tester, find.text('English'));
    expect(Directionality.of(tester.element(nav)), TextDirection.ltr);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Today distinguishes pending data, empty data and a query error',
    (tester) async {
      final pending = StreamController<List<Meal>>.broadcast();
      addTearDown(pending.close);
      await _mount(
        tester,
        profiles: FakeProfileRepository(profiles: {'demo_user': _profile}),
        meals: FakeMealsRepository(),
        today: pending.stream,
        settle: false,
      );
      await tester.pump();
      final today = find.byType(TodayScreen);
      expect(
        find.descendant(
          of: today,
          matching: find.byType(CircularProgressIndicator),
        ),
        findsOneWidget,
      );
      pending.add(const []);
      await tester.pumpAndSettle();
      expect(find.text('No meals today'), findsOneWidget);
      pending.addError(StateError('test query failed'));
      await tester.pumpAndSettle();
      expect(find.text('Retry loading dashboard'), findsOneWidget);
    },
  );

  testWidgets(
    'auth change disposes old meal routes and isolates the next account',
    (tester) async {
      final auth = StreamController<User?>.broadcast();
      addTearDown(auth.close);
      final profiles = FakeProfileRepository(
        profiles: {
          'account-a': const UserProfile(
            id: 'account-a',
            displayName: 'First Account',
            dailyCalorieTarget: 2000,
          ),
          'account-b': const UserProfile(
            id: 'account-b',
            displayName: 'Second Account',
            dailyCalorieTarget: 1900,
          ),
        },
      );
      final meals = FakeMealsRepository();
      await meals.addMeal(
        'account-a',
        Meal(
          id: 'meal-a',
          type: MealType.lunch,
          eatenAt: DateTime.now(),
          items: const [
            MealItem(
              name: 'Private meal A',
              amount: 100,
              nutrients: Nutrients(calories: 130),
            ),
          ],
        ),
      );
      await _mount(
        tester,
        profiles: profiles,
        meals: meals,
        auth: auth.stream,
        settle: false,
      );
      auth.add(_TestUser('account-a'));
      await tester.pumpAndSettle();
      expect(find.text('Private meal A').hitTestable(), findsOneWidget);
      await _tap(tester, find.text('Log a meal').hitTestable());
      expect(find.byType(LogMealScreen), findsOneWidget);

      auth.add(null);
      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.byType(LogMealScreen), findsNothing);
      auth.add(_TestUser('account-b'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Second Account').hitTestable(),
        findsOneWidget,
      );
      expect(find.text('Private meal A'), findsNothing);
      expect(find.text('No meals today'), findsOneWidget);
    },
  );
}
