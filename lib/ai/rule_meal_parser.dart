import 'dart:math';

import '../models/food.dart';
import 'meal_parse_result.dart';
import 'text_normalize.dart';

/// Offline, free parser for simple descriptions like
/// "رغيفين عيش بلدي و٣ طعمية" or "2 eggs and a cup of rice".
///
/// It only knows the foods in our `foods` collection. If ANY part of the text
/// isn't clearly understood it gives up (returns [MealParseError]) instead of
/// guessing, so the caller can fall back to Gemini.
class RuleMealParser {
  factory RuleMealParser(List<Food> foods) {
    final indexed = [for (final f in foods) _IndexedFood.from(f)];
    final words = {
      for (final f in indexed)
        for (final v in f.variants) ...v,
    };
    return RuleMealParser._(indexed, words);
  }

  RuleMealParser._(this._foods, this._foodWords);

  final List<_IndexedFood> _foods;

  /// Every word that appears in a food name.
  final Set<String> _foodWords;

  MealParseResult parse(String input) {
    final items = <ParsedFoodItem>[];
    for (final segment in _segments(input)) {
      final item = _parseSegment(segment);
      if (item == null) {
        return MealParseError(
          MealParseErrorKind.unsure,
          detail: segment.join(' '),
        );
      }
      items.add(item);
    }
    if (items.isEmpty) return const MealParseError(MealParseErrorKind.unsure);
    return MealParsed(items, ParseSource.rules);
  }

  // ---------- 1. Split into one segment per food ----------

  static final _separators = RegExp(
    r'[,،+&;؛\n]|\band\b',
    caseSensitive: false,
  );

  List<List<String>> _segments(String input) {
    final out = <List<String>>[];
    for (final part in input.split(_separators)) {
      var current = <String>[];
      void flush() {
        if (current.isNotEmpty) out.add(current);
        current = [];
      }

      for (var tok in normalizeForMatching(part).split(' ')) {
        if (tok.isEmpty) continue;
        if (tok == 'و') {
          flush();
          continue;
        }
        // "وكوبايه" = "و" + "كوبايه". But "ورق" (in "ورق عنب") is a real word,
        // so only split when the rest is a number/unit/food word.
        if (tok.length > 1 &&
            tok.startsWith('و') &&
            !_foodWords.contains(tok)) {
          final rest = tok.substring(1);
          if (_startsNewItem(rest)) {
            flush();
            tok = rest;
          }
        }
        current.add(tok);
      }
      flush();
    }
    return out;
  }

  bool _startsNewItem(String w) =>
      _parseNumber(w) != null ||
      _units.containsKey(w) ||
      _duals.containsKey(w) ||
      _eggWords.containsKey(w) ||
      _foodWords.contains(stripArticle(w));

  // ---------- 2. Read amount, unit, size and food words ----------

  ParsedFoodItem? _parseSegment(List<String> tokens) {
    double? qty;
    MealUnit? unit;
    var size = PortionSize.none;
    final words = <String>{};

    for (final t in tokens) {
      final n = _parseNumber(t);
      if (n != null) {
        qty = n;
      } else if (_duals[t] case final u?) {
        unit = u;
        qty ??= 2;
      } else if (_eggWords[t] case final count?) {
        words.add('بيض');
        unit ??= MealUnit.piece;
        qty ??= count;
      } else if (_units[t] case final u?) {
        unit = u;
      } else if (_sizes[t] case final s?) {
        size = s;
      } else if (!_fillers.contains(t)) {
        words.add(stripArticle(t));
      }
    }

    if (words.isEmpty) return null;
    final food = _match(words);
    if (food == null) return null;

    // "معلقة صغيرة" = teaspoon; spoon size words describe the spoon, not the food.
    if (unit == MealUnit.tablespoon && size == PortionSize.small) {
      unit = MealUnit.teaspoon;
    }
    if (unit == MealUnit.tablespoon || unit == MealUnit.teaspoon) {
      size = PortionSize.none;
    }
    unit ??= _defaultUnit(food);
    qty ??= 1;
    if (qty <= 0 || qty > unit.maxQuantity) return null;

    return ParsedFoodItem(
      food: tokens.any(hasArabic) ? food.nameAr : food.nameEn,
      quantity: qty,
      unit: unit,
      size: size,
      foodId: food.id,
    );
  }

