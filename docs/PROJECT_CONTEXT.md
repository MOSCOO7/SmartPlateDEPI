# SmartPlate: full project context

This file is meant to be given to an AI assistant (or a new team member) so it understands the whole SmartPlate project without the source code. Use it to prepare presentations, demos, reports, or answers to examiner questions.

Facts here were checked against the code and docs on 8 December 2026. If something here disagrees with the code, the code wins.

---

## 1. What SmartPlate is

SmartPlate is a mobile nutrition app built with Flutter for Android (iOS is supported by the code but was not tested). It is bilingual: Arabic (right-to-left) and English.

**The problem it solves:** counting calories is tedious, and most apps don't know Egyptian food. People don't want to search a database and weigh everything; they want to type "رغيفين عيش بلدي و٣ طعمية" and get the calories.

**What the user can do:**

1. Sign in with Google and set up a body profile. The app calculates their BMI and a daily calorie target.
2. Log a meal by typing it in plain Arabic or English. The app understands it, finds the foods, and calculates calories, protein, carbs and fat.
3. **Check before you eat:** see how a planned meal affects today's target *before* saving it.
4. See today's progress, meal history, and weekly or monthly reports with charts.
5. Get AI wellness suggestions: healthier snack swaps, lighter recipes that respect dietary restrictions, and daily tips.
6. Add their own foods (from a food label) and homemade recipes, then log them by name.

**Project context:** a graduation project for the DEPI program (Digital Egypt Pioneers Initiative), built by a team of three.

---

## 2. Team and who did what

| Person | Role | Main work |
|---|---|---|
| Ahmed | AI, cloud, GitHub, Firebase, release | Firebase project and Google sign-in, Firestore data model and security rules, the shared Egyptian food catalog, the offline meal parser and the Gemini meal parser, secure API key storage and key testing, food lookup from USDA and Open Food Facts, AI wellness advice and its safety rules, custom foods and recipes, GitHub repository management, signed release APK |
| Mohamed Hesham | Logic, networking, state, integration, quality | Dio networking layer (interceptors, retries, error handling), body calculator, Riverpod providers and repositories, meal logging service, daily nutrition and reports logic, connecting the screens to the logic, test plan and 59 test cases, unit, widget and integration tests, bug reports and fixes, diagrams, presentation slides and speaker notes |
| Yassin | UI/UX | App design: screens, theme, colors, typography, components (UI prototype) |

---

## 3. Technology

| Area | Choice | Why |
|---|---|---|
| App framework | Flutter (Dart 3) | One codebase for Android and iOS |
| State management | Riverpod 3 | Screens watch providers; easy to swap real data for fake data in tests |
| Backend | Firebase: Authentication (Google sign-in) and Cloud Firestore | No server to maintain; offline cache and sync built in; per-user security rules |
| Networking | Dio 5 with custom interceptors | Timeouts, retries with backoff, safe logging, typed errors |
| AI | Google Gemini API, model `gemini-3.5-flash-lite`, JSON mode | Cheap and fast; free tier available; JSON schema keeps answers structured |
| External food data | USDA FoodData Central, Open Food Facts | Free nutrition databases for foods not in our catalog |
| Key storage | flutter_secure_storage (Android Keystore / iOS Keychain) | The user's AI key stays encrypted on the device |
| Charts | fl_chart | Weekly and monthly report charts |
| Languages | flutter_localizations plus the app's own `AppStrings` | Arabic RTL and English LTR |

**Bring your own key:** the AI features use the user's own free Gemini key, entered in the app. The team pays nothing for AI, and the key never leaves the phone except to call Google directly.

**Two entry points:**
- `lib/main.dart`: production, uses Firebase.
- `lib/main_dev.dart`: development and demo, uses in-memory fake data and a small food list. It works with no internet and no accounts, so it is safe for live demos.

---

## 4. App screens

The app has a splash screen, a login screen, onboarding, and four main tabs, plus a button to log a meal.

