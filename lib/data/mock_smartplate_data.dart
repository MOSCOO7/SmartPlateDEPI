/// Pure-Dart placeholder data for UI layout & visual verification.
///
/// Decoupled from Firebase, Riverpod, and Dio so backend/state providers can
/// replace these structures cleanly in the wiring phase (`m08`).
class MockSmartPlateData {
  const MockSmartPlateData._();

  static const MockUserProfile profile = MockUserProfile(
    initial: 'M',
    nameEn: 'Mariam',
    nameAr: 'مريم',
    age: 27,
    heightCm: 165,
    weightKg: 70.6,
    goalWeightKg: 65,
    goalEn: 'Lose weight',
    goalAr: 'إنقاص الوزن',
    targetCalories: 1535,
    restrictionEn: 'Lactose-free',
    restrictionAr: 'خالٍ من اللاكتوز',
  );

  static const MockDailySummary todaySummary = MockDailySummary(
    consumedCalories: 1262,
    targetCalories: 1535,
    proteinConsumed: 84,
    proteinTarget: 95,
    carbsConsumed: 147,
    carbsTarget: 175,
    fatConsumed: 34,
    fatTarget: 50,
    mealsLogged: 3,
    mealsTotal: 4,
  );

  static const List<MockMealEntry> todayMeals = [
    MockMealEntry(
      slotKey: 'breakfast',
      time: '08:40',
      descriptionEn: 'Ful medames · 1 baladi loaf · fried egg',
      descriptionAr: 'فول مدمس · رغيف بلدي · بيضة مقلية',
      calories: 566,
      proteinG: 24,
      carbsG: 71,
      fatG: 21,
    ),
    MockMealEntry(
      slotKey: 'lunch',
      time: '14:15',
      descriptionEn: 'Chicken breast 150 g · Rice 1 cup · Molokhia',
      descriptionAr: 'صدور دجاج 150 جم · أرز كوب · ملوخية',
      calories: 606,
      proteinG: 60,
      carbsG: 60,
      fatG: 11,
    ),
    MockMealEntry(
      slotKey: 'dinner',
      time: '',
      descriptionEn: 'Nothing logged yet',
      descriptionAr: 'لم يُسجّل شيء بعد',
      calories: 0,
      proteinG: 0,
      carbsG: 0,
      fatG: 0,
      logged: false,
    ),
    MockMealEntry(
      slotKey: 'snack',
      time: '17:30',
      descriptionEn: 'Nescafe 3-in-1',
      descriptionAr: 'نسكافيه 3 في 1',
      calories: 90,
      proteinG: 1,
      carbsG: 16,
      fatG: 2,
    ),
  ];

  static const List<MockDayLog> historyDays = [
    MockDayLog(
      dateLabelEn: 'Today · Tue 1 Dec',
      dateLabelAr: 'اليوم · الثلاثاء 1 ديسمبر',
      totalCalories: 1262,
      meals: todayMeals,
    ),
    MockDayLog(
      dateLabelEn: 'Mon 30 Nov',
      dateLabelAr: 'الاثنين 30 نوفمبر',
      totalCalories: 1727,
      meals: [
        MockMealEntry(
          slotKey: 'breakfast',
          time: '08:10',
          descriptionEn: '3 x taameya, baladi bread',
          descriptionAr: '3 طعمية مع عيش بلدي',
          calories: 387,
          proteinG: 15,
          carbsG: 63,
          fatG: 12,
        ),
        MockMealEntry(
          slotKey: 'lunch',
          time: '13:30',
          descriptionEn: 'Koshary plate',
          descriptionAr: 'طبق كشري',
          calories: 950,
          proteinG: 38,
          carbsG: 220,
          fatG: 18,
        ),
        MockMealEntry(
          slotKey: 'snack',
          time: '17:00',
          descriptionEn: 'Low-fat laban, 1 glass',
          descriptionAr: 'لبن قليل الدسم، كوب',
          calories: 150,
          proteinG: 9,
          carbsG: 12,
          fatG: 4,
        ),
        MockMealEntry(
          slotKey: 'dinner',
          time: '20:45',
          descriptionEn: 'Stuffed vine leaves, 150 g',
          descriptionAr: 'ورق عنب محشي، 150 جم',
          calories: 240,
          proteinG: 8,
          carbsG: 38,
          fatG: 6,
        ),
      ],
    ),
  ];

