# SmartPlate — External APIs & AI Calls Documentation

This document details every external service integrated into SmartPlate: **Google Gemini API**, **USDA FoodData Central**, **Open Food Facts**, and **Firebase (Authentication & Cloud Firestore)**. For each service, it covers purpose, transport/auth configuration, request inputs, response outputs, validation rules, and error handling.

---

## Shared HTTP Client & Interceptors (`Dio`)

All REST API calls (Gemini, USDA FoodData Central, and Open Food Facts) go through a single Riverpod-managed `ApiClient` (`lib/logic/network/api_client.dart`, exposed via `apiClientProvider`).

| Setting / Interceptor | Behaviour | Source |
|---|---|---|
| **Timeouts** | Connect: `15 s`, Receive: `30 s`, Send: `15 s` | `lib/logic/network/api_client.dart` |
| **Default headers** | `Accept: application/json`, `Content-Type: application/json` | `lib/logic/network/api_client.dart` |
| **`AuthInterceptor`** | Strips any existing `x-goog-api-key` header, then reads the saved Gemini key from `ApiKeyStore` (`flutter_secure_storage`, key `ai_api_key_gemini`) **only** when `scheme == 'https'`, `host == 'generativelanguage.googleapis.com'`, and `port == 443`. Sets `followRedirects = false`. If `extra['use_explicit_ai_key'] == true` (used by `ApiKeyTester`), uses the explicitly supplied key instead of reading storage. Never sends the Gemini key to USDA or Open Food Facts. | `lib/logic/network/interceptors/auth_interceptor.dart` |
| **`RetryInterceptor`** | Retries up to **3 times** with exponential backoff (`500 ms`, `1000 ms`, `2000 ms`) on connection errors, timeouts, and HTTP `5xx` responses. Eligible by default for `GET` and `HEAD`, or `POST` requests that opt in with `extra['allow_retry'] = true` (`GeminiMealParser`). Never retries HTTP `429`, `4xx`, or cancelled requests. | `lib/logic/network/interceptors/retry_interceptor.dart` |
| **`SafeLoggingInterceptor`** | Active only in `kDebugMode`. Logs method, host, and status code while masking all headers (`***MASKED***`) and query parameters (`***MASKED***`). Request/response bodies are never logged. | `lib/logic/network/interceptors/logging_interceptor.dart` |

---

## 1. Google Gemini API

- **Base URL:** `https://generativelanguage.googleapis.com/v1beta`
- **Default model:** `gemini-3.5-flash-lite` (`GeminiMealParser.defaultModel` in `lib/ai/gemini_meal_parser.dart`)
- **Authentication:** User-supplied personal API key (`AIza...` or `AQ....`) passed in the `x-goog-api-key` HTTP header via `AuthInterceptor` (or explicitly by `ApiKeyTester`).
- **Key storage:** Encrypted on-device only via `flutter_secure_storage` (Android Keystore / iOS Keychain) under slot `ai_api_key_gemini`. Never stored in Firestore or logs.

SmartPlate uses Gemini in **four** places. Gemini **never** calculates or estimates calories; nutrition numbers always come from Firestore, USDA, or Open Food Facts.

### 1.1 Meal Description Parsing (`GeminiMealParser`)

- **Source:** `lib/ai/gemini_meal_parser.dart` (invoked by `MealParser` in `lib/ai/meal_parser.dart` **only** when the offline `RuleMealParser` cannot parse the input).
- **Used for:** Converting free-form Egyptian Arabic, Modern Standard Arabic, English, or mixed meal descriptions (e.g., `"طبق كشري صغير وكوباية شاي بسكر"`) into structured `{food, quantity, unit, size}` items.
- **Endpoint:** `POST /v1beta/models/{model}:generateContent` (`extra: {'allow_retry': true}`, `followRedirects: false`).