| Screen | What it shows and does |
|---|---|
| Splash | Brand logo animation |
| Login | Google sign-in |
| Onboarding / Edit profile | Sex, age, height, weight, optional target weight, activity level (5 levels), goal (lose, maintain, gain), dietary restrictions (vegetarian, lactose free, gluten free, nut allergy, less sugar, or free text). Shows BMI with its category and the daily calorie target live |
| **Today** (tab 1) | Calories eaten vs. target, calories remaining or "over target", macros, today's meals |
| **History** (tab 2) | Past meals, searchable, grid that adapts to phone and tablet widths; tap a meal to see its details |
| **Swaps** (tab 3) | AI advice with three modes: Snack swaps, Lighter recipes (with ingredients and steps), Tips |
| **Reports** (tab 4) | Weekly (7 days) and monthly (30 days) reports with charts; profile edit; "My foods and recipes"; Gemini API key settings |
| Log meal | Type a meal → "Calculate nutrition" → itemized preview with calories and macros → **Check** against today's target, or **Save** |
| My foods and recipes | Add a food from its label, add a recipe from ingredients and number of servings, edit, delete |

Camera photo logging and barcode scanning appear as "Coming soon"; they are not built.

---

## 5. How the main features work

### 5.1 Body calculator (BMI, BMR, daily target)

- **BMI** = weight (kg) ÷ height (m)². Categories: under 18.5 underweight, 18.5–25 normal, 25–30 overweight, 30+ obese.
- **BMR** uses the Mifflin-St Jeor equation:
  - Male: 10 × weight + 6.25 × height − 5 × age + 5
  - Female: 10 × weight + 6.25 × height − 5 × age − 161
- **Daily burn (TDEE)** = BMR × activity factor: sedentary 1.2, light 1.375, moderate 1.55, active 1.725, very active 1.9.
- **Target:** lose = burn − 500, maintain = burn, gain = burn + 400. Never below 1500 kcal for men or 1200 kcal for women.
- Adults only (18+). Bad input (zero, negative, NaN) is rejected.

**Worked example used in the presentation:** man, 30 years, 180 cm, 80 kg, moderate activity, goal lose → BMI 24.69, BMR 1780, daily burn 2759, **target 2259 kcal/day**. Results were checked against an external online calculator.

### 5.2 Logging a meal from text

1. The user types, for example, "2 eggs and a cup of rice" or "رغيفين عيش بلدي و٣ طعمية".
2. **The offline parser runs first** (free, instant, no internet). It understands Arabic and English numbers, Arabic dual forms ("رغيفين" = 2 loaves), units and named portions, and ignores spelling differences such as أ/ا, ة/ه, ى/ي. If any part of the text is unclear, it gives up instead of guessing.
3. **Only then Gemini is used**, if the user saved a key. Gemini must reply in a strict JSON schema. The app checks the answer strictly and rejects items the user never wrote (for example, "pizza" when the user typed "كشري").
4. **Each food is matched:** catalog by ID or exact name, then the user's own foods, then external lookup. If several foods match, the user chooses. Unknown foods never get invented numbers.
5. **Amounts are converted** to grams or ml (2 loaves × 90 g = 180 g).
6. **Nutrition** = per-serving values × (amount ÷ serving size), summed for the meal.
7. The user sees a preview, then explicitly presses **Save**. Nutrition values are copied into the meal, so editing a food later doesn't change past meals.

**Example:** baladi bread is 240 kcal per 100 g and one loaf is 90 g. "2 loaves" → 180 g → 432 kcal.

### 5.3 Check before you eat

The app adds the preview calories to what was already eaten today and compares it with the target. It shows the projected total and whether it fits or by how much it goes over. Nothing is saved unless the user presses Save.

**Demo numbers (dev mode):** rice and chicken preview = 377.5 kcal. Checking another 100 g of rice adds 130 kcal to the projection.

### 5.4 Food data

