import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../ai/ai_provider.dart';
import '../ai/gemini_meal_parser.dart';
import '../ai/meal_parser.dart';
import 'api_key_controller.dart';
import 'network/network_providers.dart';
import 'providers/data_providers.dart';

export 'providers/data_providers.dart' show foodsProvider;

final mealParserProvider = FutureProvider<MealParser>((ref) async {
  final foodsFuture = ref.watch(foodsProvider.future);
  final store = ref.watch(apiKeyStoreProvider);
  final apiClient = ref.watch(apiClientProvider);

  final foods = await foodsFuture;

  return MealParser(
    foods: foods,
    readApiKey: () => store.read(AiProvider.gemini),
    gemini: GeminiMealParser(dio: apiClient.dio),
  );
});
