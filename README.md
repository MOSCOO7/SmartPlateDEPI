# SmartPlate

**SmartPlate** is a bilingual (**Arabic RTL** and **English LTR**) AI-driven nutrition and calorie-tracking mobile app built with **Flutter**, **Firebase**, and **Google Gemini** for the **DEPI (Digital Egypt Pioneers Initiative)** graduation project.

Unlike generic calorie counters, SmartPlate is built around Egyptian dishes and everyday natural language: users type what they ate in plain Arabic or English (for example, *"رغيفين عيش بلدي و٣ طعمية"* or *"2 eggs and a cup of rice"*), verify quantities from a trusted Egyptian and international food database, preview the impact of a planned meal before eating, and track daily, weekly, and monthly nutrition progress.

---

## Key Features

- **Google Sign-In & Body Profile:** Authenticates with Google via Firebase Auth, calculates **BMI**, **BMR** (Mifflin-St Jeor), **TDEE**, and a safe **daily calorie target** (never below 1,500 kcal for men or 1,200 kcal for women), and stores dietary restrictions (`vegetarian`, `lactose_free`, `gluten_free`, `nut_allergy`, `less_sugar`, or custom notes).
- **Offline-First Meal Parsing + Gemini Fallback:** An instant, zero-cost offline rule parser handles Arabic/English numbers, dual forms (e.g., *رغيفين*), and common portions first; only ambiguous or complex descriptions fall back to **Gemini (`gemini-3.5-flash-lite`)** in strict JSON schema mode.
- **Trusted Nutrition & External Lookup:** Matches foods against a curated 35-item Egyptian Firestore catalog first, then the user's custom foods/recipes, and finally translates unknown foods via Gemini to query **USDA FoodData Central** or **Open Food Facts** (cached per user in Firestore). Gemini never invents calorie numbers.
- **Check Before You Eat:** Projects how a planned meal affects today's remaining calories and target status *before* saving anything.
- **Today, History & Reports:** Live daily macro/calorie ring (`Today`), responsive searchable meal grid (`History`), and 7-day / 30-day charts (`Reports`) built with `fl_chart`.
- **AI Wellness Advice (Swaps):** Three modes—healthier snack swaps, restriction-aware lighter recipes, and daily tips—guarded by a 3-layer safety and dietary-restriction filter.
- **Custom Foods & Homemade Recipes:** Add packaged foods from nutrition labels or multi-ingredient recipes divided into servings, usable offline by name.
- **Bring Your Own Free AI Key:** Users paste their own free Gemini key, which stays encrypted on the phone via `flutter_secure_storage` (Android Keystore / iOS Keychain) and is never saved to Firestore or logs.

---

## Prerequisites & Installation

### 1. Prerequisites
- **Flutter SDK** (Dart `^3.13.5` per `pubspec.yaml`; verified with Flutter `3.50.1` / Dart `3.14.0`)
- **Android Studio / Xcode** and an Android emulator or physical device
- **Node.js** (only if uploading `tools/foods/foods.json` to Firestore)
- **Firebase CLI & FlutterFire CLI** (required only for the production Firebase entry point `lib/main.dart`)

### 2. Clone and Install Dependencies
```powershell
git clone https://github.com/MOSCOO7/SmartPlateDEPI.git
cd SmartPlateDEPI
flutter pub get
```

### 3. Configure Firebase (`flutterfire configure`) — Production Only
If you want to run the production entry point (`lib/main.dart`) against your own Firebase project instead of the demo mode (`lib/main_dev.dart`):

```powershell
# Install and log in to Firebase / FlutterFire CLIs
npm install -g firebase-tools
firebase login
dart pub global activate flutterfire_cli

# Generate lib/firebase_options.dart and platform configs (google-services.json / GoogleService-Info.plist)
flutterfire configure
```

