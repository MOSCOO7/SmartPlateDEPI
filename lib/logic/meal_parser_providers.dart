import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../ai/ai_provider.dart';
import '../ai/meal_parser.dart';
import '../models/food.dart';
import 'api_key_controller.dart';

/// The shared foods list (foods collection). Cached offline by Firestore.
final foodsProvider = StreamProvider<List<Food>>(
  (ref) => FirebaseFirestore.instance
      .collection('foods')
      .snapshots()
      .map((snap) => snap.docs.map(Food.fromFirestore).toList()),
);

/// Usage:
///   final parser = await ref.read(mealParserProvider.future);
///   final result = await parser.parse('طبق كشري صغير وكوباية شاي بسكر');
///   switch (result) {
///     case MealParsed(:final items): ...
///     case MealParseError e: show e.messageAr() / e.messageEn()
///   }
final mealParserProvider = FutureProvider<MealParser>((ref) async {
  final foods = await ref.watch(foodsProvider.future);
  final store = ref.read(apiKeyStoreProvider);
  return MealParser(
    foods: foods,
    readApiKey: () => store.read(AiProvider.gemini),
  );
});
