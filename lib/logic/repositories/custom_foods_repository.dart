import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../../models/food.dart';
import '../../models/meal.dart';
import 'foods_repository.dart';

/// Where a saved food came from.
abstract final class FoodSource {
  /// Typed in by the user.
  static const user = 'user';

  /// A homemade recipe, made from other foods.
  static const recipe = 'recipe';
}

/// A food saved for one user.
class SavedFood {
  const SavedFood(
    this.food, {
    required this.source,
    this.ingredients = const [],
  });

  final Food food;

  /// [FoodSource.user], [FoodSource.recipe], or where it was found online
  /// (e.g. "usda").
  final String source;

  /// Only for recipes.
  final List<MealItem> ingredients;

  bool get isRecipe => source == FoodSource.recipe;
  bool get isUserMade => source == FoodSource.user || isRecipe;

  factory SavedFood.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return SavedFood(
      Food.fromFirestore(doc),
      source: d['source'] as String? ?? '',
      ingredients: [
        for (final i in (d['ingredients'] as List?) ?? const [])
          MealItem.fromMap(Map<String, dynamic>.from(i as Map)),
      ],
    );
  }
}

/// Foods saved for one user, in `users/{userId}/customFoods/{foodId}`.
abstract class CustomFoodsRepository {
  Future<Food?> getFood(String userId, String foodId);

  /// Sorted by name.
  Stream<List<SavedFood>> watchFoods(String userId);

  /// [source] and [sourceName] record where the numbers came from,
  /// e.g. "usda" and "Avocado, raw". Saving with an existing id replaces it.
  Future<void> saveFood(
    String userId,
    Food food, {
    required String source,
    required String sourceName,
    List<MealItem> ingredients = const [],
  });

  Future<void> deleteFood(String userId, String foodId);
}

List<SavedFood> _sorted(Iterable<SavedFood> foods) => foods.toList()
  ..sort(
    (a, b) =>
        a.food.nameEn.toLowerCase().compareTo(b.food.nameEn.toLowerCase()),
  );

class FirestoreCustomFoodsRepository implements CustomFoodsRepository {
  FirestoreCustomFoodsRepository(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> _foods(String userId) =>
      _db.collection('users').doc(userId).collection('customFoods');

  @override
  Future<Food?> getFood(String userId, String foodId) async {
    final doc = await _foods(userId).doc(foodId).get();
    return doc.exists ? Food.fromFirestore(doc) : null;
  }

  @override
  Stream<List<SavedFood>> watchFoods(String userId) =>
      _foods(userId)
          .snapshots()
          .map((s) => _sorted(s.docs.map(SavedFood.fromFirestore)));

  @override
  Future<void> saveFood(
    String userId,
    Food food, {
    required String source,
    required String sourceName,
    List<MealItem> ingredients = const [],
  }) => _foods(userId).doc(food.id).set({
    ...food.toMap(),
    'source': source,
    'sourceName': sourceName,
    if (ingredients.isNotEmpty)
      'ingredients': [for (final i in ingredients) i.toMap()],
    'createdAt': FieldValue.serverTimestamp(),
  });

  @override
  Future<void> deleteFood(String userId, String foodId) =>
      _foods(userId).doc(foodId).delete();
}

/// In-memory version for tests and fake mode.
class FakeCustomFoodsRepository implements CustomFoodsRepository {
  /// Saved foods by (userId, foodId). Tests may change it directly.
  final Map<(String, String), Food> saved = {};
  final Map<(String, String), SavedFood> _details = {};
  final _changes = StreamController<String>.broadcast();

  List<SavedFood> _list(String userId) => _sorted([
    for (final e in saved.entries)
      if (e.key.$1 == userId) _details[e.key] ?? SavedFood(e.value, source: ''),
  ]);

  @override
  Future<Food?> getFood(String userId, String foodId) async =>
      saved[(userId, foodId)];

  @override
  Stream<List<SavedFood>> watchFoods(String userId) async* {
    yield _list(userId);
    yield* _changes.stream.where((id) => id == userId).map(_list);
  }

  @override
  Future<void> saveFood(
    String userId,
    Food food, {
    required String source,
    required String sourceName,
    List<MealItem> ingredients = const [],
  }) async {
    saved[(userId, food.id)] = food;
    _details[(userId, food.id)] = SavedFood(
      food,
      source: source,
      ingredients: List.unmodifiable(ingredients),
    );
    _changes.add(userId);
  }

  @override
  Future<void> deleteFood(String userId, String foodId) async {
    saved.remove((userId, foodId));
    _details.remove((userId, foodId));
    _changes.add(userId);
  }
}

/// The shared food list plus the signed-in user's own foods, so the meal
/// parser, the search and meal logging all find them.
class CombinedFoodsRepository extends FoodsRepository {
  CombinedFoodsRepository(this._catalog, this._custom, this._userId);

  final FoodsRepository _catalog;
  final CustomFoodsRepository _custom;

  /// The shared food list on its own.
  FoodsRepository get catalog => _catalog;

  /// Null while signed out: then only the shared list is used.
  final String? _userId;

  static List<Food> _merge(List<Food> catalog, List<SavedFood> own) {
    final ids = {for (final f in own) f.food.id};
    return [
      ...catalog.where((f) => !ids.contains(f.id)),
      for (final f in own) f.food,
    ];
  }

  @override
  Future<List<Food>> getFoods() async {
    final catalog = await _catalog.getFoods();
    final userId = _userId;
    if (userId == null) return catalog;
    try {
      return _merge(catalog, await _custom.watchFoods(userId).first);
    } on Exception catch (e) {
      debugPrint('Own foods not loaded: $e');
      return catalog;
    }
  }

  @override
  Stream<List<Food>> watchFoods() {
    final userId = _userId;
    if (userId == null) return _catalog.watchFoods();

    // Emits once both lists have arrived, then on every change. A problem
    // with the user's own foods must not hide the shared list.
    late final StreamController<List<Food>> controller;
    StreamSubscription<List<Food>>? catalogSub;
    StreamSubscription<List<SavedFood>>? ownSub;
    List<Food>? catalog;
    List<SavedFood>? own;
    void emit() {
      if (catalog != null && own != null) {
        controller.add(_merge(catalog!, own!));
      }
    }

    controller = StreamController<List<Food>>(
      onListen: () {
        catalogSub = _catalog.watchFoods().listen((value) {
          catalog = value;
          emit();
        }, onError: controller.addError);
        ownSub = _custom
            .watchFoods(userId)
            .listen(
              (value) {
                own = value;
                emit();
              },
              onError: (Object e) {
                debugPrint('Own foods not loaded: $e');
                own ??= const [];
                emit();
              },
            );
      },
      onCancel: () async {
        await catalogSub?.cancel();
        await ownSub?.cancel();
      },
    );
    return controller.stream;
  }

  @override
  Future<Food?> getFood(String foodId) async {
    final food = await _catalog.getFood(foodId);
    final userId = _userId;
    if (food != null || userId == null) return food;
    return _custom.getFood(userId, foodId);
  }
}
