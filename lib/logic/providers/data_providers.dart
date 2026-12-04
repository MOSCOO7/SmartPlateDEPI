import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/food.dart';
import '../../models/meal.dart';
import '../../models/user_profile.dart';
import 'auth_providers.dart';
import 'repository_providers.dart';

final profileProvider = StreamProvider<UserProfile?>((ref) async* {
  final repository = ref.watch(profileRepositoryProvider);
  final userId = ref.watch(currentUserIdProvider);

  if (userId.isLoading) {
    await ref.watch(authStateProvider.future);
    return;
  }
  if (userId.hasError) {
    Error.throwWithStackTrace(userId.error!, userId.stackTrace!);
  }

  final id = userId.value;

  if (id == null) {
    yield null;
    return;
  }

  yield* repository.watchProfile(id);
});

final foodsProvider = StreamProvider<List<Food>>((ref) async* {
  final repository = ref.watch(foodsRepositoryProvider);
  final userId = ref.watch(currentUserIdProvider);

  if (userId.isLoading) {
    await ref.watch(authStateProvider.future);
    return;
  }
  if (userId.hasError) {
    Error.throwWithStackTrace(userId.error!, userId.stackTrace!);
  }

  if (userId.value == null) {
    yield const [];
    return;
  }

  yield* repository.watchFoods();
});

final foodSearchProvider = Provider.family<AsyncValue<List<Food>>, String>((
  ref,
  query,
) {
  return ref
      .watch(foodsProvider)
      .whenData((foods) => foods.where((food) => food.matches(query)).toList());
});

final dailyCalorieTargetProvider = Provider<AsyncValue<double?>>((ref) {
  return ref
      .watch(profileProvider)
      .whenData((profile) => profile?.dailyCalorieTarget);
});

final mealsForDayProvider = StreamProvider.family<List<Meal>, DateTime>((
  ref,
  day,
) async* {
  final repository = ref.watch(mealRepositoryProvider);
  final userId = ref.watch(currentUserIdProvider);

  if (userId.isLoading) {
    await ref.watch(authStateProvider.future);
    return;
  }
  if (userId.hasError) {
    Error.throwWithStackTrace(userId.error!, userId.stackTrace!);
  }

  final id = userId.value;

  if (id == null) {
    yield const [];
    return;
  }

  yield* repository.watchMealsForDay(id, day);
});

final mealsForRangeProvider =
    StreamProvider.family<List<Meal>, ({DateTime start, DateTime end})>((
      ref,
      range,
    ) async* {
      final repository = ref.watch(mealRepositoryProvider);
      final userId = ref.watch(currentUserIdProvider);

      if (userId.isLoading) {
        await ref.watch(authStateProvider.future);
        return;
      }
      if (userId.hasError) {
        Error.throwWithStackTrace(userId.error!, userId.stackTrace!);
      }

      final id = userId.value;

      if (id == null) {
        yield const [];
        return;
      }

      yield* repository.watchMealsForRange(id, range.start, range.end);
    });

final todayMealsProvider = StreamProvider<List<Meal>>((ref) async* {
  final repository = ref.watch(mealRepositoryProvider);
  final userId = ref.watch(currentUserIdProvider);

  if (userId.isLoading) {
    await ref.watch(authStateProvider.future);
    return;
  }
  if (userId.hasError) {
    Error.throwWithStackTrace(userId.error!, userId.stackTrace!);
  }

  final id = userId.value;

  if (id == null) {
    yield const [];
    return;
  }

  final now = DateTime.now();
  final midnight = DateTime(now.year, now.month, now.day + 1);
  final timer = Timer(midnight.difference(now), ref.invalidateSelf);
  ref.onDispose(timer.cancel);

  yield* repository.watchMealsForDay(id, now);
});
