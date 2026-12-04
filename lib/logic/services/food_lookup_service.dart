import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../ai/food_name_translator.dart';
import '../../ai/text_normalize.dart';
import '../../models/food.dart';
import '../network/api_exceptions.dart';
import '../network/services/open_food_facts_service.dart';
import '../network/services/usda_service.dart';
import '../repositories/custom_foods_repository.dart';
import 'food_matcher.dart';

/// Finds a food that isn't in the shared `foods` collection:
/// saved foods → Gemini (English name) → USDA / Open Food Facts → save.
class FoodLookupService {
  FoodLookupService({
    required this.userId,
    required this.customFoods,
    required this.translator,
    required this.usda,
    required this.openFoodFacts,
  });

  final String userId;
  final CustomFoodsRepository customFoods;
  final FoodNameTranslator translator;
  final UsdaService usda;
  final OpenFoodFactsService openFoodFacts;

  /// Matches Mohamed's `ExternalFoodSearch`: a list with the food, or an empty
  /// list if it wasn't found. Throws [ApiException] if a service failed.
  Future<List<Food>> search(String query) async {
    final text = query.trim();
    if (text.length > 80 || !RegExp(r'\p{L}', unicode: true).hasMatch(text)) {
      return const [];
    }
    final id = _idFor(text);

    // 1. Found before? Then no AI call is needed.
    final saved = await _readSaved(id);
    if (saved != null) return [saved];

    // 2. Ask Gemini for the standard English name.
    final standard = await _standardName(text);
    if (standard == null) return const [];

    // 3. Get the nutrition values from a real food database.
    final match = await _findNutrition(standard);
    if (match == null) return const [];

    // 4. Save it under the words the user typed, so the same words find it.
    final food = Food(
      id: id,
      nameEn: hasArabic(text) ? standard.name : text,
      nameAr: text,
      servingSize: 100,
      servingUnit: match.unit,
      perServing: match.per100,
    );
    _save(food, match);
    return [food];
  }

  Future<Food?> _readSaved(String id) async {
    try {
      return await customFoods.getFood(userId, id);
    } on Exception catch (e) {
      // e.g. offline and not cached. Carry on with a normal lookup.
      debugPrint('Could not read custom food: $e');
      return null;
    }
  }

  Future<StandardFoodName?> _standardName(String text) async {
    try {
      return await translator.translate(text);
    } on ApiException catch (e) {
      // Without an AI key, English names can still be searched as typed.
      if (e.type == ApiErrorType.missingAiKey && !hasArabic(text)) {
        return StandardFoodName(text);
      }
      rethrow;
    }
  }

  Future<FoodCandidate?> _findNutrition(StandardFoodName food) async {
    if (!food.packaged) return _searchUsda(food);

    // Packaged products: Open Food Facts first, then USDA's branded foods.
    ApiException? error;
    for (final source in [_searchOpenFoodFacts, _searchUsda]) {
      try {
        final match = await source(food);
        if (match != null) return match;
      } on ApiException catch (e) {
        error ??= e;
      }
    }
    if (error != null) throw error; // "Try again", not "doesn't exist".
    return null;
  }

  Future<FoodCandidate?> _searchUsda(StandardFoodName food) async {
    final results = await usda.searchFoods(food.name, pageSize: 25);
    return pickBestMatch(
      food.name,
      results.map(FoodCandidate.fromUsda).nonNulls,
      packaged: food.packaged,
    );
  }

  Future<FoodCandidate?> _searchOpenFoodFacts(StandardFoodName food) async {
    final results = await openFoodFacts.searchFoods(food.name, pageSize: 25);
    return pickBestMatch(
      food.name,
      results.map(FoodCandidate.fromOpenFoodFacts).nonNulls,
      packaged: food.packaged,
    );
  }

  /// Not awaited: Firestore only finishes a write once the server confirms it,
  /// and the user shouldn't wait for that.
  void _save(Food food, FoodCandidate match) {
    unawaited(
      customFoods
          .saveFood(userId, food, source: match.source, sourceName: match.name)
          .catchError((Object e) => debugPrint('Custom food not saved: $e')),
    );
  }

  /// Same text → same ID, ignoring case, spaces and أ/ا, ة/ه, ى/ي.
  /// "/" isn't allowed in Firestore IDs.
  static String _idFor(String text) =>
      normalizeArabic(text.toLowerCase())
          .replaceAll(RegExp(r'\s+'), ' ')
          .replaceAll('/', '_');
}