- **Shared catalog** (`foods` collection): 35 foods, mostly Egyptian, each with Arabic and English names, nutrition per serving, and named portions. Examples: baladi bread, ful medames, taameya, koshary, molokhia, mahshi (cabbage and vine leaves), qareesh cheese, feteer, roqaq, smoked herring with tahini, beef shawarma, plus rice, pasta, chicken, eggs, fish and oats. It is uploaded from `tools/foods/foods.json` by a Node script.
- **External lookup** for foods not in the catalog: the app saves time and API calls by checking the user's saved foods first, then asks Gemini for the English food name, then searches USDA, then Open Food Facts (good for packaged products). A careful matcher rejects wrong results ("Salmon nuggets" when the user wanted "Salmon, cooked"). The found food is saved for that user, so next time no AI call is needed.
- **The user's own foods and recipes** (section 5.6).

### 5.5 AI wellness advice (Swaps tab)

- Three modes: snack swaps (healthier alternatives with reasons), lighter recipes that respect the user's restrictions, and daily tips.
- **Safety is built in two layers:**
  1. *Before* anything is sent to the AI, the app checks the user's text. Questions about medical conditions, pregnancy or medicine, signs of eating disorders or dangerously low eating, and off-topic requests get a fixed message written by the team, not by the AI.
  2. The AI prompt repeats the same rules. Recipes are checked against the user's restrictions (for example, no nuts for a nut allergy).
- Never below 1200 kcal/day advice. Always general wellness, never medical advice.
- **Privacy:** only what the advice needs is sent (goal, restrictions, the request). No name, email, weight or birth date.

### 5.6 Custom foods and recipes (requirement FR-10)

- **Add food:** name, amount (g or ml), calories, protein, carbs and fat from the food label, and an optional piece weight. Numbers that are physically impossible are blocked: more than 9.5 kcal per gram, macros heavier than the amount, or amounts over 2000.
- **Add recipe:** choose ingredients and their amounts and the number of servings. The app calculates one serving (total weight ÷ servings, and nutrients ÷ servings). Example: 200 g rice + 300 g molokhia, 2 servings → one serving is 250 g and 220 kcal.
- The user then logs it by name, for example "حصة ملوخية ماما" ("a serving of mom's molokhia"). It works offline, with no AI.
- Stored in `users/{userId}/customFoods`. Only that user can see them.

### 5.7 Today, history and reports

- **Today:** totals and remaining calories, updated live from Firestore streams.
- **Reports:** 7 or 30 calendar days including today. Totals, average per *logged* day, how many logged days were within target, and a trend. Days with no logs are gaps on the chart, not zeros.

### 5.8 Gemini API key settings

- Paste the key, Save, Test, or Delete. The field is hidden like a password; the saved key is shown masked ("AIza••••1234").
- Both key formats are accepted: older keys start with `AIza`, newer AI Studio keys start with `AQ.`.
- "Test key" sends one tiny request and explains the result (works, wrong key, quota, no internet).
- Get a free key at aistudio.google.com/apikey.

---

## 6. Architecture

```
Screens (lib/features, lib/ui)
   │ watch
Riverpod providers (lib/logic/providers)
   │
Services (lib/logic/services)     AI (lib/ai)
   meal logging, daily nutrition,    offline parser, Gemini parser,
   reports, food lookup, recipes     wellness advisor, safety, key store
   │                                 │
Repositories (lib/logic/repositories)   Networking (lib/logic/network)
   profile, foods, meals, custom foods   Dio client + interceptors,
   Firestore version + fake version      USDA and Open Food Facts services
   │                                 │
Firebase Auth + Cloud Firestore      Gemini, USDA, Open Food Facts
```

- **Models** (`lib/models`): `Food`, `Portion`, `Nutrients`, `Meal`, `MealItem`, `UserProfile`.
- **Repositories** hide where data comes from. Each has a Firestore version (production) and a fake in-memory version (tests and demo).
- **Providers** connect everything. The current user ID comes from Firebase Auth; every data path is scoped to it. When the user changes, their screens are rebuilt so one account can't see another's data.
- **Code size:** about 13,000 lines of Dart in `lib`, 78 files.

### Networking layer (Dio)

