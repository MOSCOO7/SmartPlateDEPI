# SmartPlate — Code & Function Walkthrough (Presentation Source Pack)

> **Purpose:** Give this file to any AI presentation generator (or use it directly for slides and viva/examiner Q&A). It explains **how SmartPlate works at the code and function level**, including the three newly added features: **Meal Deletion**, **Anti-Cheat Protocol & Health Risk Control**, and **Registering Unfamiliar / AI-Parsed Foods Missing from the Dictionary**.
>
> All file paths, class names, function names, thresholds, and test results below were verified against the live codebase on 12 December 2026 (`398 / 398` tests passing).

---

## 1. How the App Works End-to-End (Code Architecture)

### 1.1 Dual Entry Points & Dependency Injection
- **`lib/main.dart` (Production):** Calls `Firebase.initializeApp()`, wraps the app in Riverpod `ProviderScope`, and overrides `externalFoodSearchProvider` with `foodLookupServiceProvider?.search` (connecting Gemini translation + USDA + Open Food Facts).
- **`lib/main_dev.dart` (Demo / Offline):** Overrides `useFakeRepositoriesProvider` with `true` and binds `FakeProfileRepository`, `FakeMealsRepository`, `FakeFoodsRepository`, and `FakeCustomFoodsRepository` so the entire app runs with zero internet or accounts.
- **User Isolation (`lib/logic/providers/auth_providers.dart` & `lib/app/smart_plate_app.dart`):** `authStateProvider` feeds `currentUserIdProvider`. Every data provider (`profileProvider`, `todayMealsProvider`, `mealsForRangeProvider`, `foodsProvider`) watches `currentUserIdProvider`, and `_UserSession` is keyed by UID so switching accounts destroys previous navigation state.

### 1.2 Core Function Pipelines
1. **Body Target (`lib/logic/calculator.dart`):**
   - `calculateBmr()` uses Mifflin-St Jeor (`10*w + 6.25*h - 5*age + 5` for male, `-161` for female).
   - `calculateDailyBurn()` multiplies BMR by `ActivityLevel.factor` (`1.2` to `1.9`).
   - `calculateCalorieTarget()` applies goal offset (`-500` lose, `0` maintain, `+400` gain) with adult safety floors (`1500 kcal` male, `1200 kcal` female).
2. **Natural Language Meal Parsing (`lib/ai/meal_parser.dart`):**
   - `MealParser.parse(input)` validates length (`<= maxMealDescriptionLength`), then runs **offline `RuleMealParser.parse()`** first (free, zero latency, normalizes Arabic `أ/ا`, `ة/ه`, `ى/ي`, Arabic numerals, and duals like `رغيفين`).
   - Only if offline rules fail and `readApiKey()` returns a saved key does it call `GeminiMealParser.parse(input, key)` (`gemini-3.5-flash-lite` in strict JSON Schema mode, rejecting hallucinated items via `_mentionedIn()`).