  static const MockWeeklyOverview weeklyOverview = MockWeeklyOverview(
    averageCalories: 1491,
    targetCalories: 1535,
    underTarget: 44,
    daysOnTrack: 5,
    totalDays: 7,
    points: [
      MockChartPoint(labelEn: 'Wed', labelAr: 'الأربعاء', calories: 1640),
      MockChartPoint(labelEn: 'Thu', labelAr: 'الخميس', calories: 1490),
      MockChartPoint(labelEn: 'Fri', labelAr: 'الجمعة', calories: 1440),
      MockChartPoint(labelEn: 'Sat', labelAr: 'السبت', calories: 1530),
      MockChartPoint(labelEn: 'Sun', labelAr: 'الأحد', calories: 1530),
      MockChartPoint(labelEn: 'Mon', labelAr: 'الاثنين', calories: 1545),
      MockChartPoint(labelEn: 'Today', labelAr: 'اليوم', calories: 1262),
    ],
  );

  static const MockWeightSummary weightSummary = MockWeightSummary(
    currentKg: 70.6,
    changeKg: -1.4,
    goalKg: 65,
    startKg: 72,
    points: [72.0, 71.6, 71.2, 71.0, 70.8, 70.7, 70.6],
  );

  static const MockMacroSplit macroSplit = MockMacroSplit(
    proteinPercent: 28,
    carbsPercent: 50,
    fatPercent: 22,
    calories: 1491,
  );

  static const String checkMealText = 'Koshary plate & tea with sugar.';

  static const MockMealCheck checkMeal = MockMealCheck(
    text: checkMealText,
    mealSlotKey: 'dinner',
    totalCalories: 602,
    proteinG: 23,
    carbsG: 140,
    fatG: 11,
    todayAfterCalories: 1864,
    targetCalories: 1535,
    overByCalories: 329,
    foods: [
      MockParsedFoodItem(
        nameEn: 'Koshary',
        nameAr: 'كشري',
        portionEn: 'Small plate · 300 g',
        portionAr: 'طبق صغير · 300 جم',
        quantity: 1,
        calories: 570,
      ),
      MockParsedFoodItem(
        nameEn: 'Tea with sugar',
        nameAr: 'شاي بالسكر',
        portionEn: 'Glass · 240 ml',
        portionAr: 'كوب · 240 مل',
        quantity: 1,
        calories: 32,
      ),
    ],
  );
}

class MockUserProfile {
  const MockUserProfile({
    required this.initial,
    required this.nameEn,
    required this.nameAr,
    required this.age,
    required this.heightCm,
    required this.weightKg,
    required this.goalWeightKg,
    required this.goalEn,
    required this.goalAr,
    required this.targetCalories,
    required this.restrictionEn,
    required this.restrictionAr,
  });

  final String initial;
  final String nameEn;
  final String nameAr;
  final int age;
  final double heightCm;
  final double weightKg;
  final double goalWeightKg;
  final String goalEn;
  final String goalAr;
  final int targetCalories;
  final String restrictionEn;
  final String restrictionAr;

  String name(bool isArabic) => isArabic ? nameAr : nameEn;
  String goal(bool isArabic) => isArabic ? goalAr : goalEn;
  String restriction(bool isArabic) => isArabic ? restrictionAr : restrictionEn;
}

class MockDailySummary {
  const MockDailySummary({
    required this.consumedCalories,
    required this.targetCalories,
    required this.proteinConsumed,
    required this.proteinTarget,
    required this.carbsConsumed,
    required this.carbsTarget,
    required this.fatConsumed,
    required this.fatTarget,
    required this.mealsLogged,
    required this.mealsTotal,
  });

