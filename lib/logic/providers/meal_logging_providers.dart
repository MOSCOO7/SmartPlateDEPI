import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/meal_logging_service.dart';
import 'repository_providers.dart';

final externalFoodSearchProvider = Provider<ExternalFoodSearch?>((ref) => null);

final mealLoggingServiceProvider = Provider<MealLoggingService>((ref) {
  return MealLoggingService(
    foodsRepository: ref.watch(foodsRepositoryProvider),
    mealsRepository: ref.watch(mealsRepositoryProvider),
    externalFoodSearch: ref.watch(externalFoodSearchProvider),
  );
});
