import 'dart:async';

import '../../models/food.dart';
import '../../models/meal.dart';
import '../../models/nutrients.dart';
import '../../models/user_profile.dart';
import 'foods_repository.dart';
import 'meals_repository.dart';
import 'profile_repository.dart';

Stream<T> _watchUserChanges<T>(
  Stream<String> changes,
  String userId,
  T Function() read,
) async* {
  final updates = StreamController<T>();
  final subscription = changes
      .where((id) => id == userId)
      .map((_) => read())
      .listen(updates.add, onError: updates.addError, onDone: updates.close);
  try {
    yield read();
    yield* updates.stream;
  } finally {
    await subscription.cancel();
    if (!updates.isClosed) unawaited(updates.close());
  }
}

class FakeProfileRepository implements ProfileRepository {
  FakeProfileRepository({Map<String, UserProfile>? profiles})
    : _profiles = Map.of(profiles ?? {});

  final Map<String, UserProfile> _profiles;
  final _changes = StreamController<String>.broadcast();

  @override
  Future<UserProfile?> getProfile(String userId) async {
    return _profiles[userId];
  }

  @override
  Stream<UserProfile?> watchProfile(String userId) {
    return _watchUserChanges(_changes.stream, userId, () => _profiles[userId]);
  }

  @override
  Future<void> saveProfile(
    UserProfile profile, {
    bool clearTargetWeight = false,
  }) async {
    final existing = _profiles[profile.id];
    _profiles[profile.id] = UserProfile(
      id: profile.id,
      displayName: profile.displayName ?? existing?.displayName,
      email: profile.email ?? existing?.email,
      photoUrl: profile.photoUrl ?? existing?.photoUrl,
      sex: profile.sex ?? existing?.sex,
      birthDate: profile.birthDate ?? existing?.birthDate,
      ageYears: profile.ageYears ?? existing?.ageYears,
      heightCm: profile.heightCm ?? existing?.heightCm,
      weightKg: profile.weightKg ?? existing?.weightKg,
      targetWeightKg: clearTargetWeight
          ? null
          : profile.targetWeightKg ?? existing?.targetWeightKg,
      activityLevel: profile.activityLevel ?? existing?.activityLevel,
      goal: profile.goal ?? existing?.goal,
      dailyCalorieTarget:
          profile.dailyCalorieTarget ?? existing?.dailyCalorieTarget,
      restrictions: List.unmodifiable(profile.restrictions),
    );
    _changes.add(profile.id);
  }

  void dispose() {
    unawaited(_changes.close());
  }
}

class FakeFoodsRepository extends FoodsRepository {
  FakeFoodsRepository({List<Food>? foods})
    : _foods = List.of(foods ?? sampleFoods);

  final List<Food> _foods;

  static const sampleFoods = [
    Food(
      id: 'fake_rice',
      nameEn: 'Cooked rice',
      nameAr: 'أرز مطبوخ',
      servingSize: 100,
      servingUnit: 'g',
      perServing: Nutrients(
        calories: 130,
        proteinG: 2.7,
        carbsG: 28.2,
        fatG: 0.3,
      ),
      portions: [Portion(nameAr: 'كوب', nameEn: 'cup', size: 158)],
    ),
    Food(
      id: 'fake_chicken',
      nameEn: 'Chicken breast',
      nameAr: 'صدر دجاج',
      servingSize: 100,
      servingUnit: 'g',
      perServing: Nutrients(calories: 165, proteinG: 31, fatG: 3.6),
    ),
    Food(
      id: 'fake_milk',
      nameEn: 'Milk',
      nameAr: 'حليب',
      servingSize: 100,
      servingUnit: 'ml',
      perServing: Nutrients(
        calories: 61,
        proteinG: 3.2,
        carbsG: 4.8,
        fatG: 3.3,
      ),
      portions: [Portion(nameAr: 'كوب', nameEn: 'cup', size: 250)],
    ),
  ];

  @override
  Future<List<Food>> getFoods() async {
    return List.unmodifiable(_foods);
  }

  @override
  Stream<List<Food>> watchFoods() {
    return Stream.value(List.unmodifiable(_foods));
  }

  @override
  Future<Food?> getFood(String foodId) async {
    for (final food in _foods) {
      if (food.id == foodId) return food;
    }
    return null;
  }
}

class FakeMealsRepository implements MealsRepository {
  final Map<String, List<Meal>> _meals = {};
  final _changes = StreamController<String>.broadcast();

  int _nextId = 0;

  List<Meal> _forRange(String userId, DateTime start, DateTime end) {
    final first = dateKey(start.toLocal());
    final last = dateKey(end.toLocal());

    if (first.compareTo(last) > 0) {
      throw ArgumentError('Invalid date range.');
    }

    return (_meals[userId] ?? const <Meal>[])
        .where(
          (meal) =>
              meal.date.compareTo(first) >= 0 && meal.date.compareTo(last) <= 0,
        )
        .toList()
      ..sort((a, b) => a.eatenAt.compareTo(b.eatenAt));
  }

  @override
  Stream<List<Meal>> watchMealsForDay(String userId, DateTime day) {
    return watchMealsForRange(userId, day, day);
  }

  @override
  Stream<List<Meal>> watchMealsForRange(
    String userId,
    DateTime start,
    DateTime end,
  ) {
    return _watchUserChanges(
      _changes.stream,
      userId,
      () => _forRange(userId, start, end),
    );
  }

  @override
  Future<void> addMeal(String userId, Meal meal) async {
    final meals = _meals.putIfAbsent(userId, () => []);

    final saved = Meal(
      id: meal.id.isEmpty ? 'fake_meal_${++_nextId}' : meal.id,
      type: meal.type,
      eatenAt: meal.eatenAt,
      items: List.unmodifiable(meal.items),
      source: meal.source,
      photoUrl: meal.photoUrl,
    );

    meals.removeWhere((existing) => existing.id == saved.id);
    meals.add(saved);

    _changes.add(userId);
  }

  @override
  Future<void> deleteMeal(String userId, String mealId) async {
    _meals[userId]?.removeWhere((meal) => meal.id == mealId);
    _changes.add(userId);
  }

  void dispose() {
    unawaited(_changes.close());
  }
}
