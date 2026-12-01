/// Units a parsed item can have. The Gemini schema uses this same list.
enum MealUnit {
  g,
  ml,
  piece,
  plate,
  bowl,
  cup,
  glass,
  loaf,
  slice,
  tablespoon,
  teaspoon,
  can,
  bag,
  bottle,

  /// No unit given: one standard serving of the food.
  serving;

  bool get isWeightOrVolume => this == g || this == ml;

  /// Anything above this is treated as a mistake.
  double get maxQuantity => isWeightOrVolume ? 3000 : 20;
}

/// "طبق كشري صغير" → small. Kept separate so the amount isn't guessed.
enum PortionSize { none, small, medium, large }

/// One food from the description: {food, quantity, unit} (+ size).
class ParsedFoodItem {
  const ParsedFoodItem({
    required this.food,
    required this.quantity,
    required this.unit,
    this.size = PortionSize.none,
    this.foodId,
  });

  /// Name in the user's language, without amount/unit/size words.
  final String food;
  final double quantity;
  final MealUnit unit;
  final PortionSize size;

  /// foods/{foodId} when the offline rules matched it to our food list.
  /// Null for Gemini results (matching them to the list is a later step).
  final String? foodId;

  Map<String, dynamic> toJson() => {
    'food': food,
    'quantity': quantity,
    'unit': unit.name,
    'size': size.name,
    if (foodId != null) 'foodId': foodId,
  };

  @override
  String toString() => 'ParsedFoodItem(${toJson()})';
}

enum ParseSource { rules, gemini }

sealed class MealParseResult {
  const MealParseResult();
}

/// Success.
final class MealParsed extends MealParseResult {
  const MealParsed(this.items, this.source);
  final List<ParsedFoodItem> items;

  /// Which parser understood it.
  final ParseSource source;
}

enum MealParseErrorKind {
  /// Nothing was typed.
  emptyInput,

  /// Text is longer than [maxMealDescriptionLength].
  inputTooLong,

  /// Gemini (or the checks on its answer) isn't sure what was eaten.
  unsure,

  /// The text doesn't describe food or drink.
  notFood,

  /// The offline rules didn't understand it and there's no AI key.
  /// Show FreeKeyHelp (lib/ai/ai_provider.dart).
  needsAiKey,

  /// The saved AI key doesn't work.
  invalidKey,
  rateLimited,
  noInternet,

  /// Gemini replied with something unusable (bad JSON, blocked, cut off...).
  aiError,
}

const maxMealDescriptionLength = 300;

final class MealParseError extends MealParseResult {
  const MealParseError(this.kind, {this.detail});
  final MealParseErrorKind kind;

  /// For [MealParseErrorKind.unsure]/[MealParseErrorKind.notFood]: Gemini's
  /// explanation in the user's language. For [MealParseErrorKind.needsAiKey]:
  /// the words the offline rules didn't understand.
  final String? detail;

  @override
  String toString() =>
      'MealParseError(${kind.name}${detail == null ? '' : ': $detail'})';
}

/// Clear messages for the UI.
extension MealParseErrorText on MealParseError {
  String messageEn() => switch (kind) {
    MealParseErrorKind.emptyInput => 'Write what you ate first.',
    MealParseErrorKind.inputTooLong =>
      'That\'s too long. Describe one meal in a short sentence.',
    MealParseErrorKind.unsure => detail ?? 'Not sure what you ate. Name each food, e.g. "1 plate koshary and 2 taameya".',
    MealParseErrorKind.notFood =>
      detail ?? 'That doesn\'t look like food. Write what you ate or drank.',
    MealParseErrorKind.needsAiKey =>
      'Couldn\'t understand this without AI'
          '${detail == null ? '' : ' ("$detail")'}. '
          'Write it more simply, e.g. "2 baladi bread loaves", '
          'or add a free AI key in Settings.',
    MealParseErrorKind.invalidKey =>
      'Your AI key doesn\'t work. Check it in Settings.',
    MealParseErrorKind.rateLimited =>
      'Free AI limit reached for now. Wait a minute and try again.',
    MealParseErrorKind.noInternet => 'No internet connection. Try again.',
    MealParseErrorKind.aiError =>
      'The AI gave an unclear answer. Try again or write it differently.',
  };

  String messageAr() => switch (kind) {
    MealParseErrorKind.emptyInput => 'اكتب أكلت إيه الأول.',
    MealParseErrorKind.inputTooLong =>
      'الكلام طويل. اكتب الوجبة في جملة قصيرة.',
    MealParseErrorKind.unsure => detail ?? 'مش متأكدين أكلت إيه. اكتب كل أكلة باسمها، مثلاً "طبق كشري و٢ طعمية".',
    MealParseErrorKind.notFood =>
      detail ?? 'ده مش شكله أكل. اكتب أكلت أو شربت إيه.',
    MealParseErrorKind.needsAiKey =>
      'مقدرناش نفهم ده من غير الذكاء الاصطناعي'
          '${detail == null ? '' : ' ("$detail")'}. '
          'اكتبها أبسط، مثلاً "رغيفين عيش بلدي"، '
          'أو ضيف مفتاح ذكاء اصطناعي مجاني من الإعدادات.',
    MealParseErrorKind.invalidKey =>
      'مفتاح الذكاء الاصطناعي مش شغال. راجعه من الإعدادات.',
    MealParseErrorKind.rateLimited =>
      'وصلت للحد المجاني دلوقتي. استنى دقيقة وجرّب تاني.',
    MealParseErrorKind.noInternet => 'مفيش إنترنت. جرّب تاني.',
    MealParseErrorKind.aiError =>
      'الذكاء الاصطناعي رد برد مش واضح. جرّب تاني أو اكتبها بطريقة تانية.',
  };
}