  /// No unit given: "piece" for things counted one by one (eggs, bread,
  /// taameya), otherwise one standard serving.
  MealUnit _defaultUnit(Food f) =>
      f.portions.any((p) => _countablePortions.contains(p.nameEn))
      ? MealUnit.piece
      : MealUnit.serving;

  // ---------- 3. Match words to exactly one food ----------

  Food? _match(Set<String> words) {
    // a) Foods whose full name is in the text. The longest name wins.
    final full = <_IndexedFood, int>{};
    for (final f in _foods) {
      for (final v in f.variants) {
        if (words.containsAll(v)) full[f] = max(full[f] ?? 0, v.length);
      }
    }
    if (full.isNotEmpty) {
      final best = full.values.reduce(max);
      final top = [
        for (final e in full.entries)
          if (e.value == best) e.key,
      ];
      if (top.length != 1) return null; // two foods fit equally → unsure
      final covered = {
        for (final v in top.single.variants)
          if (words.containsAll(v)) ...v,
      };
      // Extra words like "بالزيت" may change the food → unsure.
      return words.difference(covered).isEmpty ? top.single.food : null;
    }

    // b) The text is part of exactly one food's name ("عيش بلدي" for "بلدي").
    final partial = [
      for (final f in _foods)
        if (f.variants.any((v) => v.containsAll(words))) f,
    ];
    return partial.length == 1 ? partial.single.food : null;
  }
}

/// A food plus its names as word sets, ready for matching.
class _IndexedFood {
  _IndexedFood(this.food, this.variants);

  factory _IndexedFood.from(Food f) {
    final variants = <Set<String>>[];
    for (final name in [f.nameAr, f.nameEn]) {
      // "Taameya (Egyptian Falafel)" → "taameya", plus "egyptian falafel".
      _addVariant(variants, name.replaceAll(RegExp(r'\(.*?\)'), ' '));
      for (final m in RegExp(r'\((.*?)\)').allMatches(name)) {
        final inner = m[1]!;
        // Skip notes like "(fried/scrambled...)" or "(8-slice)".
        if (!inner.contains('/') && inner.trim().split(' ').length >= 2) {
          _addVariant(variants, inner);
        }
      }
    }
    return _IndexedFood(f, variants);
  }

  final Food food;
  final List<Set<String>> variants;

  static void _addVariant(List<Set<String>> out, String text) {
    final words = normalizeForMatching(text)
        .split(' ')
        .where((w) => w.isNotEmpty && !_isDescriptor(w))
        .map(stripArticle)
        .toSet();
    if (words.isNotEmpty) out.add(words);
  }
}

/// Words that describe an amount, not a food (so "طبق كشري" is just "كشري").
bool _isDescriptor(String w) =>
    _parseNumber(w) != null ||
    _units.containsKey(w) ||
    _sizes.containsKey(w) ||
    _fillers.contains(w);

double? _parseNumber(String t) => double.tryParse(t) ?? _numberWords[t];

// ---------- Vocabulary (already normalized: ة→ه, أ→ا, ى→ي) ----------

const _numberWords = <String, double>{
  'واحد': 1, 'واحده': 1, //
  'اتنين': 2, 'اثنين': 2, 'اثنان': 2,
  'تلاته': 3, 'تلات': 3, 'ثلاثه': 3, 'ثلاث': 3,
  'اربعه': 4, 'اربع': 4,
  'خمسه': 5, 'خمس': 5,
  'سته': 6,
  'سبعه': 7, 'سبع': 7,
  'تمانيه': 8, 'تمنيه': 8, 'ثمانيه': 8,
  'تسعه': 9,
  'عشره': 10,
  'نص': 0.5, 'نصف': 0.5,
  'ربع': 0.25,
  'تلت': 1 / 3, 'ثلث': 1 / 3,
  'a': 1, 'an': 1, 'one': 1,
  'two': 2, 'three': 3, 'four': 4, 'five': 5, 'six': 6,
  'half': 0.5, 'quarter': 0.25,
};

