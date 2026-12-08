import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../repositories/custom_foods_repository.dart';
import 'auth_providers.dart';
import 'food_lookup_providers.dart';

/// The signed-in user's own foods, recipes and foods found online.
final myFoodsProvider = StreamProvider<List<SavedFood>>((ref) {
  final userId = ref.watch(currentUserIdProvider).value;
  if (userId == null) return Stream.value(const []);
  return ref.watch(customFoodsRepositoryProvider).watchFoods(userId);
});
