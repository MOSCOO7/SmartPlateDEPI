import '../models/food.dart';
import 'gemini_meal_parser.dart';
import 'meal_parse_result.dart';
import 'rule_meal_parser.dart';

/// Meal description → list of {food, quantity, unit}.
///
/// 1. Offline rules first (free, works without internet or a key).
/// 2. If they don't understand it and the user has an AI key → Gemini.
/// 3. No key → [MealParseErrorKind.needsAiKey] so the UI can show FreeKeyHelp.
class MealParser {
  MealParser({
    required List<Food> foods,
    required this.readApiKey,
    GeminiMealParser? gemini,
  }) : _rules = RuleMealParser(foods),
       _gemini = gemini ?? GeminiMealParser();

  final RuleMealParser _rules;
  /// Returns the saved AI key, or null. Never log its result.
  final Future<String?> Function() readApiKey;
  final GeminiMealParser _gemini;

  Future<MealParseResult> parse(String input) async {
    final text = input.trim();
    if (text.isEmpty) {
      return const MealParseError(MealParseErrorKind.emptyInput);
    }
    if (text.length > maxMealDescriptionLength) {
      return const MealParseError(MealParseErrorKind.inputTooLong);
    }

    final offline = _rules.parse(text);
    if (offline is MealParsed) return offline;

    final key = await readApiKey();
    if (key == null) {
      return MealParseError(
        MealParseErrorKind.needsAiKey,
        detail: (offline as MealParseError).detail,
      );
    }
    return _gemini.parse(text, key);
  }
}
