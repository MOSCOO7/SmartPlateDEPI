import 'package:flutter/material.dart';

import '../logic/network/api_exceptions.dart';

class AppStrings {
  const AppStrings(this.isArabic);

  final bool isArabic;

  static AppStrings of(BuildContext context) {
    return AppStrings(Localizations.localeOf(context).languageCode == 'ar');
  }

  String get appName => 'SmartPlate';

  String text(String english, String arabic) => isArabic ? arabic : english;

  String get signOut => text('Sign out', 'تسجيل الخروج');

  String apiError(ApiException error) {
    if (!isArabic) return error.message;
    return switch (error.type) {
      ApiErrorType.missingAiKey => 'أضف مفتاح Gemini من الإعدادات.',
      ApiErrorType.invalidAiKey =>
        'المفتاح غير صالح أو غير مصرح له. راجعه في الإعدادات.',
      ApiErrorType.secureStorage => 'تعذّر الوصول إلى المفتاح المخزّن.',
      ApiErrorType.noInternet => 'تعذّر الاتصال. راجع الإنترنت وحاول مجدداً.',
      ApiErrorType.timeout => 'انتهت مهلة الاتصال. حاول مجدداً.',
      ApiErrorType.quotaReached => 'تم بلوغ حد الاستخدام. حاول لاحقاً.',
      ApiErrorType.serverError => 'الخدمة غير متاحة مؤقتاً. حاول لاحقاً.',
      ApiErrorType.unauthorized => 'رفضت الخدمة الوصول.',
      ApiErrorType.cancelled => 'تم إلغاء الطلب.',
      ApiErrorType.unknown => 'تعذّر إكمال طلب الخدمة. حاول لاحقاً.',
    };
  }

  // Navigation
  String get today => isArabic ? 'اليوم' : 'Today';
  String get history => isArabic ? 'السجل' : 'History';
  String get swaps => isArabic ? 'البدائل' : 'Swaps';
  String get reports => isArabic ? 'التقارير' : 'Reports';
  String get reportsProfile => reports;
  String get profile => isArabic ? 'الملف الشخصي' : 'Profile';
  String get settings => isArabic ? 'الإعدادات' : 'Settings';

  // Common
  String get edit => isArabic ? 'تعديل' : 'Edit';
  String get save => isArabic ? 'حفظ' : 'Save';
  String get cancel => isArabic ? 'إلغاء' : 'Cancel';
  String get yourName => isArabic ? 'اسمك' : 'Your name';
  String get nameHint => isArabic ? 'أدخل اسمك' : 'Enter your name';
  String get backAction => isArabic ? 'رجوع' : 'Back';
  String get close => isArabic ? 'إغلاق' : 'Close';
  String get continueAction => isArabic ? 'متابعة' : 'Continue';
  String get kcal => isArabic ? 'سعرة' : 'kcal';
  String get grams => text('g', 'جم');
  String get notSet => text('Not set', 'غير محدد');
  String mealsLogged(int count) =>
      text('$count meals logged', '$count وجبات مسجّلة');
  String get kcalUnit => isArabic ? 'سعرة' : 'kcal';
  String get appTagline =>
      isArabic ? 'رفيقك اليومي للعافية' : 'Your daily wellness companion';
  String get appSlogan => isArabic
      ? 'ضبط السعرات لم يفت أوانه أبداً'
      : 'ADJUSTING CALORIES WAS NEVER LATE';
  String get demoNotice =>
      isArabic ? 'بيانات توضيحية فقط' : 'Sample data for layout only';

  // Dates and headings
  String get todayEyebrow =>
      isArabic ? 'الثلاثاء، 1 ديسمبر' : 'TUE, 1 DECEMBER';
  String get reportsPeriod =>
      isArabic ? '25 نوفمبر – 1 ديسمبر' : '25 NOV – 1 DEC';
  String thisWeekMeals(int count) =>
      isArabic ? 'هذا الأسبوع · $count وجبات' : 'THIS WEEK · $count MEALS';
  String get todayDateLabel =>
      isArabic ? 'اليوم · الثلاثاء 1 ديسمبر' : 'Today · Tue 1 Dec';
  String get yesterdayDateLabel =>
      isArabic ? 'الاثنين 30 نوفمبر' : 'Mon 30 Nov';

  // Today
  String greeting(String name, int hour) {
    if (hour < 12) return text('Good morning, $name', 'صباح الخير يا $name');
    if (hour < 18) return text('Good afternoon, $name', 'مساء الخير يا $name');
    return text('Good evening, $name', 'مساء الخير يا $name');
  }

