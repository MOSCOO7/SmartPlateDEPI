import 'package:cloud_firestore/cloud_firestore.dart';

import '../../models/food.dart';

abstract class FoodsRepository {
  Future<List<Food>> getFoods();

  Stream<List<Food>> watchFoods();

  Future<Food?> getFood(String foodId);

  Future<List<Food>> searchFoods(String query) async {
    final foods = await getFoods();
    return foods.where((food) => food.matches(query)).toList();
  }
}

class FirestoreFoodsRepository extends FoodsRepository {
  FirestoreFoodsRepository(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _foods =>
      _db.collection('foods');

  @override
  Future<List<Food>> getFoods() async {
    final snapshot = await _foods.get();
    return snapshot.docs.map(Food.fromFirestore).toList();
  }

  @override
  Stream<List<Food>> watchFoods() {
    return _foods.snapshots().map(
      (snapshot) => snapshot.docs.map(Food.fromFirestore).toList(),
    );
  }

  @override
  Future<Food?> getFood(String foodId) async {
    final doc = await _foods.doc(foodId).get();
    return doc.exists ? Food.fromFirestore(doc) : null;
  }
}
