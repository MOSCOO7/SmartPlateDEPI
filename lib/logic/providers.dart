import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/meal.dart';
import 'auth_service.dart';
import 'meal_repository.dart';

// Riverpod providers: the UI asks for these with ref.watch / ref.read.

final authServiceProvider = Provider<AuthService>(
  (ref) => AuthService(FirebaseAuth.instance, FirebaseFirestore.instance),
);

final mealRepositoryProvider = Provider<MealRepository>(
  (ref) => MealRepository(FirebaseFirestore.instance),
);

/// The signed-in Firebase user, or null when signed out.
final authStateProvider = StreamProvider<User?>(
  (ref) => ref.watch(authServiceProvider).authStateChanges(),
);

/// Today's meals for the signed-in user.
final todayMealsProvider = StreamProvider<List<Meal>>((ref) {
  final user = ref.watch(authStateProvider).value;
  if (user == null) return Stream.value(const []);
  return ref
      .watch(mealRepositoryProvider)
      .watchMealsForDay(user.uid, DateTime.now());
});