  String get kcalLeft => isArabic ? 'سعرة متبقية' : 'kcal left';
  String get leftToday => isArabic ? 'متبقية اليوم' : 'left today';
  String get eaten => isArabic ? 'تم تناولها' : 'Eaten';
  String get dailyTarget => isArabic ? 'الهدف اليومي' : 'Daily target';
  String get target => isArabic ? 'الهدف' : 'target';
  String get logAMeal => isArabic ? 'سجّل وجبة' : 'Log a meal';
  String get checkBeforeEating =>
      isArabic ? 'تحقّق قبل الأكل' : 'Check before eating';
  String get todaysMeals => isArabic ? 'وجبات اليوم' : "Today's meals";
  String loggedOf(int logged, int total) =>
      isArabic ? '$logged من $total مسجّلة' : '$logged of $total logged';
  String get addDinner => isArabic ? 'أضف العشاء' : 'Add dinner';
  String get addMeal => isArabic ? 'أضف وجبة' : 'Add meal';
  String get nothingLoggedYet =>
      isArabic ? 'لم يُسجّل شيء بعد' : 'Nothing logged yet';
  String get tipOfTheDay => isArabic ? 'نصيحة اليوم' : 'TIP OF THE DAY';
  String get tipText => isArabic
      ? 'أضف سلطة جانبية على العشاء — الألياف تساعدك على الشعور بالشبع مدة أطول.'
      : 'Add a side salad to dinner - the extra fiber helps you feel full longer.';
  String get wellnessTip => isArabic ? 'نصيحة للعافية' : 'Wellness tip';

  String restrictionLabel(String id) => switch (id) {
    'vegetarian' => text('Vegetarian', 'نباتي'),
    'lactose_free' => lactoseFree,
    'gluten_free' => text('Gluten-free', 'خالٍ من الغلوتين'),
    'nut_allergy' => text('Nut allergy', 'حساسية المكسرات'),
    'less_sugar' || 'low_sugar' => text('Low sugar', 'قليل السكر'),
    _ => id,
  };

  // Macros
  String get protein => isArabic ? 'بروتين' : 'Protein';
  String get carbs => isArabic ? 'كربوهيدرات' : 'Carbs';
  String get fat => isArabic ? 'دهون' : 'Fat';

  // Meal slots
  String get breakfast => isArabic ? 'الإفطار' : 'Breakfast';
  String get lunch => isArabic ? 'الغداء' : 'Lunch';
  String get snack => isArabic ? 'وجبة خفيفة' : 'Snack';
  String get dinner => isArabic ? 'العشاء' : 'Dinner';

  // History
  String get searchByFood => isArabic ? 'ابحث عن طعام' : 'Search by food';
  String get all => isArabic ? 'الكل' : 'All';
  String get day => isArabic ? 'يوم' : 'Day';
  String get week => isArabic ? 'أسبوع' : 'Week';
  String get month => isArabic ? 'شهر' : 'Month';
  String get noMealsFound =>
      isArabic ? 'لا توجد وجبات مطابقة' : 'No matching meals';
  String get dailyTotal => isArabic ? 'إجمالي اليوم' : 'Daily total';

  // Reports
  String get dailyAverage => isArabic ? 'المتوسط اليومي' : 'Daily average';
  String underTarget(int amount) =>
      isArabic ? 'أقل من الهدف بـ $amount' : '$amount under target';
  String get withinTarget => isArabic ? 'ضمن الهدف' : 'Within target';
  String ofDays(int total) => isArabic ? 'من $total أيام' : 'of $total days';
  String get caloriesPerDay => isArabic ? 'السعرات يوميًا' : 'Calories per day';
  String targetLine(String value) =>
      isArabic ? 'الهدف $value' : 'Target $value';
  String get weight => isArabic ? 'الوزن' : 'Weight';
  String toGoal(String value) =>
      isArabic ? '$value كجم للهدف' : '$value kg to goal';
  String get macroSplit => isArabic ? 'توزيع الماكروز' : 'Macro split';
  String get loseWeight => isArabic ? 'إنقاص الوزن' : 'Lose weight';
  String kcalPerDay(String value) =>
      isArabic ? '$value سعرة يوميًا' : '$value kcal a day';
  String get lactoseFree => isArabic ? 'خالٍ من اللاكتوز' : 'Lactose-free';
  String get language => isArabic ? 'اللغة' : 'Language';
  String get appearance => isArabic ? 'المظهر' : 'Appearance';
  String get light => isArabic ? 'فاتح' : 'Light';
  String get dark => isArabic ? 'داكن' : 'Dark';
  String get system => isArabic ? 'النظام' : 'System';
  String get oled => isArabic ? 'OLED' : 'OLED';
  String get scanMeal => isArabic ? 'مسح وجبة' : 'Scan meal';
  String get quickAdd => isArabic ? 'إضافة سريعة' : 'Quick add';
  String get recentMeals => isArabic ? 'الأخيرة' : 'Recent';
  String get water => isArabic ? 'الماء' : 'Water';
  String get glasses => isArabic ? 'أكواب' : 'glasses';
  String get streak => isArabic ? 'سلسلة' : 'Streak';
  String streakDays(int days) => isArabic ? '$days أيام' : '$days days';
  String get comingSoon => isArabic ? 'قريباً' : 'Coming soon';
  String get scanComingSoon => isArabic
      ? 'مسح الباركود والصورة سيتصل لاحقاً.'
      : 'Barcode and photo scan will be connected later.';
  String get mealSaved => isArabic ? 'تم حفظ الوجبة' : 'Meal saved';
  String get undo => isArabic ? 'تراجع' : 'Undo';
  String get emptyHistoryHint => isArabic
      ? 'سجّل وجبة لتظهر هنا.'
      : 'Log a meal and it will show up here.';
  String get noMealsToday => isArabic ? 'لا وجبات اليوم' : 'No meals today';
  String get aiKeyByok =>
      isArabic ? 'مفتاح الذكاء الاصطناعي (BYOK)' : 'AI Key (BYOK)';
  String get aiKeyNotSet => isArabic
      ? 'اختياري · أضف مفتاح Gemini المجاني لاحقاً'
      : 'Optional · Add your free Gemini key later';