3. **Food Resolution & Nutrition Math (`lib/logic/services/meal_logging_service.dart`):**
   - `MealLoggingService.resolveFood(item)` checks: (1) exact ID, (2) `CombinedFoodsRepository` (shared 35-food catalog + user's `customFoods`), (3) partial catalog matches, (4) `externalFoodSearch(query)` (`FoodLookupService`: saved cache → `FoodNameTranslator` via Gemini → `OpenFoodFactsService` / `UsdaService` → `pickBestMatch()` → auto-cache in `customFoods`).
   - `MealLoggingService.buildItem()` converts named portions (`2 × loaf × 90 g = 180 g`) via `_resolvePortion()` and scales nutrients via `MealItem.fromFood()` (`perServing * (amount / servingSize)`).
   - `MealLoggingService.buildMeal()` sums items into `Meal.totals` and returns a preview without writing to the database until explicit **Save**.
4. **Check Before You Eat (`lib/logic/services/daily_nutrition_service.dart`):**
   - `DailyNutritionService.checkCalories()` adds the preview meal's calories to today's consumed total (`dailyNutritionSummaryProvider`) and returns `MealCheckStatus` (`withinTarget`, `overTarget`, or `targetNotSet`) without saving.
5. **AI Wellness & Safety (`lib/ai/wellness_advisor.dart` & `lib/ai/wellness_safety.dart`):**
   - `WellnessAdvisor.getAdvice()` enforces 3 safety layers: (1) local regex pre-filter `checkUserText()` blocking medical/pregnancy/medication/eating-disorder/`<1200 kcal/day` inputs, (2) `_safetyRules` system prompt + PII removal in `buildAdviceInput()`, and (3) post-response restriction check `breaksRestrictions()`.
6. **Encrypted API Key (`lib/ai/api_key_store.dart` & `lib/logic/network/interceptors/auth_interceptor.dart`):**
   - `ApiKeyStore` stores the Gemini key exclusively in `flutter_secure_storage` (Android Keystore / iOS Keychain, slot `ai_api_key_gemini`). `AuthInterceptor` injects `x-goog-api-key` only for `https://generativelanguage.googleapis.com:443` with `followRedirects = false`.

---

## 2. Feature Walkthrough: Meal Deletion

### Why it matters
Users and testers need to remove mistaken or test meal entries from their daily log or history and see today's calorie ring, macros, and weekly/monthly reports recalculate immediately.

### How it works in code
- **Repository layer (`lib/logic/repositories/meals_repository.dart` & `fake_repositories.dart`):**
  - `MealsRepository.deleteMeal(String userId, String mealId)` deletes `users/{userId}/meals/{mealId}` in `FirestoreMealsRepository` (and removes + notifies stream listeners in `FakeMealsRepository`).
- **Shared confirmation & deletion helper (`lib/features/log_meal/meal_details_sheet.dart`):**
  - `Future<bool> confirmAndDeleteMeal(BuildContext context, WidgetRef ref, Meal meal)` reads `currentUserIdProvider`, shows a localized confirmation `AlertDialog` (*"Delete meal?" / "حذف الوجبة؟"*), invokes `mealsRepositoryProvider.deleteMeal(userId, meal.id)`, and displays a bilingual `SnackBar`.
- **Two UI entry points:**
  1. **`TodayScreen` (`_MealRow` in `lib/features/today/today_screen.dart`):** Displays a compact trailing delete `IconButton` on each of today's meal rows for one-tap access.
  2. **`showMealDetails()` (`lib/features/log_meal/meal_details_sheet.dart`):** Wrapped in a Riverpod `Consumer`, adding a **Delete meal / حذف الوجبة** button inside the meal details bottom sheet—covering both **Today** and **History** cards.
- **Reactive refresh:** Because `todayMealsProvider`, `dailyNutritionSummaryProvider`, `mealsForRangeProvider`, and `nutritionReportProvider` all listen to repository streams, deleting a meal automatically updates all screens and charts with zero manual refresh.

### Slide / Talking Points
- *"Deletion reuses a single shared `confirmAndDeleteMeal()` function across both the Today list and the History details modal, backed by UID-scoped `MealsRepository.deleteMeal()` and live Riverpod stream recalculation."*

---

## 3. Feature Walkthrough: Anti-Cheat Protocol & Health Risk Control

### Why it matters
Nutrition trackers can be corrupted by accidental double-taps, spam logging of identical meals to manipulate daily averages, or unrealistic/unsafe calorie inputs (e.g., 5,000+ kcal in one meal). SmartPlate enforces an automatic pre-save integrity and health guard.

### How it works in code (`lib/logic/services/meal_guard_service.dart` & `lib/features/log_meal/log_meal_sheet.dart`)

#### Core service: `MealGuardService.evaluate()`
Accepts `{required Meal meal, required List<Meal> todayMeals, double? dailyTarget, DateTime? now}` and computes:
- **Canonical meal signature (`_signature(Meal)`):** Sorts each `MealItem` by `(foodId ?? normalizedName):amount:unit` so two meals with the exact same foods and quantities produce an identical signature regardless of item order.
- **Hard Block Rules (`MealGuardDecision.block` — stops saving completely):**
  1. `extremeSingleMealCalories`: Single meal `> 4,000 kcal` (`maxSingleMealCalories = 4000`).
  2. `extremeDailyCalories`: Projected daily total exceeds `6,000 kcal` (or `max(4500, dailyTarget * 2.5)` when a target is set).
  3. `maxDailyMealsReached`: `todayMeals.length >= 12` (prevents daily log flooding).
  4. `rapidDuplicate`: Identical meal signature logged within **5 minutes** (`duplicateWindow = Duration(minutes: 5)`).
  5. `excessiveDailyRepetitions`: Same exact meal logged **3 or more times** today (`maxSameMealPerDay = 3`).
- **Soft Warning Rules (`MealGuardDecision.warn` — requires explicit confirmation):**
  1. `repeatedMealToday`: Same exact meal logged 1–2 times earlier today (after 5 minutes).
  2. `highDailyCalorieSurplus`: Projected daily total exceeds `2.0 × dailyTarget`.

#### UI enforcement (`LogMealScreen._save()` & `_confirmGuard()`)
```dart
final guard = const MealGuardService().evaluate(
  meal: toSave,
  todayMeals: todayMeals,
  dailyTarget: dailyTarget,
  now: now,
);
if (guard.isBlocked || guard.isWarning) {
  setState(() => _guardOpen = true);
  final allowed = await _confirmGuard(guard, strings);
  if (mounted) setState(() => _guardOpen = false);
  if (!mounted || !allowed) return;
}
```
- `_busy = true` is set before awaiting the dialog so rapid double-taps cannot bypass the check, while `_guardOpen` suppresses the background loading spinner so the alert dialog renders cleanly.
- On `block`, `_confirmGuard()` displays an error-badged `AlertDialog` (*"Action Blocked — Anti-Cheat & Health Control" / "تنبيه الحماية والتحكم الصحي"*) and returns `false`, preventing `saveMeal()` from running.

### Slide / Talking Points
- *"Before any write reaches Firestore, `MealGuardService.evaluate()` runs a deterministic anti-cheat and health check: it hashes meal items into a canonical signature to block <5-minute spam or 3+ identical daily repeats, caps daily logs at 12 meals, and blocks extreme caloric spikes (>4,000 kcal/meal or >6,000 kcal/day)."*

---

## 4. Feature Walkthrough: Registering Unfamiliar / AI-Parsed Foods Missing from the Dictionary

### Why it matters
No fixed local catalog covers every dish a user might type (e.g., *"سوشي"*, *"بانيه"*, *"طاجن مكرونة"*). When Gemini or the user identifies a dish that is absent from the 35-food Egyptian catalog (or returned by USDA/Open Food Facts without named portions like `plate`/`piece`), the user shouldn't hit a dead end.

### How it works in code
1. **Rich error context (`lib/logic/services/meal_logging_service.dart`):**
   - `MealLoggingException` carries optional `failedItem` (`ParsedFoodItem?`) and `failedFood` (`Food?`).
   - Inside `MealLoggingService.buildItem()`, if `resolveFood()` throws `foodNotFound` or `_resolvePortion()` throws `unknownPortion`, it attaches the exact `ParsedFoodItem` (and resolved `Food` if USDA/OFF already found it!) to the exception.
2. **Inline recovery trigger (`LogMealScreen._calculate()` in `lib/features/log_meal/log_meal_sheet.dart`):**
   - Captures `_unresolvedItem` and `_unresolvedFood` whenever:
     - `MealLoggingService` throws `foodNotFound` or `unknownPortion`, OR
     - `MealParser` returns `MealParseErrorKind.needsAiKey` (offline/no-key mode with an unknown food phrase, cleaned via `_guessFoodName()`).
   - Displays a contextual action button directly under the error:
     - **New food:** *"Register `<food>` as new food & calculate"* / *"تسجيل `<food>` في المعجم وحسابه"*
     - **USDA/OFF food missing a named portion:** *"Set portion size for `<food>` & calculate"* / *"تحديد حجم الحصة لـ `<food>` والحساب"*
3. **Inline dictionary registration (`_QuickRegisterFoodSheet` in `lib/features/log_meal/log_meal_sheet.dart`):**
   - Pre-fills the food name (and existing USDA/OFF macros when `_unresolvedFood != null`), serving size (`100 g/ml`), and—if the user typed a named unit like `plate` or `piece`—adds a field for *"Weight of 1 `<unit>`"*.
   - Validates physical plausibility via `checkCustomFood()` (`lib/logic/services/recipe_builder.dart`: rejects `> 9.5 kcal/g`, macros heavier than food weight, or non-positive values).
   - Saves to `customFoodsRepositoryProvider.saveFood(..., source: FoodSource.user)` (persisted in `users/{uid}/customFoods` in Firestore or `FakeCustomFoodsRepository` in dev mode).
   - Invalidates `foodsProvider` & `mealParserProvider` and **automatically re-runs `_calculate(freshParser)`**, immediately displaying the calculated meal preview ready to save—and making that food permanently recognized by `RuleMealParser` and `CombinedFoodsRepository` in future meals.

### Slide / Talking Points
- *"Unfamiliar meals follow a graceful fallback ladder: offline rules → Gemini JSON parsing → USDA/Open Food Facts auto-lookup → and if still missing or missing a local portion weight, `LogMealScreen` passes the `failedItem` directly into `_QuickRegisterFoodSheet`, validates it with `checkCustomFood()`, saves it into `users/{uid}/customFoods` via `CombinedFoodsRepository`, and recalculates the meal in one step."*

---

## 5. Verification Summary

- **New automated test suite (`test/features/meal_enhancements_test.dart`):** 7 tests verifying:
  - Rapid duplicate blocking (< 5 min), 2nd-meal warning, 3+ repetition blocking, >4,000 kcal single-meal block, >6,000 kcal / 2.5× target daily block, and 12 meals/day cap.
  - UI meal deletion from `TodayScreen` with confirmation and immediate empty-state update.
  - UI rapid-duplicate anti-cheat blocking dialog in `LogMealScreen`.
  - End-to-end unfamiliar food registration (`100 g sushi` → `_QuickRegisterFoodSheet` → `180.0 kcal` preview) in `LogMealScreen`.
- **Full verification run (12 December 2026):**
  - `flutter analyze --no-pub --no-fatal-infos`: **0 errors, 0 warnings**.
  - `flutter test --no-pub`: **398 / 398 tests passed**.