Then in the Firebase Console:
1. Enable **Authentication → Sign-in method → Google**.
2. Register your Android debug/release **SHA-1** and **SHA-256** signing fingerprints under **Project settings → Your apps** (`com.smartplate.smartplate`) so Google Sign-In works (see [issue #23](https://github.com/MOSCOO7/SmartPlateDEPI/issues/23) and [screen_integration.md](docs/screen_integration.md)).
3. Deploy `firestore.rules` and optionally seed the shared `foods` collection using `tools/foods/upload-foods.js`.

---

## How to Get a Free Gemini API Key

SmartPlate uses a **Bring Your Own Key (BYOK)** model so the app stays free to operate and your key never leaves your device except when calling Google directly:

1. Visit **[https://aistudio.google.com/apikey](https://aistudio.google.com/apikey)** and sign in with your Google account.
2. Click **"Create API key"** and copy the generated key (keys start with `AIza` or `AQ.`).
3. Open SmartPlate, go to the **Reports** tab → **AI Key Settings**, paste your key, tap **Save**, and tap **Test key** to verify connectivity.

> **Note:** Without a Gemini key, all non-AI features (onboarding, offline meal logging from the Egyptian catalog, custom foods & recipes, Today, History, and Reports) continue to work normally.

---

## How to Run

### Demo / Development Mode (No Firebase or Internet Required)
```powershell
flutter run -t lib/main_dev.dart
```
Uses in-memory fake repositories and a built-in food catalog—ideal for quick testing and live demos.

### Production Mode (Firebase)
```powershell
flutter run -t lib/main.dart
```
Optional: pass a dedicated USDA FoodData Central key (defaults to `DEMO_KEY`):
```powershell
flutter run -t lib/main.dart --dart-define=USDA_API_KEY=YOUR_USDA_KEY
```

### Verification & Release Build
```powershell
flutter analyze --no-pub --no-fatal-infos
flutter test --no-pub --coverage
flutter devices
flutter test --no-pub integration_test/development_flow_test.dart -d <device-id>
flutter build apk --release   # requires android/key.properties
```

---

## Folder Structure

```text
SmartPlate/
├── lib/
│   ├── main.dart                     # Production entry point (Firebase + Riverpod overrides)
│   ├── main_dev.dart                 # Demo/development entry point (in-memory fake stores)
│   ├── firebase_options.dart         # Generated by `flutterfire configure`
│   ├── app/                          # App shell, Material 3 theme, typography, motion, Arabic/English strings
│   ├── models/                       # Core data models: Food, Portion, Nutrients, Meal, MealItem, UserProfile
│   ├── ui/                           # Top-level shell screens (LoginScreen, HomeScreen)
│   ├── features/                     # Feature screens: splash, onboarding, today, history, log_meal,
│   │                                 #   alternatives (swaps), reports, settings, my_foods
│   ├── widgets/                      # Reusable UI components: nav bar, cards, segmented controls, fl_chart charts
│   ├── ai/                           # Offline RuleMealParser, GeminiMealParser, FoodNameTranslator,
│   │                                 #   WellnessAdvisor, wellness_safety, ApiKeyStore, ApiKeyTester
│   ├── logic/
│   │   ├── auth_service.dart         # Google Sign-In + Firebase Auth + profile transaction
│   │   ├── calculator.dart           # Pure Dart BMI, BMR (Mifflin-St Jeor), TDEE, and calorie target calculator
│   │   ├── api_key_controller.dart   # Riverpod controller for saving, masking, testing, and deleting AI keys
│   │   ├── network/                  # Shared Dio client, Auth/Retry/SafeLogging interceptors, ApiException,
│   │   │                             #   UsdaService, OpenFoodFactsService
│   │   ├── providers/                # Riverpod providers scoped to currentUserIdProvider
│   │   ├── repositories/             # Abstract + Firestore + Fake repositories (profile, meals, foods, customFoods)
│   │   └── services/                 # MealLoggingService, FoodLookupService, food_matcher, DailyNutritionService,
│   │                                 #   NutritionReportsService, RecipeBuilder
│   └── data/                         # Development mock fixtures
├── test/                             # Automated unit, widget, model, network, provider, repository, and service tests
├── integration_test/                 # End-to-end development journey test
├── tools/foods/                      # Curated Egyptian food catalog JSON and Node.js Firestore uploader
├── tool/                             # Live API verification scripts (Gemini, USDA, Open Food Facts)
├── firestore.rules                   # Cloud Firestore security rules
└── docs/                             # Architecture, API, data model, diagrams, testing, and presentation docs
```

---

## Team

Built for the **DEPI (Digital Egypt Pioneers Initiative)** graduation project by:

| Member | Role | Main Contributions |
|---|---|---|
| **Ahmed** | AI, Cloud, Firebase & Release | Firebase project & Google Sign-In, Firestore data model & security rules, shared Egyptian food catalog, offline & Gemini meal parsers, encrypted API key storage & tester, USDA & Open Food Facts food lookup, AI wellness advisor & 3-layer safety rules, custom foods & recipes, GitHub management, signed release APK, API & technical documentation |
| **Mohamed Hesham** | Logic, Networking, State, Integration & QA | Dio networking layer (interceptors, retries, typed errors), body calculator, Riverpod providers & repositories, meal logging, daily nutrition & reports services, screen integration, 20 behaviour & structure diagrams, test plan (59 cases), automated unit/widget/integration tests, bug reports & presentation |
| **Yassin** | UI / UX Design | App visual design, Material 3 theme, colors, typography, bilingual RTL/LTR layout & UI prototype |

---

## Documentation (`/docs`)

Every document in [`/docs`](docs/) is linked below:

### Core Architecture, API & Technical Specification
- [Master AI Project Context (Single-File Reference)](docs/SMARTPLATE_MASTER_AI_CONTEXT.md) — Complete single-file reference covering architecture, data model, all features & code flows, APIs, `firestore.rules`, security, tests, and demo script (ideal for uploading to an AI assistant).
- [Technical Documentation (Markdown)](docs/technical-documentation.md) · [Technical Documentation (PDF)](docs/SmartPlate_Technical_Documentation.pdf) — Unified DEPI technical reference combining architecture, deployment, components, behaviour diagrams, data model, external APIs, security, and testing.
- [External APIs & AI Calls](docs/api.md) — Detailed inputs, outputs, JSON schemas, and error handling for Gemini, USDA FoodData Central, Open Food Facts, and Firebase.
- [Full Project Context](docs/PROJECT_CONTEXT.md) — High-level project summary, feature walkthrough, and Q&A reference.
- [Data Model (Firestore)](docs/data-model.md) — Collections, fields, entity relationships, and access rules summary.
- [Requirements Specification (PDF)](docs/SmartPlate_Requirements.pdf) — Functional (`FR-01`–`FR-29`) and non-functional (`NFR-01`–`NFR-15`) requirements.
- [UI/UX Design Brief](docs/design-brief.md) — Personas, bilingual RTL/LTR rules, screens, and exact UI copy.

### Diagrams
- [Overview Diagrams](docs/diagrams.md) — Architecture, ERD, use cases, and technology stack.
- [Diagram Index](docs/diagrams/README.md) · [Behaviour & Class Diagrams (PDF)](docs/SmartPlate_Behaviour_and_Class_Diagrams.pdf) · [PNG Exports](docs/diagrams/png) ([PR #26](https://github.com/MOSCOO7/SmartPlateDEPI/pull/26))
- [Behaviour Diagrams Source](docs/diagrams/behaviour.md) — Use cases, activity, sequence, and state diagrams (`01`–`11`, `19`–`20`).
- [Structural Diagrams Source](docs/diagrams/structure.md) — Application architecture, class diagram, networking, ERD, dependency flow, and DFDs (`12`–`18`).

### Module & Engineering Notes
- [Body Calculator](docs/calculator.md) — BMI, BMR, TDEE, and daily calorie target formulas.
- [Networking Module](docs/networking.md) — Dio client, interceptors, retry policy, and USDA/Open Food Facts services.
- [Repositories](docs/repositories.md) — Firestore and fake in-memory repository contracts.
- [Meal Logging](docs/meal_logging.md) — Quantity conversion, matching, validation, and meal saving.
- [Daily Nutrition](docs/daily_nutrition.md) — Daily summaries and Check Before You Eat projections.
- [Nutrition Reports](docs/nutrition_reports.md) — 7-day and 30-day aggregation and chart gap handling.
- [Custom Foods & Recipes](docs/custom_foods.md) — Label-based custom foods and multi-ingredient recipe builder (`FR-10`).
- [Screen Integration Notes](docs/screen_integration.md) — Production wiring, dev verification, and Firebase sign-in notes.
- [Integration Notes for Mohamed](docs/notes-for-mohamed.md) — Notes collected while wiring screens to logic and network layers.
- [Final Handover Checklist](docs/FINAL_HANDOVER.md) ([PR #11](https://github.com/MOSCOO7/SmartPlateDEPI/pull/11))

### Testing & Quality Assurance
- [Test Plan](docs/testing/test_plan.md) · [Test Plan & Cases (PDF)](docs/SmartPlate_Test_Plan_and_Cases.pdf) ([PR #7](https://github.com/MOSCOO7/SmartPlateDEPI/pull/7))
- [Test Cases (Markdown)](docs/testing/test_cases.md) · [XLSX](docs/testing/test_cases.xlsx) · [CSV](docs/testing/test_cases.csv)
- [Test Execution Report](docs/testing/test_execution_report.md) — Automated runs, coverage, and real-phone checklist ([Branch](https://github.com/MOSCOO7/SmartPlateDEPI/blob/docs/test-plan-and-cases/docs/testing/test_execution_report.md)).
- [Automated Verification](docs/testing/automated_verification.md) — Automated test suite verification log.
- [Requirements Traceability](docs/testing/requirements_traceability.md) — Mapping between requirements (`FR`/`NFR`) and test cases.
- [Bug Reports](docs/testing/bug_reports.md) · [GitHub Issues](https://github.com/MOSCOO7/SmartPlateDEPI/issues) ([PR #9](https://github.com/MOSCOO7/SmartPlateDEPI/pull/9))

### Presentation
- [Presentation Slides (PPTX)](docs/presentation/SmartPlate_App_Logic_and_Quality.pptx) ([PR #27](https://github.com/MOSCOO7/SmartPlateDEPI/pull/27))
- [Code & Feature Walkthrough (AI Presentation Pack)](docs/presentation/features_code_walkthrough.md)
- [App Logic & Quality Deck Notes](docs/presentation/app_logic_and_quality.md)
- [Speaker Notes](docs/presentation/speaker_notes.md)
- [Live Demo Script](docs/presentation/demo_script.md)
- [Examiner Q&A](docs/presentation/questions_and_answers.md)