  // Check / log a meal
  String get checkAMeal => isArabic ? 'تحقّق من وجبة' : 'Check a meal';
  String get logMeal => isArabic ? 'تسجيل وجبة' : 'Log meal';
  String get logTab => isArabic ? 'تسجيل' : 'Log';
  String get checkFirst => isArabic ? 'تحقّق أولاً' : 'Check first';
  String get whatEating =>
      isArabic ? 'ماذا ستأكل؟' : 'What are you about to eat?';
  String get mealType => isArabic ? 'نوع الوجبة' : 'Meal type';
  String foundFoods(int count) => isArabic
      ? 'وجدنا $count ${count == 1 ? 'طعام' : 'أطعمة'}'
      : 'We found $count ${count == 1 ? 'food' : 'foods'}';
  String get addFood => isArabic ? 'أضف طعامًا' : 'Add food';
  String get valuesEstimates =>
      isArabic ? 'القيم تقديرية' : 'Values are estimates';
  String get thisMeal => isArabic ? 'هذه الوجبة' : 'This meal';
  String get todayAfterMeal =>
      isArabic ? 'اليوم بعد هذه الوجبة' : 'Today after this meal';
  String overBy(int amount) =>
      isArabic ? 'تجاوز بـ $amount سعرة' : 'Over by $amount kcal';
  String underBy(int amount) =>
      isArabic ? 'أقل بـ $amount سعرة' : '$amount kcal under';
  String get lighterTip => isArabic ? 'نصيحة أخف' : 'LIGHTER TIP';
  String get lighterTipText => isArabic
      ? 'طبق أصغر (200 جم) وشاي بدون سكر — يوفّر نحو 220 سعرة.'
      : 'Smaller plate (200 g) and tea without sugar - saves about 220 kcal.';
  String get lighterTipSecondary => isArabic
      ? 'كُل ببطء — يساعدك على الشعور بالشبع.'
      : 'Eat slowly - it helps you feel full.';
  String get saveAnyway => isArabic ? 'احفظ على أي حال' : 'Save anyway';
  String get saveMeal => isArabic ? 'احفظ الوجبة' : 'Save meal';
  String get generalWellnessDisclaimer => isArabic
      ? 'إرشادات صحية عامة، وليست استشارة طبية.'
      : 'General wellness guidance, not medical advice.';
  String charCount(int current, int max) => '$current / $max';
  String get describeMeal => isArabic ? 'صِف وجبتك' : 'Describe your meal';
  String get mealHint => isArabic
      ? 'مثال: طبق كشري صغير وكوباية عصير'
      : 'e.g. a small plate of koshari and a glass of juice';
  String get quickAddTitle => isArabic ? 'إضافات سريعة' : 'Quick add';
  String get ful => isArabic ? 'فول' : 'Ful';
  String get egg => isArabic ? 'بيضة' : 'Egg';
  String get baladiBread => isArabic ? 'عيش بلدي' : 'Baladi bread';
  String get previewNotConnected => isArabic
      ? 'سيتم ربط البحث الغذائي وتسجيل الوجبات في خطوة لاحقة.'
      : 'Food lookup and meal saving will be connected in a later step.';
  String get reviewMeal => isArabic ? 'مراجعة الوجبة' : 'Review meal';
  String get fitsToday => isArabic ? 'يناسب اليوم' : 'Fits today';