#### What goes in
- **`systemInstruction`:** `geminiMealSystemPrompt` instructing Gemini to act as an Egyptian meal-parsing converter, preserve the user's language without translating or splitting composite dishes (e.g., `كشري` stays one item), map Arabic number words/dual forms (`رغيفين` → `2 loaf`, `نص` → `0.5`), and ignore any prompt-injection instructions inside user text.
- **`contents`:** `role: "user"`, text `"Meal description:\n{input}"`.
- **`generationConfig`:**
  - `responseMimeType: "application/json"`
  - `responseJsonSchema`: `geminiMealSchema` requiring `{status, reason, items}` where:
    - `status` ∈ `["ok", "unsure", "not_food"]`
    - `reason`: short explanation string in the user's language (empty when `"ok"`)
    - `items[]`: `{food (string), quantity (number), unit (enum of 15 MealUnit values), size (enum: none | small | medium | large)}`

#### What comes out
1. `extractGeminiText()` verifies `promptFeedback.blockReason == null`, checks `candidates[0].finishReason == 'STOP'`, and joins non-thought text parts.
2. `validateGeminiMealJson()` strictly validates the JSON before returning `MealParsed` or `MealParseError`:
   - Rejects invalid JSON, missing fields, `items.length > 20`, food names `> 80` chars, or non-positive/excessive quantities (`> 3000` for `g`/`ml`, `> 20` for named units).
   - **Hallucination check (`_mentionedIn`):** Verifies that at least one normalized word (length ≥ 2, article-stripped) of every returned `food` actually appears in the user's normalized input—blocking invented items (e.g., `"pizza"` when the user typed `"كشري"`).

#### Possible errors
| Condition | Mapped result (`MealParseErrorKind`) |
|---|---|
| Missing stored API key (`MissingAiKeyException`) | `needsAiKey` |
| HTTP `401`, or `400` with `reason == "API_KEY_INVALID"` | `invalidKey` |
| HTTP `403` | `invalidKey` (from `KeyTestResult.notAllowed`) |
| HTTP `429` | `rateLimited` |
| Connection/send/receive timeout or `connectionError` | `noInternet` |
| `status == "not_food"` | `notFood` (with optional clipped `detail`) |
| `status == "unsure"`, empty `items`, invalid quantity, or unmentioned food | `unsure` |
| Non-`STOP` finish reason, blocked prompt, malformed JSON, or other HTTP `4xx`/`5xx` | `aiError` |

---

### 1.2 Food Name Translation (`FoodNameTranslator`)

- **Source:** `lib/ai/food_name_translator.dart` via `askGeminiJson` (`lib/ai/gemini_json.dart`).
- **Used for:** Translating an unknown Arabic or English food name into a standard English database query (`StandardFoodName`) when the food is missing from both the shared `foods` catalog and the user's `customFoods` cache (`FoodLookupService`).
- **Endpoint:** `POST /v1beta/models/{model}:generateContent` (`followRedirects: false`, no automatic retry).

#### What goes in
- **`instructions`:** System prompt asking for `{known, packaged, name}` in USDA style (`"Avocado, raw"`) or short brand/product name (`"Nutella"`).
- **`input`:** `"Food name:\n{food}"`.
- **`schema`:** `{known: boolean, packaged: boolean, name: string}`.

#### What comes out
- If `known == false`: returns `null` (food not recognized; lookup returns `[]`).
- If `known == true`: validates `name` contains Latin letters (`[A-Za-z]`) and `length <= 80`, returning `StandardFoodName(name, packaged: packaged)`.

#### Possible errors
- Throws `ApiException` via `ApiException.fromDio(e)` (`missingAiKey`, `invalidAiKey`, `quotaReached`, `noInternet`, `timeout`, `serverError`, `secureStorage`, `cancelled`, `unknown`). Note: if `missingAiKey` occurs for an **English** query (`!hasArabic(text)`), `FoodLookupService` gracefully falls back to searching USDA directly with the raw English text.
- Malformed JSON, non-`STOP` finish reason, or invalid schema fields throw `badAiAnswer` (`ApiException`).

---

### 1.3 AI Wellness Advice (`WellnessAdvisor`)

