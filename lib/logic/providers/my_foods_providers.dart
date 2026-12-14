import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/meal.dart';
import '../repositories/custom_foods_repository.dart';
import '../services/meal_guard_service.dart';
import 'auth_providers.dart';
import 'data_providers.dart';
import 'food_lookup_providers.dart';

/// The signed-in user's own foods, recipes and foods found online.
final myFoodsProvider = StreamProvider<List<SavedFood>>((ref) {
  final userId = ref.watch(currentUserIdProvider).value;
  if (userId == null) return Stream.value(const []);
  return ref.watch(customFoodsRepositoryProvider).watchFoods(userId);
});

/// Different meals from the last 30 days, newest first, to log again.
final recentMealsProvider = Provider.autoDispose<List<Meal>>((ref) {
  final now = DateTime.now();
  final meals =
      ref
          .watch(
            mealsForRangeProvider((
              start: DateTime(now.year, now.month, now.day - 30),
              end: DateTime(now.year, now.month, now.day),
            )),
          )
          .value ??
      const <Meal>[];
  final seen = <String>{};
  return [
    for (final meal in meals.reversed)
      if (meal.items.isNotEmpty && seen.add(MealGuardService.signature(meal)))
        meal,
  ].take(10).toList();
});