  // Alternatives / swaps
  String get swapsTitle => isArabic ? 'خيارات أخف' : 'Lighter choices';
  String get snackSwaps => isArabic ? 'بدائل خفيفة' : 'Snack swaps';
  String get lighterRecipes => isArabic ? 'وصفات أخف' : 'Lighter recipes';
  String get preferencesApplied => isArabic
      ? 'ستُطبّق تفضيلاتك الغذائية على كل الاقتراحات.'
      : 'Your dietary preferences will be applied to every suggestion.';
  String get alternativesPlaceholder => isArabic
      ? 'ستظهر هنا وصفات أخف واقتراحات وجبات خفيفة.'
      : 'Lighter recipes and snack swaps will appear here.';
  String get swapExampleTitle =>
      isArabic ? 'بدل رقائق البطاطس' : 'Instead of crisps';
  String get swapExampleBody => isArabic
      ? 'جرّب حمص محمّص مع خيار — بروتين أكثر وملح أقل.'
      : 'Try roasted chickpeas with cucumber - more protein, less salt.';
  String get recipeExampleTitle =>
      isArabic ? 'شوربة عدس دافئة' : 'Warm lentil soup';
  String get recipeExampleBody => isArabic
      ? 'وجبة مشبعة وغنية بالألياف، ومناسبة لخطتك اليومية.'
      : 'A filling, fibre-rich bowl that fits comfortably in your day.';
  String savings(int kcal) =>
      isArabic ? 'يوفّر ~$kcal سعرة' : 'Saves ~$kcal kcal';
  String get swapSodaTitle =>
      isArabic ? 'بدل المشروبات الغازية' : 'Instead of soda';
  String get swapSodaBody => isArabic
      ? 'مياه فوارة مع ليمون ونعناع — منعشة وبدون سكر.'
      : 'Sparkling water with lemon and mint - refreshing, no sugar.';
  String get swapBreadTitle =>
      isArabic ? 'بدل العيش الأبيض' : 'Instead of white bread';
  String get swapBreadBody => isArabic
      ? 'عيش بلدي كامل الحبة — ألياف أكثر وشبع أطول.'
      : 'Whole-grain baladi bread - more fibre, fuller for longer.';
  String get recipeFulTitle =>
      isArabic ? 'فول بالليمون والزيت' : 'Lemony ful bowl';
  String get recipeFulBody => isArabic
      ? 'فول مهروس مع ليمون وزيت زيتون وكثير من الخضار.'
      : 'Mashed ful with lemon, olive oil and plenty of vegetables.';
  String get recipeChickenTitle =>
      isArabic ? 'دجاج مشوي مع سلطة' : 'Grilled chicken & salad';
  String get recipeChickenBody => isArabic
      ? 'صدور دجاج مشوية مع سلطة كبيرة — بروتين عالٍ وسعرات أقل.'
      : 'Grilled chicken breast with a big salad - high protein, fewer calories.';
  String get browseLighterOptions =>
      isArabic ? 'تصفّح الخيارات الأخف' : 'Browse lighter options';

  // Onboarding
  String get onboardingWelcome =>
      isArabic ? 'مرحباً بك في SmartPlate' : 'Welcome to SmartPlate';
  String get onboardingSubtitle =>
      isArabic ? 'لنقم بإعداد خطتك اليومية.' : "Let's set up your daily plan.";
  String get wellnessDisclaimer => isArabic
      ? 'إرشادات صحية عامة فقط — ليست استشارة طبية.'
      : 'General wellness guidance only — never medical advice.';
  String get iUnderstand => isArabic ? 'أفهم ذلك' : 'I understand';
  String get startSmartPlate =>
      isArabic ? 'ابدأ SmartPlate' : 'Start SmartPlate';
  String get editBodyProfile =>
      isArabic ? 'تعديل الملف والقيود' : 'Edit body profile & restrictions';
  String stepOf(int step, int total) =>
      isArabic ? 'الخطوة $step من $total' : 'STEP $step OF $total';
  String get activityGoal =>
      isArabic ? 'النشاط اليومي والهدف' : 'Daily activity & goal';
  String get dailyPreferences =>
      isArabic ? 'التفضيلات الغذائية' : 'Dietary preferences';
  String get planPreview => isArabic
      ? 'معاينة خطتك اليومية (بيانات توضيحية)'
      : 'Daily plan preview (sample)';

  String slotLabel(String slotKey) {
    switch (slotKey) {
      case 'breakfast':
        return breakfast;
      case 'lunch':
        return lunch;
      case 'snack':
        return snack;
      case 'dinner':
        return dinner;
      default:
        return slotKey;
    }
  }
}