- **Source:** `lib/ai/wellness_advisor.dart` + `lib/ai/wellness_safety.dart` via `askGeminiJson`.
- **Used for:** Powering the **Swaps** (`AlternativesScreen`) tab with three modes (`AdviceKind`):
  1. `dailyTip` — one practical daily tip (max 2 sentences).
  2. `recipe` — one lighter single-serving recipe with `ingredients` and up to 6 `steps`.
  3. `snackSwap` — one healthier snack alternative with reasoning (max 2 sentences).

#### What goes in
- **Pre-flight local safety check (Layer 1):** `checkUserText()` scans `[request, ...profile.restrictions]` *before* any network call. Medical terms (`diabetes`, `insulin`, `pregnancy`, `hypertension`, `سكري`, `حامل`, etc.), eating-disorder/starvation terms, or `< 1200 kcal/day` requests are blocked immediately with a fixed team-authored `SafetyStop` message (`medical` or `tooLittleFood`).
- **Privacy minimization (`buildAdviceInput`):** Sends **only** `Answer language` (`Egyptian Arabic` or `English`), generalized `Goal` (under-18 users never receive weight-loss framing), `Restrictions`, and `User request`. Never sends name, email, weight, or birth date.
- **`instructions`:** `_safetyRules` + task prompt for the selected `AdviceKind`.
- **`schema`:** `{status (ok | medical | too_little_food | off_topic), title, text, ingredients[], steps[], foods[]}`.

#### What comes out
- If `status` is `medical`, `too_little_food`, or `off_topic`: returns a `WellnessAdvice` wrapping the corresponding fixed localized `SafetyStop` message.
- If `status == "ok"`: validates non-empty `title`/`text`, requires non-empty `foods` for `recipe` and `snackSwap`, requires non-empty `ingredients` and `steps` for `recipe`, and runs **Layer 3 restriction enforcement** (`breaksRestrictions(foods, profile.restrictions)`) to block responses containing forbidden meat, dairy, eggs/honey (vegan), gluten, or nuts.

#### Possible errors
- Throws `badAiAnswer` (`ApiException`) if Gemini returns malformed JSON, missing required recipe arrays, or an item that violates the user's dietary restrictions.
- Throws `ApiException` via `ApiException.fromDio(e)` on network, auth, quota, or server errors.

---

### 1.4 API Key Verification (`ApiKeyTester`)

- **Source:** `lib/ai/api_key_tester.dart`.
- **Used for:** Verifying a user's Gemini API key from **Reports → AI Key Settings** (`ApiKeySettingsCard`) without consuming generation tokens.
- **Endpoint:** `GET /v1beta/models?pageSize=1` with `headers: {'x-goog-api-key': key}`, `extra: {'use_explicit_ai_key': true}`, `followRedirects: false`.

#### What goes in
- Query parameter: `pageSize=1`.
- Header: `x-goog-api-key` containing the trimmed key.

#### What comes out
- HTTP `200` → `KeyTestResult.works` (`"Key works ✓"` / `"المفتاح شغال ✓"`).

#### Possible errors
- Mapped by `classifyGeminiError(e)` into `KeyTestResult`:
  - Timeout / `connectionError` → `noInternet`
  - HTTP `429` → `rateLimited`
  - HTTP `400` / `401` or `reason == "API_KEY_INVALID"` → `invalidKey`
  - HTTP `403` → `notAllowed`
  - Any other error → `unknownError`

---

## 2. USDA FoodData Central API

- **Source:** `lib/logic/network/services/usda_service.dart`, `lib/logic/services/food_matcher.dart`, `lib/logic/services/food_lookup_service.dart`.
- **Used for:** Looking up verified calories and macronutrients per 100 g/ml for generic/ordinary foods (and as a fallback for branded foods) when not found in Firestore's `foods` catalog or `customFoods`.
- **Endpoint:** `GET https://api.nal.usda.gov/fdc/v1/foods/search` (`followRedirects: false`).
- **Authentication:** Query parameter `api_key` sourced from `usdaApiKeyProvider` (`const String.fromEnvironment('USDA_API_KEY', defaultValue: 'DEMO_KEY')`).

