# SmartPlate — Technical Documentation (DEPI Graduation Project)

**Project:** SmartPlate — AI-Driven Bilingual Dietary Health Assistant  
**Stack:** Flutter (Dart 3) · Riverpod 3 · Firebase Auth & Cloud Firestore · Dio 5 · Google Gemini API · USDA FoodData Central · Open Food Facts  
**Team:** Ahmed (AI, Cloud, Firebase & Release) · Mohamed Hesham (Logic, Networking, State, Integration & QA) · Yassin (UI/UX Design)  

---

## Table of Contents

1. [Executive Overview & Technology Stack](#1-executive-overview--technology-stack)
2. [System Architecture & Deployment](#2-system-architecture--deployment)
   - [2.1 High-Level System & Application Architecture](#21-high-level-system--application-architecture)
   - [2.2 Deployment Topology](#22-deployment-topology)
   - [2.3 Dependency Flow & Networking Pipeline](#23-dependency-flow--networking-pipeline)
   - [2.4 Data Flow Diagrams (Context & Level-1)](#24-data-flow-diagrams-context--level-1)
3. [Components & Module Breakdown](#3-components--module-breakdown)
   - [3.1 Domain Models (`lib/models`)](#31-domain-models-libmodels)
   - [3.2 Presentation Layer (`lib/ui`, `lib/features`, `lib/widgets`, `lib/app`)](#32-presentation-layer-libui-libfeatures-libwidgets-libapp)
   - [3.3 AI & Offline Parsing Layer (`lib/ai`)](#33-ai--offline-parsing-layer-libai)
   - [3.4 Business Logic, Networking & Repositories (`lib/logic`)](#34-business-logic-networking--repositories-liblogic)
4. [Behaviour & Core User Flows](#4-behaviour--core-user-flows)
   - [4.1 Use Cases & Authentication](#41-use-cases--authentication)
   - [4.2 Onboarding & Body Calculator](#42-onboarding--body-calculator)
   - [4.3 Meal Logging, Check Before You Eat & State Lifecycle](#43-meal-logging-check-before-you-eat--state-lifecycle)
   - [4.4 External Food Lookup & Dashboard/Report Updates](#44-external-food-lookup--dashboardreport-updates)
   - [4.5 AI Wellness Advice & Secure API Key Management](#45-ai-wellness-advice--secure-api-key-management)
5. [Data Model & Cloud Firestore Schema](#5-data-model--cloud-firestore-schema)
   - [5.1 Entity-Relationship Diagram (ERD)](#51-entity-relationship-diagram-erd)
   - [5.2 Collections & Embedded Structures](#52-collections--embedded-structures)
   - [5.3 Portion & Nutrition Math](#53-portion--nutrition-math)
6. [External APIs & AI Integration](#6-external-apis--ai-integration)
   - [6.1 Shared Dio Client & Interceptors](#61-shared-dio-client--interceptors)
   - [6.2 Google Gemini API Calls](#62-google-gemini-api-calls)
   - [6.3 USDA FoodData Central & Open Food Facts](#63-usda-fooddata-central--open-food-facts)
   - [6.4 Firebase Authentication & Cloud Firestore](#64-firebase-authentication--cloud-firestore)
7. [Security, Privacy & AI Safety](#7-security-privacy--ai-safety)
   - [7.1 Authentication & Account Isolation](#71-authentication--account-isolation)
   - [7.2 Cloud Firestore Security Rules](#72-cloud-firestore-security-rules)
   - [7.3 On-Device Encrypted AI Key Storage (BYOK)](#73-on-device-encrypted-ai-key-storage-byok)
   - [7.4 Three-Layer AI Wellness Safety & Data Minimization](#74-three-layer-ai-wellness-safety--data-minimization)
8. [Testing, Verification & Quality Summary](#8-testing-verification--quality-summary)

---

## 1. Executive Overview & Technology Stack

SmartPlate is a bilingual (**Arabic RTL** and **English LTR**) Flutter mobile application designed for Egyptian dietary habits. Users describe meals in natural Arabic or English, preview accurate calorie and macronutrient breakdowns backed by a curated Egyptian food catalog and verified food databases, check how a meal impacts their daily goal before eating, and review 7-day and 30-day progress charts.

The architecture eliminates backend server maintenance by combining **Firebase** for authentication and user-scoped storage with a **Bring Your Own Key (BYOK)** pattern for **Google Gemini**, keeping all AI keys encrypted on the user's phone.

| Area | Technology | Purpose |
|---|---|---|
| **Mobile Framework** | Flutter (Dart 3, Material 3) | Cross-platform Android & iOS UI with bilingual RTL/LTR support |
| **State Management** | Riverpod 3 (`flutter_riverpod`) | User-scoped reactive streams, dependency injection, and testable fake overrides |
| **Authentication** | Firebase Auth + Google Sign-In | Passwordless Google authentication tied to Firebase UID |
| **Cloud Database** | Cloud Firestore | Real-time sync and offline persistence for profiles, meals, custom foods, and shared catalog |
| **HTTP Networking** | Dio 5 + Custom Interceptors | Timeouts, exponential retries, masked debug logs, and Gemini host-pinned auth |
| **AI Engine** | Google Gemini (`gemini-3.5-flash-lite`) | Structured JSON fallback meal parsing, food name translation, and wellness advice |
| **Nutrition APIs** | USDA FoodData Central, Open Food Facts | Authoritative macro/calorie lookup per 100 g/ml for foods outside the shared catalog |
| **Key Storage** | `flutter_secure_storage` | OS-backed encrypted storage (Android Keystore / iOS Keychain) for the Gemini API key |
| **Visualization** | `fl_chart` | Daily, 7-day, and 30-day nutrition and weight-trend charts |

---

## 2. System Architecture & Deployment

SmartPlate follows a layered client architecture separating UI screens, Riverpod state providers, domain/AI services, repositories, and Dio network transport. Two entry points (`lib/main.dart` for Firebase production and `lib/main_dev.dart` for in-memory demo/testing) share the exact same UI and domain logic by swapping repository implementations at the root `ProviderScope`.

### 2.1 High-Level System & Application Architecture

```mermaid
flowchart LR
    user(["User"])

    subgraph app["SmartPlate Flutter App"]
        direction TB
        ui["UI Screens (lib/ui, lib/features)"]
        logic["Logic (Riverpod providers & services)"]
        ai["AI (Rule parser, Gemini, safety)"]
        repos["Repositories (Firestore / Fake)"]
        dio["Network (Dio client & interceptors)"]
        key[("Secure Storage (Android Keystore / iOS Keychain)")]
        ui --> logic
        logic --> ai
        logic --> repos
        logic --> dio
        ai --> dio
        dio --> key
    end

    subgraph firebase["Firebase"]
        auth["Firebase Auth (Google Sign-In)"]
        db[("Cloud Firestore")]
    end

    subgraph apis["External APIs"]
        gemini["Gemini API"]
        usda["USDA FoodData Central"]
        off["Open Food Facts"]
    end

    user --> ui
    logic --> auth
    repos --> db
    dio --> gemini
    dio --> usda
    dio --> off
```

![Application Architecture](diagrams/png/12.png)

### 2.2 Deployment Topology

SmartPlate runs as a standalone mobile client on Android (and iOS-compatible Flutter target) with zero custom middleware servers. All data persistence communicates directly with Google Cloud Firebase (`smartplate-1dfa5`) over TLS, while AI and external nutrition lookups go directly from the device's `Dio` client to Google Gemini, USDA, and Open Food Facts over HTTPS.

```mermaid
flowchart TB
    subgraph device["User Mobile Device (Android / iOS)"]
        flutter["SmartPlate Flutter Binary (lib/main.dart)"]
        keystore[("Encrypted Keystore / Keychain\n(flutter_secure_storage: ai_api_key_gemini)")]
        cache[("Firestore Local Offline Cache\n(Queued offline writes & cached docs)")]
        flutter <--> keystore
        flutter <--> cache
    end

    subgraph gcp["Firebase Cloud (Project: smartplate-1dfa5)"]
        fauth["Firebase Authentication\n(Google OAuth ID Token Exchange)"]
        firestore[("Cloud Firestore + firestore.rules\n(users, meals, customFoods, foods)")]
    end

    subgraph external["External HTTPS APIs"]
        gemini["generativelanguage.googleapis.com\n(Gemini v1beta REST)"]
        usda["api.nal.usda.gov\n(USDA FoodData Central)"]
        off["world.openfoodfacts.org\n(Open Food Facts)"]
    end

    flutter -- "HTTPS / Google Sign-In" --> fauth
    flutter -- "TLS / gRPC Sync" --> firestore
    flutter -- "HTTPS + x-goog-api-key header" --> gemini
    flutter -- "HTTPS + api_key query" --> usda
    flutter -- "HTTPS + User-Agent" --> off
```

### 2.3 Dependency Flow & Networking Pipeline

Riverpod providers derive state strictly from `currentUserIdProvider` (backed by `authStateProvider`), ensuring that signing out or switching accounts disposes user-scoped navigators and streams immediately. All external HTTP calls share `apiClientProvider`, passing through `AuthInterceptor`, `RetryInterceptor`, and `SafeLoggingInterceptor`.

![Dependency Flow](diagrams/png/16.png)

![Networking Architecture](diagrams/png/14.png)

### 2.4 Data Flow Diagrams (Context & Level-1)

The Context DFD shows the external boundaries (User, Firebase, Gemini, USDA/Open Food Facts), while the Level-1 DFD decomposes SmartPlate into five numbered processes and four data stores (`D1`–`D4`).

![Context-Level DFD](diagrams/png/17.png)

![Level-1 DFD](diagrams/png/18.png)

---

## 3. Components & Module Breakdown

SmartPlate's source tree under `lib/` is organized into clear single-responsibility modules. Domain models remain free of Flutter UI widgets, and repository interfaces decouple business services from Firebase so all core logic runs identically against fake in-memory stores during automated tests and demos.

![Models, Repositories, Services and Providers Class Diagram](diagrams/png/13.png)

### 3.1 Domain Models (`lib/models`)

Immutable Dart classes represent core entities and Firestore serialization without coupling to screens or HTTP transport.

- `UserProfile` (`lib/models/user_profile.dart`): Stores identity (`id`, `displayName`, `email`, `photoUrl`), body metrics (`sex`, `birthDate`, `ageYears`, `heightCm`, `weightKg`, `targetWeightKg`), `activityLevel`, `goal`, `dailyCalorieTarget`, and `restrictions`.
- `Food` & `Portion` (`lib/models/food.dart`): Represents catalog and custom foods with Arabic/English names (`nameEn`, `nameAr`), standard serving (`servingSize`, `servingUnit`), `perServing` nutrients, named `portions`, `verified` flag, and `source`.
- `Nutrients` (`lib/models/nutrients.dart`): Encapsulates `calories`, `proteinG`, `carbsG`, and `fatG` with scaling arithmetic.
- `Meal` & `MealItem` (`lib/models/meal.dart`): Represents a logged meal (`mealType`, `eatenAt`, `date`, `items`, `totals`, `source`) where each `MealItem` snapshots nutrition values at log time so future catalog edits never alter historical records.

### 3.2 Presentation Layer (`lib/ui`, `lib/features`, `lib/widgets`, `lib/app`)

Screens consume Riverpod `AsyncValue` providers and render bilingual (`AppStrings`) Material 3 interfaces supporting both Arabic RTL and English LTR layouts across phone and tablet breakpoints.

- `lib/app/`: `SmartPlateApp`, `app_theme.dart`, `app_typography.dart`, `app_motion.dart`, `app_strings.dart`, `number_format.dart`.
- `lib/ui/`: `LoginScreen` (Google Sign-In) and `HomeScreen` (authenticated shell).
- `lib/features/`: `SplashScreen`, `OnboardingScreen`, `TodayScreen`, `HistoryScreen`, `LogMealSheet` & `MealDetailsSheet`, `AlternativesScreen` (Swaps), `ReportsScreen`, `ApiKeySettingsCard`, `MyFoodsScreen` & `IngredientSheet`.
- `lib/widgets/`: `app_nav.dart`, `app_segmented.dart`, `brand_logo.dart`, `charts.dart` (`fl_chart` daily/weekly/monthly charts), `smart_plate_card.dart`.

### 3.3 AI & Offline Parsing Layer (`lib/ai`)

All natural-language understanding, translation, wellness advice, safety filtering, and key management live in `lib/ai/`, strictly separated from nutrition math so AI never fabricates calorie values.

- `MealParser` & `RuleMealParser` (`meal_parser.dart`, `rule_meal_parser.dart`, `text_normalize.dart`): Runs offline Arabic/English rule parsing first (normalizing `أ/ا`, `ة/ه`, `ى/ي`, Arabic numerals, and duals).
- `GeminiMealParser` & `gemini_json.dart`: Structured JSON-schema fallback when offline rules cannot parse an input, enforcing item-mention checks (`_mentionedIn`).
- `FoodNameTranslator`: Translates unknown food names into standard English database queries (`StandardFoodName`) with `packaged` classification.
- `WellnessAdvisor` & `wellness_safety.dart`: Delivers daily tips, lighter recipes, and snack swaps guarded by pre-flight regex stops, prompt rules, and post-response restriction checks.
- `ApiKeyStore` & `ApiKeyTester`: Encrypted on-device storage, key masking (`AIza••••1234`), format validation, and non-generative key verification.

### 3.4 Business Logic, Networking & Repositories (`lib/logic`)

Services, repositories, and Dio networking live under `lib/logic/` and are wired together via `lib/logic/providers/`.

- `AuthService` (`auth_service.dart`): Coordinates `GoogleSignIn` and `FirebaseAuth` plus initial `users/{uid}` merge transactions.
- `calculator.dart`: Pure Dart functions computing BMI, Mifflin-St Jeor BMR, TDEE activity multipliers, and daily calorie targets with adult safety floors (`1500` kcal male / `1200` kcal female).
- `services/`: `MealLoggingService` (food matching, portion conversion, meal construction/saving), `FoodLookupService` (cache → Gemini translation → USDA/Open Food Facts → `pickBestMatch` → user cache), `DailyNutritionService` (today summary & Check Before You Eat projection), `NutritionReportsService` (7/30-day aggregation with null chart gaps for unlogged days), `RecipeBuilder` (`FR-10` custom foods/recipes).
- `repositories/`: Abstract interfaces plus `Firestore*` and `Fake*` implementations for profiles, meals, shared foods, and custom foods (`CombinedFoodsRepository`).
- `network/`: `ApiClient`, `ApiException`, `AuthInterceptor`, `RetryInterceptor`, `SafeLoggingInterceptor`, `UsdaService`, `OpenFoodFactsService`.

---

## 4. Behaviour & Core User Flows

The following behaviour diagrams (authored by Mohamed Hesham and verified against the integrated codebase) document use cases, activities, sequences, and meal-entry states across the app.

### 4.1 Use Cases & Authentication

Users sign in with Google, configure a profile, log or check meals, review history/reports, manage their personal Gemini key, and request wellness advice.

![Use Cases](diagrams/png/01.png)

![Google Authentication Sequence](diagrams/png/06.png)

### 4.2 Onboarding & Body Calculator

Onboarding validates adult inputs (age 18+, finite positive height/weight), computes BMI, BMR, TDEE, and daily calorie target live, and saves the profile through `ProfileRepository`.

![Onboarding Activity](diagrams/png/02.png)

### 4.3 Meal Logging, Check Before You Eat & State Lifecycle

Meal entry parses text (offline rules first, then Gemini if a key exists), resolves foods and portions, validates nutrition, and either projects the result against today's target (**Check Before You Eat**) or persists the meal on explicit **Save** (reusing the same meal ID on retries).

![Meal Logging Activity](diagrams/png/03.png)

![Check Before Eating Activity](diagrams/png/04.png)

![Meal Calculation and Save Sequence](diagrams/png/07.png)

![Check Before You Eat Sequence](diagrams/png/19.png)

![Meal-Entry State Diagram](diagrams/png/20.png)

### 4.4 External Food Lookup & Dashboard/Report Updates

When a food is absent from the shared catalog, `FoodLookupService` checks user-scoped `customFoods`, translates via Gemini if needed, queries Open Food Facts or USDA, and caches the validated match. Today and Reports subscribe to UID-scoped Firestore streams and leave visual gaps rather than zeros on unlogged days.

![Food Lookup Activity](diagrams/png/05.png)

![Dashboard Update Sequence](diagrams/png/08.png)

![Weekly and Monthly Report Sequence](diagrams/png/09.png)

### 4.5 AI Wellness Advice & Secure API Key Management

Swaps checks `hasAiKeyProvider` and runs local safety screening before invoking Gemini, while `ApiKeySettingsCard` stores keys encrypted on-device and tests them via `ApiKeyTester`.

![AI Wellness Advice Sequence](diagrams/png/10.png)

![Secure API Key Sequence](diagrams/png/11.png)

---

## 5. Data Model & Cloud Firestore Schema

Cloud Firestore organizes all user data under `users/{userId}` (`meals` and `customFoods` subcollections) alongside a top-level read-only `foods` catalog. Every logged `MealItem` stores a copy of the resolved nutrition values so historical logs remain accurate even if catalog entries or custom foods change later.

### 5.1 Entity-Relationship Diagram (ERD)

![Firestore Entity Relationships](diagrams/png/15.png)

### 5.2 Collections & Embedded Structures

```text
users/{userId}                      ← userId == Firebase Auth uid
  ├── meals/{mealId}                ← user's logged meals
  └── customFoods/{foodId}          ← user's custom foods, recipes & cached lookups
foods/{foodId}                      ← shared 35-food Egyptian/common catalog (read-only)
```

| Collection / Type | Key Fields | Notes |
|---|---|---|
| **`users/{userId}`** | `displayName`, `email`, `photoUrl`, `sex`, `birthDate`, `ageYears`, `heightCm`, `weightKg`, `targetWeightKg`, `activityLevel`, `goal`, `dailyCalorieTarget`, `restrictions[]`, `createdAt`, `updatedAt` | `ageYears` records the latest entered age; `targetWeightKg` and `restrictions` support personalized goals and AI safety filtering. |
| **`users/{userId}/meals/{mealId}`** | `mealType` (`breakfast`\|`lunch`\|`dinner`\|`snack`), `eatenAt`, `date` (`YYYY-MM-DD`), `items[]`, `totals` (`{calories, proteinG, carbsG, fatG}`), `source` (`manual`\|`search`\|`ai_photo`), `photoUrl`, `createdAt` | `date` enables fast single-day and range queries; `totals` equals the sum of embedded `items`. |
| **`MealItem` (embedded)** | `foodId`, `name`, `nameAr`, `amount`, `unit` (`g`\|`ml`), `quantity`, `portion` (`{nameAr, nameEn, size}`), `calories`, `proteinG`, `carbsG`, `fatG` | Snapshot of nutrition at save time; preserves both converted `amount` and display `quantity` × `portion`. |
| **`foods/{foodId}`** | `nameEn`, `nameAr`, `servingSize`, `servingUnit` (`g`\|`ml`), `perServing` (`{calories, proteinG, carbsG, fatG}`), `portions[]`, `verified`, `source`, `updatedAt` | Seeded from `tools/foods/foods.json` via `tools/foods/upload-foods.js`. |
| **`users/{userId}/customFoods/{foodId}`** | Same nutrition fields as `Food` (per `100 g/ml`, `verified: false`) plus `source` (`usda`\|`openfoodfacts`\|custom/recipe), `sourceName`, `createdAt` | Document ID uses normalized query text (`/` replaced with `_`) for deterministic cache hits. |

### 5.3 Portion & Nutrition Math

- **Amount calculation:** If logged by named portion, `amount = quantity × portion.size` (e.g., 2 loaves × 90 g = 180 g).
- **Item nutrition:** `nutrient = perServing.nutrient × (amount / servingSize)`. Example: Baladi bread is 240 kcal per 100 g → `240 × 180 / 100 = 432 kcal`.
- **Recipe builder (`FR-10`):** Total weight and nutrients across all ingredients are divided by `servings` (`ml` treated 1:1 with `g` for serving weight), with physical plausibility bounds (`≤ 9.5 kcal/g`, macros `≤` food mass, amount `≤ 2000`).

---

## 6. External APIs & AI Integration

SmartPlate integrates four external services through a unified `Dio` networking client and Firebase SDKs. Complete endpoint specifications, request/response JSON schemas, and error tables are maintained in [`docs/api.md`](api.md).

### 6.1 Shared Dio Client & Interceptors

- **Timeouts:** `15 s` connect, `30 s` receive, `15 s` send (`ApiClient`).
- **`AuthInterceptor`:** Strips pre-existing `x-goog-api-key` headers, attaches the stored Gemini key **only** for `https://generativelanguage.googleapis.com:443`, and sets `followRedirects = false` to prevent credential leakage.
- **`RetryInterceptor`:** Up to 3 exponential retries (`500 ms`, `1 s`, `2 s`) on connection errors, timeouts, and `5xx` responses for `GET`/`HEAD` or explicitly opted-in `POST` calls (`GeminiMealParser`). Never retries `429` or auth failures.
- **`SafeLoggingInterceptor`:** Debug-only logging (`kDebugMode`) that logs host and status code while masking all headers and query parameters (`***MASKED***`) and omitting bodies.

### 6.2 Google Gemini API Calls

| Caller | Endpoint & Mode | Input | Output & Validation | Errors Handled |
|---|---|---|---|---|
| **`GeminiMealParser`** | `POST /v1beta/models/gemini-3.5-flash-lite:generateContent` (JSON schema) | `geminiMealSystemPrompt` + raw meal text | `{status, reason, items[]}`; checks `finishReason == 'STOP'`, bounds quantities (`≤ 3000 g/ml`, `≤ 20` units), rejects unmentioned foods (`_mentionedIn`) | `needsAiKey`, `invalidKey`, `rateLimited`, `noInternet`, `notFood`, `unsure`, `aiError` |
| **`FoodNameTranslator`** | `POST .../models/gemini-3.5-flash-lite:generateContent` (`askGeminiJson`) | Food name (Arabic/English) | `{known, packaged, name}`; validates Latin characters and `≤ 80` chars | `ApiException.fromDio` + `badAiAnswer` (falls back to raw English if no key) |
| **`WellnessAdvisor`** | `POST .../models/gemini-3.5-flash-lite:generateContent` (`askGeminiJson`) | Language, safe goal, restrictions, request (no PII) | `{status, title, text, ingredients[], steps[], foods[]}`; validates required arrays & `breaksRestrictions` | `SafetyStop` (`medical`, `tooLittleFood`, `offTopic`), `badAiAnswer`, `ApiException` |
| **`ApiKeyTester`** | `GET /v1beta/models?pageSize=1` (explicit header) | Trimmed key in `x-goog-api-key` | HTTP `200` → `KeyTestResult.works` | `invalidKey`, `notAllowed`, `rateLimited`, `noInternet`, `unknownError` |

### 6.3 USDA FoodData Central & Open Food Facts

- **USDA (`UsdaService`):** `GET https://api.nal.usda.gov/fdc/v1/foods/search` with `query`, `pageSize` (1–50), and `api_key` (`USDA_API_KEY` dart-define or `'DEMO_KEY'`). Extracts nutrient IDs `1008`/`2048`/`2047` (kcal), `1003` (protein), `1005` (carbs), and `1004` (fat).
- **Open Food Facts (`OpenFoodFactsService`):** `GET https://world.openfoodfacts.org/cgi/search.pl` with `search_terms`, `json=1`, `User-Agent: SmartPlateDEPI/1.0`, reading `nutriments` (`*_100g`). Used first for `packaged: true` queries before falling back to USDA.
- **Validation & Matching (`FoodCandidate` + `pickBestMatch`):** Rejects candidates with `calories < 0 || > 910` or macros `< 0 || > 100`, enforces word-token and comma-segment exactness to avoid false positives, and caches accepted matches in `users/{uid}/customFoods`.

### 6.4 Firebase Authentication & Cloud Firestore

- **Authentication:** `AuthService.signInWithGoogle()` obtains a Google ID token via `GoogleSignIn.instance.authenticate()`, signs into Firebase via `FirebaseAuth.signInWithCredential()`, and merges account basics (`displayName`, `email`, `photoUrl`, `createdAt`, `updatedAt`) inside a Firestore transaction.
- **Persistence:** UID-scoped Firestore repositories read/write profiles, meals, and custom foods with built-in offline caching and automatic sync.

---

## 7. Security, Privacy & AI Safety

SmartPlate enforces defence-in-depth across identity, cloud storage rules, local key encryption, network transport, and AI prompt/response safety.

### 7.1 Authentication & Account Isolation

- All cloud operations require an authenticated Firebase `User` (`request.auth != null`).
- In the Flutter client, `currentUserIdProvider` drives all profile, meal, and custom-food providers; `_UserSession` is keyed by UID so signing out disposes user-scoped routes and prevents account B from viewing cached UI state belonging to account A.

### 7.2 Cloud Firestore Security Rules

Defined in [`firestore.rules`](../firestore.rules):

- **Default deny:** Any unmatched path is rejected automatically.
- **Strict owner isolation (`isOwner(userId)`):** Requires `request.auth != null && request.auth.uid == userId`. Applies explicitly to:
  - `users/{userId}` (`allow read, write: if isOwner(userId)`)
  - `users/{userId}/meals/{mealId}` (`allow read, write: if isOwner(userId)`)
  - `users/{userId}/customFoods/{foodId}` (`allow read, write: if isOwner(userId)`)
- **Read-only shared food catalog (`foods/{foodId}`):** `allow read: if isSignedIn(); allow write: if false;` — any signed-in user can read the catalog, while client writes are forbidden (updates happen only via Firebase Console or Admin SDK in `tools/foods/upload-foods.js`).

### 7.3 On-Device Encrypted AI Key Storage (BYOK)

- **Encrypted local-only storage:** `ApiKeyStore` (`lib/ai/api_key_store.dart`) stores the user's Gemini API key exclusively on the mobile device using `flutter_secure_storage` (backed by **Android Keystore** / **iOS Keychain**) under slot `ai_api_key_gemini`.
- **Never on our servers:** The key is **never** written to Cloud Firestore, analytics, crash reports, error messages (`KeyFormatException.toString()` omits the key), or debug logs (`SafeLoggingInterceptor` masks all headers and omits bodies).
- **Masked UI display:** `ApiKeySettings` only exposes `maskApiKey(key)` (e.g., `AIza••••1234`) to the UI; the raw key is read only transiently inside `AuthInterceptor` or `ApiKeyTester`.
- **Transport pinning:** `AuthInterceptor` attaches `x-goog-api-key` **only** to `https://generativelanguage.googleapis.com:443` with `followRedirects = false` and strips the header before forwarding requests to USDA, Open Food Facts, or any other host.

### 7.4 Three-Layer AI Wellness Safety & Data Minimization

- **Data minimization:** `buildAdviceInput()` strips PII—never sending the user's name, email, weight, or birth date to Gemini—passing only answer language, generalized goal (under-18 users never receive weight-loss framing), dietary restrictions, and the user's request.
- **Layer 1 (Pre-flight local filter):** `checkUserText()` blocks medical queries, pregnancy/medication questions, eating-disorder signals, and `< 1200 kcal/day` requests before any API call, returning fixed team-authored bilingual messages (`SafetyStop`).
- **Layer 2 (System prompt rules):** `_safetyRules` instructs Gemini never to diagnose, prescribe, shame, or violate restrictions, and to treat user input strictly as data.
- **Layer 3 (Post-response enforcement):** `WellnessAdvisor` validates JSON schema fields and runs `breaksRestrictions(foods, profile.restrictions)` to reject any suggestion containing forbidden allergens or restricted ingredients.

---

## 8. Testing, Verification & Quality Summary

SmartPlate pairs automated unit, widget, and integration tests with a 59-case requirements-traceable test plan, live API smoke scripts, and documented defect tracking.

- **Automated Test Suite:** **391 passing tests** across unit, widget, and integration suites (`test/` and `integration_test/development_flow_test.dart`) as of 8 December 2026, with **0 analyzer errors or warnings** (`flutter analyze --no-pub --no-fatal-infos`).
- **Code Coverage:** **78.96%** line coverage across 68 measured files (3,558 / 4,506 lines) at the 6 December 2026 acceptance run, including **100%** (38/38 lines) in `calculator.dart` and **94.97%** (302/318 lines) across the four core nutrition calculation modules (`calculator`, `meal_logging`, `daily_nutrition`, `nutrition_reports`).
- **End-to-End Integration:** `integration_test/development_flow_test.dart` exercises onboarding (2,259 kcal worked example), meal logging (377.5 kcal), Check Before You Eat (+130 kcal projection), History search/detail, 7/30-day Reports, and missing-key/Arabic RTL checks on Pixel 6 (`emulator-5554`).
- **Test Plan & Traceability:** 59 test cases mapped to all 29 functional (`FR-01`–`FR-29`) and 15 non-functional (`NFR-01`–`NFR-15`) requirements in [`docs/testing/`](testing/test_plan.md) and [`docs/SmartPlate_Test_Plan_and_Cases.pdf`](SmartPlate_Test_Plan_and_Cases.pdf).
- **Defect Tracking & Remaining Live Gates:** 12 of 13 logged defects (`SP-001`–`SP-013`) are resolved and verified ([`docs/testing/bug_reports.md`](testing/bug_reports.md)). The remaining open item (`SP-011` / GitHub issue #23) is registering the debug build's SHA-1/SHA-256 fingerprint in Firebase Console to complete live two-account, offline-sync, and real-device verification.