- Timeouts: 15 s connect, 30 s receive, 15 s send.
- **Auth interceptor:** adds the Gemini key as a request header (`x-goog-api-key`), only for the Gemini HTTPS endpoint, never in the URL.
- **Retry interceptor:** up to 3 retries with growing delays, only for temporary failures (timeouts, 5xx, 429) and safe requests.
- **Logging interceptor:** debug builds only, and it masks keys.
- **Typed errors:** no internet, timeout, invalid key, quota exceeded, server error. The screens turn them into friendly messages in both languages.

---

## 7. Data model (Cloud Firestore)

```
users/{userId}                 profile: sex, age, height, weight, target weight,
  │                            activity, goal, daily target, restrictions
  ├── meals/{mealId}           meal type, time, date (YYYY-MM-DD), items[], totals
  └── customFoods/{foodId}     the user's own foods, recipes, and looked-up foods
foods/{foodId}                 shared catalog (read-only for the app)
```

- A **meal** contains **items**; each item copies the food's name, amount, unit, optional portion, and nutrients.
- **Security rules:** each user can read and write only their own `users/{uid}` data. `foods` can be read by any signed-in user and written by nobody from the app.
- Firestore's offline cache lets meals be saved without internet and synced later.

---

## 8. Security and privacy

- The Gemini key is stored only on the device in secure storage. It is never saved to Firestore, never logged, never shown in full, and never put in error messages.
- Each user's data is protected by Firestore rules and scoped by their user ID in the app.
- The AI receives only what it needs; no personal identity data.
- Secrets (Firebase service account, release signing key) are not in the repository.
- The release APK is signed with the team's release key, and its fingerprint is registered in Firebase so Google sign-in works.

---

## 9. Requirements coverage

The requirements spec (`docs/SmartPlate_Requirements.pdf`, version 1.0) has 29 functional (FR) and 15 non-functional (NFR) requirements.

| Group | Requirements | Status |
|---|---|---|
| Account and profile | FR-01 sign-in, FR-02 profile and target weight, FR-03 restrictions | Built |
| Calculator | FR-04 BMI, FR-05 BMR, FR-06 activity, FR-07 target | Built and tested |
| Foods | FR-08 searchable catalog, FR-09 quantities and portions, FR-10 custom foods and recipes | Built (FR-10 added on 8 Dec 2026) |
| Meal entry | FR-11 natural language, FR-12 AI parsing, FR-13 local first then API, FR-14 review before saving, FR-15 calories and macros | Built |
| Tracking | FR-16 today totals, FR-17 remaining, FR-18 planned meal check, FR-19 fit and overage, FR-20 history | Built |
| AI advice | FR-21 tips, FR-22 restriction-aware recipes, FR-23 snack alternatives | Built |
| Reports | FR-24 weekly, FR-25 monthly | Built |
| Sync and keys | FR-26 cross-device sync, FR-27 personal AI key, FR-28 use the key | Built; cross-device sync needs a live test |
| Language | FR-29 Arabic and English | Built |
| Non-functional | NFR-01 analysis in 5 s, NFR-02 Android and iOS, NFR-03 phone and tablet, NFR-04 RTL and LTR, NFR-05 clear UI states, NFR-06 secure key storage, NFR-07 no key in database or logs, NFR-08 per-user access, NFR-09 offline save and sync, NFR-10 retries, NFR-11 schema validation, NFR-12 friendly errors, NFR-13 safe wellness guidance, NFR-14 crash-free rate, NFR-15 calculation test coverage | Most built and tested; some need real-phone or live measurement |

---

## 10. Testing and quality