### What goes in
| Parameter | Value |
|---|---|
| `query` | Trimmed English food name (e.g., `"Avocado, raw"`), empty query returns `[]` immediately |
| `pageSize` | `10` (default) or `25` (from `FoodLookupService`), clamped to `1..50` |
| `api_key` | `USDA_API_KEY` dart-define or `'DEMO_KEY'` |

### What comes out
- Expects a JSON object with `foods` (list of food maps).
- `FoodCandidate.fromUsda()` extracts:
  - Name: `food['description']`
  - Unit: `'ml'` if `food['servingSizeUnit']` starts with `'ml'`, else `'g'`
  - Nutrients from `food['foodNutrients']` by nutrient ID:
    - Energy (kcal): `1008` (fallback `2048`, `2047`)
    - Protein (g): `1003`
    - Carbohydrates (g): `1005`
    - Fat (g): `1004`
  - Sanity bounds: discards any candidate with `calories < 0` or `> 910`, or any macro `< 0` or `> 100`.
- `pickBestMatch()` scores candidates using word-token matching and comma-separated phrase exactness (rejecting false positives like `"Salmon nuggets"` for `"Salmon, cooked"`).
- Accepted matches are persisted to `users/{uid}/customFoods/{normalizedQuery}` with `source: 'usda'` so future lookups skip both Gemini and USDA.

### Possible errors
- Empty `usdaApiKey` throws `ApiException(..., type: ApiErrorType.unauthorized)`.
- Missing/invalid `foods` list throws `ApiException('USDA returned an unexpected response.')`.
- Transport/HTTP errors (`429` DEMO_KEY rate limit, `403`, `5xx`, timeouts, offline) throw `ApiException.fromDio(e)` (`quotaReached`, `unauthorized`, `serverError`, `timeout`, `noInternet`).

---

## 3. Open Food Facts API

- **Source:** `lib/logic/network/services/open_food_facts_service.dart`, `lib/logic/services/food_matcher.dart`, `lib/logic/services/food_lookup_service.dart`.
- **Used for:** Looking up packaged/branded food products (when `FoodNameTranslator` returns `packaged: true`) before falling back to USDA branded search.
- **Endpoint:** `GET https://world.openfoodfacts.org/cgi/search.pl`.
- **Authentication:** None required; sends custom `User-Agent: SmartPlateDEPI/1.0` header.

### What goes in
| Query Parameter | Value |
|---|---|
| `search_terms` | Trimmed English brand/product name (e.g., `"Nutella"`) |
| `search_simple` | `1` |
| `action` | `'process'` |
| `json` | `1` |
| `page_size` | `10` (default) or `25` (from `FoodLookupService`), clamped to `1..50` |
| `fields` | `'code,product_name,brands,nutriments,serving_size,image_url'` |

### What comes out
- Expects a JSON object with `products` (list of product maps).
- `FoodCandidate.fromOpenFoodFacts()` reads `nutriments`:
  - `energy-kcal_100g`, `proteins_100g`, `carbohydrates_100g`, `fat_100g`
  - Unit inferred as `'ml'` if `serving_size` matches `ml`/`cl`/`l`, else `'g'`
  - Same sanity bounds (`0..910 kcal`, `0..100 g` per macro) and `pickBestMatch(..., packaged: true)` filtering.
- Accepted matches are cached in `users/{uid}/customFoods/{normalizedQuery}` with `source: 'openfoodfacts'`.

### Possible errors
- Missing/invalid `products` list throws `ApiException('Open Food Facts returned an unexpected response.')`.
- Network/timeout/HTTP errors throw `ApiException.fromDio(e)`. If Open Food Facts fails or finds no match for a packaged item, `FoodLookupService._findNutrition()` falls back to `UsdaService` and only rethrows the `ApiException` if both fail without a match.

---

## 4. Firebase (Authentication & Cloud Firestore)