const _units = <String, MealUnit>{
  'طبق': MealUnit.plate, 'اطباق': MealUnit.plate, //
  'plate': MealUnit.plate, 'plates': MealUnit.plate, 'dish': MealUnit.plate,
  'سلطانيه': MealUnit.bowl, 'زبديه': MealUnit.bowl,
  'bowl': MealUnit.bowl, 'bowls': MealUnit.bowl,
  'كوبايه': MealUnit.glass, 'كوبايات': MealUnit.glass,
  'كاس': MealUnit.glass, 'كاسات': MealUnit.glass,
  'glass': MealUnit.glass, 'glasses': MealUnit.glass,
  'كوب': MealUnit.cup, 'اكواب': MealUnit.cup,
  'فنجان': MealUnit.cup, 'فناجين': MealUnit.cup,
  'cup': MealUnit.cup, 'cups': MealUnit.cup, 'mug': MealUnit.cup,
  'رغيف': MealUnit.loaf, 'ارغفه': MealUnit.loaf,
  'loaf': MealUnit.loaf, 'loaves': MealUnit.loaf,
  'شريحه': MealUnit.slice, 'شرايح': MealUnit.slice, 'شرائح': MealUnit.slice,
  'slice': MealUnit.slice, 'slices': MealUnit.slice,
  'قطعه': MealUnit.piece, 'قطع': MealUnit.piece,
  'حته': MealUnit.piece, 'حتت': MealUnit.piece,
  'قرص': MealUnit.piece, 'اقراص': MealUnit.piece,
  'صباع': MealUnit.piece, 'صوابع': MealUnit.piece,
  'حبه': MealUnit.piece, 'حبات': MealUnit.piece,
  'piece': MealUnit.piece, 'pieces': MealUnit.piece,
  'معلقه': MealUnit.tablespoon, 'معالق': MealUnit.tablespoon,
  'tablespoon': MealUnit.tablespoon, 'tablespoons': MealUnit.tablespoon,
  'tbsp': MealUnit.tablespoon,
  'teaspoon': MealUnit.teaspoon, 'teaspoons': MealUnit.teaspoon,
  'tsp': MealUnit.teaspoon,
  'علبه': MealUnit.can, 'علب': MealUnit.can,
  'can': MealUnit.can, 'cans': MealUnit.can,
  'كيس': MealUnit.bag, 'اكياس': MealUnit.bag,
  'bag': MealUnit.bag, 'bags': MealUnit.bag, 'packet': MealUnit.bag,
  'ازازه': MealUnit.bottle, 'قزازه': MealUnit.bottle, 'زجاجه': MealUnit.bottle,
  'bottle': MealUnit.bottle, 'bottles': MealUnit.bottle,
  'جرام': MealUnit.g, 'جم': MealUnit.g, 'جرامات': MealUnit.g,
  'g': MealUnit.g, 'gm': MealUnit.g, 'gr': MealUnit.g,
  'gram': MealUnit.g, 'grams': MealUnit.g,
  'مل': MealUnit.ml, 'ملي': MealUnit.ml, 'ml': MealUnit.ml,
  'حصه': MealUnit.serving, 'serving': MealUnit.serving,
  'servings': MealUnit.serving, 'portion': MealUnit.serving,
};

/// Arabic dual forms = 2 of that unit.
const _duals = <String, MealUnit>{
  'طبقين': MealUnit.plate,
  'كوبايتين': MealUnit.glass,
  'كاسين': MealUnit.glass,
  'كوبين': MealUnit.cup,
  'فنجانين': MealUnit.cup,
  'رغيفين': MealUnit.loaf,
  'شريحتين': MealUnit.slice,
  'قطعتين': MealUnit.piece,
  'حتتين': MealUnit.piece,
  'قرصين': MealUnit.piece,
  'صباعين': MealUnit.piece,
  'حبتين': MealUnit.piece,
  'معلقتين': MealUnit.tablespoon,
  'علبتين': MealUnit.can,
  'كيسين': MealUnit.bag,
  'ازازتين': MealUnit.bottle,
};

/// "بيضه" / "بيضتين" are both the food and the count.
const _eggWords = <String, double>{'بيضه': 1, 'بيضتين': 2};

const _sizes = <String, PortionSize>{
  'صغير': PortionSize.small, 'صغيره': PortionSize.small, //
  'small': PortionSize.small,
  'وسط': PortionSize.medium, 'متوسط': PortionSize.medium,
  'متوسطه': PortionSize.medium, 'medium': PortionSize.medium,
  'كبير': PortionSize.large, 'كبيره': PortionSize.large,
  'large': PortionSize.large, 'big': PortionSize.large,
};

const _fillers = <String>{
  'من', 'of', 'the', //
  'اكلت', 'كلت', 'شربت',
  'i', 'ate', 'had', 'drank',
};

/// Portion names (from foods.json) for things counted one by one.
const _countablePortions = {'egg', 'piece', 'loaf', 'roll', 'slice', 'sheet'};
