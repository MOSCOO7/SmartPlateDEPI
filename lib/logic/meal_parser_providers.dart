import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../ai/ai_provider.dart';
import '../ai/gemini_meal_parser.dart';
import '../ai/meal_parser.dart';
import '../models/food.dart';
import 'api_key_controller.dart';
import 'network/network_providers.dart';

/// The shared foods list (foods collection).
/// Cached offline by Firestore.
final foodsProvider = StreamProvider<List<Food>>(
  (ref) => FirebaseFirestore.instance
      .collection('foods')
      .snapshots()
      .map((snap) => snap.docs.map(Food.fromFirestore).toList()),
);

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
