import 'package:cloud_firestore/cloud_firestore.dart';

import '../../models/meal.dart';

abstract class MealsRepository {
  Stream<List<Meal>> watchMealsForDay(String userId, DateTime day);

  Stream<List<Meal>> watchMealsForRange(
    String userId,
    DateTime start,
    DateTime end,
  );

  Future<void> addMeal(String userId, Meal meal);

  Future<void> deleteMeal(String userId, String mealId);
}

class FirestoreMealsRepository implements MealsRepository {
  FirestoreMealsRepository(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> _meals(String userId) =>
      _db.collection('users').doc(userId).collection('meals');

  List<Meal> _decode(QuerySnapshot<Map<String, dynamic>> snapshot) {
    return snapshot.docs.map(Meal.fromFirestore).toList()
      ..sort((a, b) => a.eatenAt.compareTo(b.eatenAt));
  }

  @override
  Stream<List<Meal>> watchMealsForDay(String userId, DateTime day) {
    return _meals(userId)
        .where('date', isEqualTo: dateKey(day.toLocal()))
        .snapshots()
        .map(_decode);
  }

  @override
  Stream<List<Meal>> watchMealsForRange(
    String userId,
    DateTime start,
    DateTime end,
  ) {
    final first = dateKey(start.toLocal());
    final last = dateKey(end.toLocal());

    if (first.compareTo(last) > 0) {
      throw ArgumentError('Start date must not be after end date.');
    }

    return _meals(userId)
        .where('date', isGreaterThanOrEqualTo: first)
        .where('date', isLessThanOrEqualTo: last)
        .snapshots()
        .map(_decode);
  }

  @override
  Future<void> addMeal(String userId, Meal meal) {
    final collection = _meals(userId);
    final doc = meal.id.isEmpty ? collection.doc() : collection.doc(meal.id);

    return doc.set(meal.toFirestore());
  }

  @override
  Future<void> deleteMeal(String userId, String mealId) {
    return _meals(userId).doc(mealId).delete();
  }
}