- **391 automated tests, all passing** (unit, widget, and integration), as of 8 Dec 2026.
- Static analysis: no errors and no warnings.
- **Line coverage:** 78.96% across 68 measured files at Mohamed's acceptance run. The nutrition calculation files: calculator 38/38 lines (100%); calculator, meal logging, daily nutrition and reports together 302/318 (94.97%).
- One Android integration test runs the full demo journey: setup → log a meal → check a second meal → history → reports → AI settings. It also passed on a Pixel 6 emulator.
- **Test plan:** 59 test cases mapped to all 44 requirements (`docs/testing/`, also as XLSX, CSV and PDF). At the handover: 30 Pass, 2 Fail, 7 Blocked (they need live Firebase accounts), 20 Not executed (they need a real phone). Since then, FR-10 (TC-015) was built and can be marked Pass.
- **Bugs:** 13 issues were reported (SP-001 to SP-013) and 12 were fixed. Examples: the first meal preview could stay loading forever, reports showed unlogged days as zero instead of gaps, and the profile edit stored a made-up birthday. The remaining one (SP-011) is a Firebase sign-in registration for the debug build, not a code bug.
- Live tests (in `tool/`) call the real Gemini, USDA and Open Food Facts APIs. During them, `gemini-3.8-flash` gave 503 errors and timeouts, which is why the app uses `gemini-3.5-flash-lite`.

---

## 11. Project documents and where to find them

| What | Where |
|---|---|
| Requirements spec | `docs/SmartPlate_Requirements.pdf` |
| 20 diagrams: use cases, activities, sequences, architecture, ERD, DFDs, state diagram | `docs/diagrams/` (Mermaid and PNG), `docs/SmartPlate_Behaviour_and_Class_Diagrams.pdf` |
| Test plan, cases, execution report, bug reports, traceability | `docs/testing/`, `docs/SmartPlate_Test_Plan_and_Cases.pdf` |
| Presentation (12 slides), speaker notes, demo script, examiner Q&A | `docs/presentation/` |
| Data model | `docs/data-model.md` |
| Module docs | `docs/calculator.md`, `docs/networking.md`, `docs/meal_logging.md`, `docs/daily_nutrition.md`, `docs/nutrition_reports.md`, `docs/repositories.md`, `docs/custom_foods.md`, `docs/screen_integration.md` |
| Handover checklist | `docs/FINAL_HANDOVER.md` |
| Source code | github.com/MOSCOO7/SmartPlateDEPI |
| Test version APK | GitHub release `v1.0.0-beta.1` |

---

## 12. Current status (8 December 2026)

**Done:** every planned feature, including custom foods and recipes; 391 passing tests; a signed test version is published on GitHub for the team.

**Remaining:**
- Merge PR #31 (Gemini model change and new key format).
- Register Mohamed's debug certificate fingerprint in Firebase (issue #23).
- Live test of the AI features with a real key on a phone.
- Real-phone runs of the "Not executed" test cases and the Firebase "Blocked" ones (two accounts, offline, cross-device).
- Agree with the manager whether 94.97% coverage of the calculation files is enough (target in the spec: 100%).
- Publish the final `v1.0.0` release and rehearse the presentation.

**Known limitations, to state honestly:**
- Photo and barcode logging are not built ("Coming soon").
- iOS is supported by Flutter but was not tested on a device.
- The shared catalog has 35 foods; anything else depends on the AI and external databases, which need internet and a key.
- Calorie targets are general estimates, not medical advice.

---

## 13. Ready answers to likely questions

- **Why the offline parser first?** It's free, instant and works without internet. The AI is used only when it's needed, which saves the user's key quota.
- **How do you stop the AI from inventing food or numbers?** JSON schema, strict checks, rejecting items not in the user's text, and nutrition always comes from the catalog or real databases, never from the AI.
- **Why does the user bring their own key?** No server costs, a free tier is enough for one person, and the key stays on their phone.
- **What if the internet is down?** Known foods still work offline; meals are saved locally and sync later; errors are shown clearly.
- **How is one user's data kept from another?** Firestore rules plus user-ID-scoped paths in the app.
- **Why Riverpod and repositories?** Screens stay simple, and tests and demos swap Firestore for in-memory data with one switch.
- **Why Egyptian food?** Popular apps don't know baladi bread, koshary or taameya portions; this is SmartPlate's main difference.

---

## 14. How to run it

```
flutter pub get
flutter run -t lib/main_dev.dart     # demo mode, no accounts or internet needed
flutter run -t lib/main.dart         # production, needs Firebase setup
flutter test                         # all tests
flutter build apk --release          # signed APK (needs android/key.properties)
```
