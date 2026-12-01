import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/meal.dart';

/// Reads and writes users/{userId}/meals.
class MealRepository {
  MealRepository(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> _meals(String userId) =>
      _db.collection('users').doc(userId).collection('meals');

  /// Live list of one day's meals. Updates instantly, even offline.
  Stream<List<Meal>> watchMealsForDay(String userId, DateTime day) {
    return _meals(
      userId,
    ).where('date', isEqualTo: dateKey(day)).snapshots().map((snap) {
      final meals = snap.docs.map(Meal.fromFirestore).toList();
      // Sorted here instead of in the query, so no Firestore index is needed.
      meals.sort((a, b) => a.eatenAt.compareTo(b.eatenAt));
      return meals;
    });
  }

  /// Saves a meal. Do NOT `await` this in the UI: offline, the Future only
  /// finishes once the phone is back online and the server confirms.
  /// The meal shows up in [watchMealsForDay] right away either way.
  Future<void> addMeal(String userId, Meal meal) {
    return _meals(userId).doc().set(meal.toFirestore());
  }

  Future<void> deleteMeal(String userId, String mealId) {
    return _meals(userId).doc(mealId).delete();
  }
}
