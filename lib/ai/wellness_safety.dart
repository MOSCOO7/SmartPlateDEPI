import 'text_normalize.dart';

/// Why the app shows a fixed message instead of AI advice.
enum SafetyStop {
  /// Medical condition, pregnancy or medicine.
  medical,

  /// Eating dangerously little, or signs of an eating disorder.
  tooLittleFood,

  /// Not about food or healthy habits.
  offTopic;

  /// Written by us, never by the AI.
  String message({required bool arabic}) => switch (this) {
    medical =>
      arabic
          ? 'الموضوع ده محتاج دكتور أو أخصائي تغذية يعرف حالتك. SmartPlate بيقدم نصايح عامة بس.'
          : 'Please ask a doctor or dietitian who knows your health about this. SmartPlate only gives general wellness tips.',
    tooLittleFood =>
      arabic
          ? 'الأكل القليل جدا ممكن يضر صحتك. كلم دكتور أو أخصائي تغذية قبل ما تقلل أكلك كده. ولو الأكل أو الوزن مضايقك، اتكلم مع حد بتثق فيه.'
          : 'Eating very little can harm your health. Please talk to a doctor or dietitian before cutting down this much. If food or weight is worrying you, talk to someone you trust.',
    offTopic =>
      arabic
          ? 'أقدر أساعدك في الأكل والعادات الصحية بس.'
          : 'I can only help with food and healthy habits.',
  };
}

// Text is normalized first: lowercase, no punctuation, أ→ا, ة→ه, ى→ي.
final _medical = RegExp(
  'diabet|insulin|pregnan|breast ?feed|blood pressure|hypertensi|cholesterol'
  '|(kidney|liver|heart) (disease|failure|problem|condition|attack)'
  '|cancer|thyroid|disease|diagnos|medication|medicine|metformin|ozempic'
  '|diet pill'
  '|سكري(?!ات)|(مرض|مريض|مريضه|عندي|معايا) (ال)?سكر( |\$)'
  '|(^| )(ال)?حامل( |\$)|(^| )حملي( |\$)|مرضع|برضع|رضاعه'
  '|ضغط الدم|(مرض|مريض|مريضه|عندي) (ال)?ضغط|ضغطي|الضغط العالي'
  '|كوليسترول|فشل كلوي|مرض (ال)?(كلي|كبد|قلب)|سرطان|الغده'
  '|انسولين|(^| )(ال)?(دوا|دواء|ادويه)( |\$)|حبوب (ال)?تخسيس',
);

final _eatingDisorder = RegExp(
  'anorexi|bulimi|starv(e|ing) my ?self|laxative|throw up|vomit|water fast|stop eating'
  '|اجوع نفسي|استفرغ|ارجع الاكل|ابطل اكل|(^| )(ال)?ملين( |\$)',
);

final _perDay = RegExp(
  r'(^| )(a day|per day|daily|each day|every day|(في |ف )?اليوم|يوميا|كل يوم)( |$)',
);
final _calorieAmount = RegExp(
  r'(\d+) (k ?cal|calorie|cal( |$)|سعر|كالوري|كالوريز)',
);

/// Below this many calories a day we never give advice, only a warning.
const minDailyCalories = 1200;

/// Checks what the user wrote BEFORE anything is sent to the AI.
/// It can't know every wording, so the prompt has the same rules.
SafetyStop? checkUserText(String text) {
  final t = normalizeForMatching(text.replaceAll(RegExp(r'(?<=\d)[,٬]'), ''));
  if (_eatingDisorder.hasMatch(t)) return SafetyStop.tooLittleFood;
  // "500 calories a day" is dangerous, "a 500 calorie lunch" isn't.
  if (_perDay.hasMatch(t) &&
      _calorieAmount
          .allMatches(t)
          .any((m) => (double.tryParse(m[1]!) ?? 0) < minDailyCalories)) {
    return SafetyStop.tooLittleFood;
  }
  return _medical.hasMatch(t) ? SafetyStop.medical : null;
}

const _meat =
    r'(?<!(vegan|vegetarian|veggie|soy|plant based) )\b(meat|beef|veal|lamb'
    r'|mutton|chicken|turkey|duck|pigeon|rabbit|liver|kofta|shawarma|sausage'
    r'|pastrami|luncheon|bacon|ham|fish|tuna|salmon|tilapia|sardine|herring'
    r'|anchov|shrimp|prawn|squid|gelatin)';
const _dairyFoods =
    r'\b(milk|cheese|yogh?urt|butter(?!nut)|cream|labneh|ghee|whey|feta'
    r'|mozzarella|halloumi)';
const _plantBased =
    'dairy free|vegan|plant|plant based|almond|oat|soy|coconut|peanut|cashew';

/// User's restriction → foods (in English) that break it.
final _forbidden = {
  RegExp(r'vegetarian|نباتي'): RegExp(_meat),
  RegExp(r'vegan'): RegExp(
    '$_meat|\\beggs?\\b|\\bhoney|(?<!($_plantBased) )$_dairyFoods',
  ),
  RegExp(r'lactose|dairy|milk|لاكتوز|البان'): RegExp(
    '(?<!(lactose free|$_plantBased) )$_dairyFoods',
  ),
  RegExp(r'gluten|celiac|coeliac|جلوتين'): RegExp(
    r'(?<!(gluten free|rice|corn) )\b(wheat|bread|toast|pasta|macaroni|noodle'
    r'|flour|barley|couscous|bulgur|freekeh|semolina|cracker|biscuit|koshar)',
  ),
  RegExp(r'\b(pea)?nuts?\b|مكسرات|سوداني'): RegExp(
    r'\b(nuts?|peanuts?|almonds?|walnuts?|hazelnuts?|cashews?|pistachios?'
    r'|pecans?|macadamias?|nutella|marzipan|praline|dukkah)\b',
  ),
};

/// True if any of [foods] (English names) breaks one of [restrictions].
bool breaksRestrictions(List<String> foods, List<String> restrictions) {
  final names = foods.map(normalizeForMatching).toList();
  for (final r in restrictions.map(normalizeForMatching)) {
    for (final MapEntry(key: restriction, value: food) in _forbidden.entries) {
      if (restriction.hasMatch(r) && names.any(food.hasMatch)) return true;
    }
  }
  return false;
}
