import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../ai/food_name_translator.dart';
import '../network/network_providers.dart';
import '../repositories/custom_foods_repository.dart';
import '../services/food_lookup_service.dart';
import 'auth_providers.dart';
import 'repository_providers.dart';

final customFoodsRepositoryProvider = Provider<CustomFoodsRepository>((ref) {
  if (ref.watch(useFakeRepositoriesProvider)) {
    return FakeCustomFoodsRepository();
  }
  return FirestoreCustomFoodsRepository(ref.watch(firestoreProvider));
});

/// Null while signed out. Plugged into Mohamed's `externalFoodSearchProvider`
/// in main.dart.
final foodLookupServiceProvider = Provider<FoodLookupService?>((ref) {
  final userId = ref.watch(currentUserIdProvider).value;
  if (userId == null) return null;

  return FoodLookupService(
    userId: userId,
    customFoods: ref.watch(customFoodsRepositoryProvider),
    translator: FoodNameTranslator(ref.watch(apiClientProvider).dio),
    usda: ref.watch(usdaServiceProvider),
    openFoodFacts: ref.watch(openFoodFactsServiceProvider),
  );
});
