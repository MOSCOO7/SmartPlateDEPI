import 'package:cloud_firestore/cloud_firestore.dart';

import '../../models/food.dart';

/// Foods saved for one user, in `users/{userId}/customFoods/{foodId}`.
abstract class CustomFoodsRepository {
  Future<Food?> getFood(String userId, String foodId);

  /// [source] and [sourceName] record where the numbers came from,
  /// e.g. "usda" and "Avocado, raw".
  Future<void> saveFood(
    String userId,
    Food food, {
    required String source,
    required String sourceName,
  });
}

class FirestoreCustomFoodsRepository implements CustomFoodsRepository {
  FirestoreCustomFoodsRepository(this._db);

  final FirebaseFirestore _db;

  DocumentReference<Map<String, dynamic>> _doc(String userId, String foodId) =>
      _db.collection('users').doc(userId).collection('customFoods').doc(foodId);

  @override
  Future<Food?> getFood(String userId, String foodId) async {
    final doc = await _doc(userId, foodId).get();
    return doc.exists ? Food.fromFirestore(doc) : null;
  }

  @override
  Future<void> saveFood(
    String userId,
    Food food, {
    required String source,
    required String sourceName,
  }) => _doc(userId, food.id).set({
    ...food.toMap(),
    'source': source,
    'sourceName': sourceName,
    'createdAt': FieldValue.serverTimestamp(),
  });
}

/// In-memory version for tests and fake mode.
class FakeCustomFoodsRepository implements CustomFoodsRepository {
  final Map<(String, String), Food> saved = {};

  @override
  Future<Food?> getFood(String userId, String foodId) async =>
      saved[(userId, foodId)];

  @override
  Future<void> saveFood(
    String userId,
    Food food, {
    required String source,
    required String sourceName,
  }) async => saved[(userId, food.id)] = food;
}
