import '../../models/nutrients.dart';

/// One search result from USDA or Open Food Facts, in a common shape.
/// [per100] is for 100 g (or 100 ml when [unit] is "ml").
class FoodCandidate {
  const FoodCandidate({
    required this.name,
    required this.per100,
    required this.source,
    this.unit = 'g',
    this.branded = false,
  });

  final String name;
  final Nutrients per100;

  /// "usda" or "openfoodfacts".
  final String source;
  final String unit;
  final bool branded;

  /// Null if the calories or a macro is missing or impossible.
  static FoodCandidate? fromUsda(Map<String, dynamic> food) {
    final values = <int, num>{};
    for (final n in (food['foodNutrients'] as List? ?? []).whereType<Map>()) {
      final id = n['nutrientId'];
      final value = n['value'];
      if (id is int && value is num) values[id] = value;
    }
    return _build(
      name: food['description'],
      // 1008 = Energy in kcal. Some newer foods only have 2048 or 2047.
      calories: values[1008] ?? values[2048] ?? values[2047],
      protein: values[1003],
      carbs: values[1005],
      fat: values[1004],
      source: 'usda',
      unit: '${food['servingSizeUnit']}'.toLowerCase().startsWith('ml')
          ? 'ml'
          : 'g',
      branded: food['dataType'] == 'Branded',
    );
  }

  /// Null if the calories or a macro is missing or impossible.
  static FoodCandidate? fromOpenFoodFacts(Map<String, dynamic> product) {
    final n = product['nutriments'];
    if (n is! Map) return null;
    return _build(
      name: '${product['product_name'] ?? ''}, ${product['brands'] ?? ''}',
      calories: n['energy-kcal_100g'],
      protein: n['proteins_100g'],
      carbs: n['carbohydrates_100g'],
      fat: n['fat_100g'],
      source: 'openfoodfacts',
      unit:
          RegExp(
            r'\d\s*(ml|cl|l)\b',
            caseSensitive: false,
          ).hasMatch('${product['serving_size'] ?? ''}')
          ? 'ml'
          : 'g',
      branded: true,
    );
  }

  static FoodCandidate? _build({
    required Object? name,
    required Object? calories,
    required Object? protein,
    required Object? carbs,
    required Object? fat,
    required String source,
    required String unit,
    required bool branded,
  }) {
    if (name is! String ||
        calories is! num ||
        protein is! num ||
        carbs is! num ||
        fat is! num) {
      return null;
    }
    // 100 g of pure fat is about 900 kcal, so more than that is a data error.
    if (calories < 0 || calories > 910) return null;
    if ([protein, carbs, fat].any((v) => v < 0 || v > 100)) return null;
    return FoodCandidate(
      name: name,
      per100: Nutrients(
        calories: calories.toDouble(),
        proteinG: protein.toDouble(),
        carbsG: carbs.toDouble(),
        fatG: fat.toDouble(),
      ),
      source: source,
      unit: unit,
      branded: branded,
    );
  }
}

/// Picks the result that really is [wanted], or null if none is.
///
/// The first search result is often a different food: "Salmon, cooked" gives
/// "Salmon nuggets" first. A wrong match would be saved, so when in doubt this
/// returns null.
FoodCandidate? pickBestMatch(
  String wanted,
  Iterable<FoodCandidate> candidates, {
  bool packaged = false,
}) {
  final comma = wanted.indexOf(',');
  final nameWords = _words(comma < 0 ? wanted : wanted.substring(0, comma));
  final detailWords = comma < 0
      ? <String>{}
      : _words(wanted.substring(comma + 1));
  if (nameWords.isEmpty) return null;

  FoodCandidate? best;
  var bestScore = 1 << 30;
  for (final c in candidates) {
    final words = _words(c.name);
    if (!words.containsAll(nameWords)) continue;

    // Ordinary foods: one comma-separated part must be exactly the name.
    // "Fish, salmon, pink" is salmon. "Salmon nuggets" is not.
    if (!packaged) {
      final parts = c.name.split(',').map(_words);
      if (!parts.any(
        (p) =>
            p.containsAll(nameWords) &&
            p.difference(nameWords).difference(detailWords).isEmpty,
      )) {
        continue;
      }
    }

    // Lower is better: few extra words, no missing details.
    final score =
        words.difference(nameWords).difference(detailWords).length +
        detailWords.difference(words).length * 3 +
        (!packaged && c.branded ? 2 : 0);
    if (score < bestScore) {
      best = c;
      bestScore = score;
    }
  }
  return best;
}

/// Lowercase words in singular form, without notes that don't change the food.
Set<String> _words(String s) => s
    .toLowerCase()
    .replaceAll(RegExp(r'no added fat|with(out)? salt|\bnfs\b|\bfruit\b'), ' ')
    .split(RegExp(r'[^\p{L}\p{N}]+', unicode: true))
    .where((w) => w.isNotEmpty)
    .map(_singular)
    .toSet();

String _singular(String w) {
  if (w.length < 4 || w.endsWith('ss')) return w;
  if (w.endsWith('ies')) return '${w.substring(0, w.length - 3)}y';
  if (w.endsWith('ie')) return '${w.substring(0, w.length - 2)}y';
  if (RegExp(r'(o|ch|sh|x|ss)es$').hasMatch(w)) {
    return w.substring(0, w.length - 2);
  }
  return w.endsWith('s') ? w.substring(0, w.length - 1) : w;
}