  final int consumedCalories;
  final int targetCalories;
  final int proteinConsumed;
  final int proteinTarget;
  final int carbsConsumed;
  final int carbsTarget;
  final int fatConsumed;
  final int fatTarget;
  final int mealsLogged;
  final int mealsTotal;

  int get remainingCalories => targetCalories - consumedCalories;
  double get calorieProgress =>
      targetCalories == 0 ? 0 : consumedCalories / targetCalories;
}

class MockMealEntry {
  const MockMealEntry({
    required this.slotKey,
    required this.time,
    required this.descriptionEn,
    required this.descriptionAr,
    required this.calories,
    required this.proteinG,
    required this.carbsG,
    required this.fatG,
    this.logged = true,
  });

  final String slotKey;
  final String time;
  final String descriptionEn;
  final String descriptionAr;
  final int calories;
  final int proteinG;
  final int carbsG;
  final int fatG;
  final bool logged;

  String description(bool isArabic) => isArabic ? descriptionAr : descriptionEn;

  /// Backwards-compatible alias used by a few widgets.
  String title(bool isArabic) => description(isArabic);
}

class MockDayLog {
  const MockDayLog({
    required this.dateLabelEn,
    required this.dateLabelAr,
    required this.totalCalories,
    required this.meals,
  });

  final String dateLabelEn;
  final String dateLabelAr;
  final int totalCalories;
  final List<MockMealEntry> meals;

  String dateLabel(bool isArabic) => isArabic ? dateLabelAr : dateLabelEn;
}

class MockChartPoint {
  const MockChartPoint({
    required this.labelEn,
    required this.labelAr,
    required this.calories,
  });

  final String labelEn;
  final String labelAr;
  final int calories;

  String label(bool isArabic) => isArabic ? labelAr : labelEn;
}

class MockWeeklyOverview {
  const MockWeeklyOverview({
    required this.averageCalories,
    required this.targetCalories,
    required this.underTarget,
    required this.daysOnTrack,
    required this.totalDays,
    required this.points,
  });

  final int averageCalories;
  final int targetCalories;
  final int underTarget;
  final int daysOnTrack;
  final int totalDays;
  final List<MockChartPoint> points;
}

class MockWeightSummary {
  const MockWeightSummary({
    required this.currentKg,
    required this.changeKg,
    required this.goalKg,
    required this.startKg,
    required this.points,
  });

  final double currentKg;
  final double changeKg;
  final double goalKg;
  final double startKg;
  final List<double> points;

  double get toGoalKg => (currentKg - goalKg).abs();
}

class MockMacroSplit {
  const MockMacroSplit({
    required this.proteinPercent,
    required this.carbsPercent,
    required this.fatPercent,
    required this.calories,
  });

  final int proteinPercent;
  final int carbsPercent;
  final int fatPercent;
  final int calories;
}

class MockMealCheck {
  const MockMealCheck({
    required this.text,
    required this.mealSlotKey,
    required this.totalCalories,
    required this.proteinG,
    required this.carbsG,
    required this.fatG,
    required this.todayAfterCalories,
    required this.targetCalories,
    required this.overByCalories,
    required this.foods,
  });

  final String text;
  final String mealSlotKey;
  final int totalCalories;
  final int proteinG;
  final int carbsG;
  final int fatG;
  final int todayAfterCalories;
  final int targetCalories;
  final int overByCalories;
  final List<MockParsedFoodItem> foods;
}

class MockParsedFoodItem {
  const MockParsedFoodItem({
    required this.nameEn,
    required this.nameAr,
    required this.portionEn,
    required this.portionAr,
    required this.quantity,
    required this.calories,
  });

  final String nameEn;
  final String nameAr;
  final String portionEn;
  final String portionAr;
  final int quantity;
  final int calories;

  String name(bool isArabic) => isArabic ? nameAr : nameEn;
  String portion(bool isArabic) => isArabic ? portionAr : portionEn;
}