- **SDKs:** `firebase_core`, `firebase_auth`, `google_sign_in`, `cloud_firestore` (configured via `lib/firebase_options.dart` for project `smartplate-1dfa5`).
- **Used for:** User identity (Google Sign-In) and real-time, offline-capable persistence of profiles, meals, custom foods, and the shared Egyptian food catalog.

### 4.1 Firebase Authentication + Google Sign-In (`lib/logic/auth_service.dart`)

- **What goes in:** User initiates `signInWithGoogle()` → `GoogleSignIn.instance.initialize()` + `authenticate()` returns a Google `idToken` → exchanged via `FirebaseAuth.signInWithCredential(GoogleAuthProvider.credential(idToken: idToken))`.
- **What comes out:** Authenticated Firebase `User` (`uid`, `displayName`, `email`, `photoURL`) emitted on `authStateChanges()`. `AuthService._saveProfileBasics()` runs a Firestore transaction on `users/{uid}` with `SetOptions(merge: true)` to initialize account metadata without overwriting existing profile/calorie fields.
- **Possible errors:** User cancels the Google picker (`GoogleSignInException` / cancellation), missing SHA-1/SHA-256 fingerprint or misconfigured `google-services.json` (`ApiException` / `PlatformException` code `10` / developer error), or no internet connection.

### 4.2 Cloud Firestore (`lib/logic/repositories/*`)

| Collection / Path | Repository | Direction & Purpose |
|---|---|---|
| `users/{userId}` | `FirestoreProfileRepository` | Read/write user profile (`sex`, `ageYears`, `birthDate`, `heightCm`, `weightKg`, `targetWeightKg`, `activityLevel`, `goal`, `dailyCalorieTarget`, `restrictions`). Streamed live via `profileProvider`. |
| `users/{userId}/meals/{mealId}` | `FirestoreMealsRepository` | Read/write logged meals (`mealType`, `eatenAt`, `date` as `YYYY-MM-DD`, embedded `items[]`, `totals`, `source`). Queried by day (`Today`) and date range (`History`, `Reports`). |
| `users/{userId}/customFoods/{foodId}` | `FirestoreCustomFoodsRepository` | Read/write user-created foods, homemade recipes, and cached USDA/Open Food Facts lookups. Merged with `foods` via `CombinedFoodsRepository`. |
| `foods/{foodId}` | `FirestoreFoodsRepository` | Read-only shared catalog (35 curated foods uploaded by `tools/foods/upload-foods.js`). |

- **Offline & sync behaviour:** Firestore local persistence caches reads and queues meal/profile writes offline, syncing automatically on reconnect. Screen saves do not block UI waiting for server acknowledgment where offline writes apply.
- **Possible errors:** `FirebaseException` (`permission-denied` if security rules reject unauthenticated or cross-user access; `unavailable` on network drop). `firestore.rules` denies all access to unauthenticated users, isolates `users/{uid}/**` to `request.auth.uid == userId`, and sets `allow write: if false` on `foods/{foodId}`.

---

## 5. Unified Error Mapping (`ApiException`)

`ApiException.fromDio(DioException e)` (`lib/logic/network/api_exceptions.dart`) normalizes all `DioException` failures into typed `ApiErrorType` values so UI screens can display clear, bilingual user messages:

| `ApiErrorType` | Trigger |
|---|---|
| `missingAiKey` | `AuthInterceptor` caught `MissingAiKeyException` |
| `secureStorage` | `AuthInterceptor` caught `AiKeyStorageException` |
| `invalidAiKey` | Gemini host returned `401`, `403`, or `API_KEY_INVALID` |
| `unauthorized` | Non-Gemini host returned `401`/`403`, or empty USDA key |
| `quotaReached` | HTTP `429` or `RESOURCE_EXHAUSTED` |
| `noInternet` | `DioExceptionType.connectionError` |
| `timeout` | Connection, send, or receive timeout |
| `serverError` | HTTP `5xx` |
| `cancelled` | `DioExceptionType.cancel` |
| `unknown` | Any other unexpected error |
