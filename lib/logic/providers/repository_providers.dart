import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/user_profile.dart';
import '../meal_repository.dart';
import '../repositories/fake_repositories.dart';
import '../repositories/foods_repository.dart';
import '../repositories/profile_repository.dart';

final useFakeRepositoriesProvider = Provider<bool>((ref) => false);

final firestoreProvider = Provider<FirebaseFirestore>(
  (ref) => FirebaseFirestore.instance,
);

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  if (ref.watch(useFakeRepositoriesProvider)) {
    final repository = FakeProfileRepository(
      profiles: {
        'demo_user': const UserProfile(
          id: 'demo_user',
          displayName: 'Demo User',
          sex: 'male',
          heightCm: 180,
          weightKg: 80,
          activityLevel: ActivityLevel.moderate,
          goal: Goal.maintain,
          dailyCalorieTarget: 2500,
        ),
      },
    );

    ref.onDispose(repository.dispose);
    return repository;
  }

  return FirestoreProfileRepository(ref.watch(firestoreProvider));
});

final foodsRepositoryProvider = Provider<FoodsRepository>((ref) {
  if (ref.watch(useFakeRepositoriesProvider)) {
    return FakeFoodsRepository();
  }

  return FirestoreFoodsRepository(ref.watch(firestoreProvider));
});

final mealRepositoryProvider = Provider<MealsRepository>((ref) {
  if (ref.watch(useFakeRepositoriesProvider)) {
    final repository = FakeMealsRepository();
    ref.onDispose(repository.dispose);
    return repository;
  }

  return MealRepository(ref.watch(firestoreProvider));
});

final mealsRepositoryProvider = mealRepositoryProvider;
