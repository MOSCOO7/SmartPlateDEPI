# Structural diagrams

## 12. Application architecture

Both entry points create one provider scope and share the navigation shell. The debug entry point substitutes fake repositories.

```mermaid
flowchart TB
    P["main.dart<br/>Firebase.initializeApp"] --> Scope["ProviderScope"]
    D["main_dev.dart<br/>debug-only fake overrides"] --> Scope
    Scope --> App["SmartPlateApp"]
    App --> Splash["SplashScreen"]
    App --> Login["LoginScreen"]
    App --> Setup["OnboardingScreen"]
    App --> User["_UserSession keyed navigator"]
    User --> Shell["_AppShell and IndexedStack"]
    Shell --> Today["TodayScreen"]
    Shell --> Hist["HistoryScreen"]
    Shell --> Alt["AlternativesScreen"]
    Shell --> Report["ReportsScreen and ApiKeySettingsCard"]
    Shell --> Log["LogMealScreen"]
    Today & Hist & Alt & Report & Log & Setup --> RP["Riverpod providers"]
    RP --> Data["Firestore or fake repositories"]
    RP --> Logic["Calculator, nutrition and AI services"]
    Data --> DB[("Cloud Firestore for production")]
    Logic --> Apps["Gemini, USDA and Open Food Facts"]
    RP -. Error states .-> App
```

## 13. Models, repositories, services and providers

Riverpod declarations depend on the interfaces and services. Firebase and fake implementations preserve the repository contract and share the model types.

```mermaid
classDiagram
    direction LR
    class ProfileRepository {
        <<interface>>
        +watchProfile(userId)
        +saveProfile(profile)
    }
    class MealsRepository {
        <<interface>>
        +watchMealsForDay(userId, day)
        +watchMealsForRange(userId, start, end)
        +addMeal(userId, meal)
    }
    class FoodsRepository {
        <<abstract>>
        +getFood(foodId)
        +getFoods()
    }
    class MealLoggingService {
        +resolveFood(item)
        +buildMeal(parsedItems, type)
        +saveMeal(userId, meal)
    }
    class DailyNutritionService {
        +summarize(meals, target)
        +checkCalories(consumedCalories, plannedCalories, target)
    }
    class NutritionReportsService {
        +startDateFor(period, endDate)
        +generate(period, meals, target, endDate)
    }
    ProfileRepository <|.. FirestoreProfileRepository
    ProfileRepository <|.. FakeProfileRepository
    MealsRepository <|.. FirestoreMealsRepository
    MealsRepository <|.. FakeMealsRepository
    FoodsRepository <|-- FirestoreFoodsRepository
    FoodsRepository <|-- FakeFoodsRepository
    class UserProfile {
        +int ageYears
        +double targetWeightKg
        +ageForProfile(today)
    }
    ProfileRepository ..> UserProfile
    MealsRepository ..> Meal
    FoodsRepository ..> Food
    Meal "1" *-- "1..*" MealItem
    MealItem --> Nutrients
    Food --> Nutrients
    MealItem ..> Food
    MealLoggingService --> FoodsRepository
    MealLoggingService --> MealsRepository
    DailyNutritionService ..> Meal
    NutritionReportsService ..> Meal
    profileProvider ..> ProfileRepository
    mealLoggingServiceProvider ..> MealLoggingService
    dailyNutritionSummaryProvider ..> DailyNutritionService
    nutritionReportProvider ..> NutritionReportsService
```

## 14. Networking architecture

The shared Dio client applies timeouts, bounded retries and debug-safe logging. The authentication interceptor restricts key attachment to supported HTTPS Gemini requests.

```mermaid
flowchart LR
    G["ApiKeyTester, GeminiMealParser,<br/>WellnessAdvisor, FoodNameTranslator"]
    F["UsdaService and OpenFoodFactsService"]
    G & F --> P["apiClientProvider"] --> Dio["ApiClient and Dio"]
    Dio --> A["AuthInterceptor"]
    S["ApiKeyStore<br/>FlutterSecureStorage"] --> A
    A --> R["RetryInterceptor"]
    R --> L["SafeLoggingInterceptor"]
    L --> AI["Gemini HTTPS"]
    L --> Nut["USDA and Open Food Facts HTTPS"]
    AI & Nut -. Transport or HTTP failure .-> E["ApiException.fromDio<br/>or KeyTestResult"]
```

## 15. Firestore entity relationships

Meal items contain a nutrition snapshot and can retain a food ID. The existing Firebase rules limit profile, meal and custom food access to the matching UID and protect shared foods from client writes.

```mermaid
erDiagram
    USER_PROFILE ||--o{ MEAL : owns
    USER_PROFILE ||--o{ CUSTOM_FOOD : owns
    MEAL ||--|{ MEAL_ITEM : embeds
    FOOD o|..o{ MEAL_ITEM : optional_shared_origin
    CUSTOM_FOOD o|..o{ MEAL_ITEM : optional_custom_origin
    USER_PROFILE {
        string userId PK
        int ageYears
        timestamp birthDate
        number heightCm
        number weightKg
        number targetWeightKg
        string goal
        number dailyCalorieTarget
        array restrictions
    }
    MEAL {
        string mealId PK
        string mealType
        timestamp eatenAt
        string date
        array items
        map totals
    }
    MEAL_ITEM {
        string foodId
        string name
        number amount
        string unit
        map portion
        number calories
    }
    FOOD {
        string foodId PK
        string nameEn
        string nameAr
        number servingSize
        string servingUnit
        map perServing
    }
    CUSTOM_FOOD {
        string foodId PK
        string nameEn
        string nameAr
        map perServing
        string source
        string sourceName
    }
```

## 16. Dependency flow

User scope determines the active data queries. Derived providers combine repository and service results and pass loading, errors and data to the screens.

```mermaid
flowchart LR
    A["authStateProvider"] --> U["currentUserIdProvider"]
    U --> P["profileProvider"]
    U --> M["todayMealsProvider<br/>mealsForRangeProvider"]
    U --> F["foodsProvider"]
    P --> T["dailyCalorieTargetProvider"]
    M & T --> D["dailyNutritionSummaryProvider"]
    M & T --> R["nutritionReportProvider"]
    D --> C["checkBeforeYouEatProvider"]
    F --> Parse["mealParserProvider"]
    Parse --> L["mealLoggingServiceProvider"]
    FL["foodLookupServiceProvider"] --> L
    FL --> N["apiClientProvider"]
    W["wellnessAdvisorProvider"] --> N
    D --> Today["TodayScreen"]
    M --> History["HistoryScreen"]
    R --> Reports["ReportsScreen"]
    L & C --> Log["LogMealScreen"]
    W --> Advice["AlternativesScreen"]
    P & M -. AsyncError .-> X["Screen retry states"]
```

## 17. Context-level DFD

SmartPlate exchanges account and nutrition data with the user. Firebase handles authentication and account data. Gemini and external nutrition lookups are conditional.

```mermaid
flowchart LR
    U[User]
    S(("0 · SmartPlate"))
    F["Firebase Auth and Cloud Firestore"]
    G["Gemini API"]
    N["USDA FoodData Central and Open Food Facts"]
    U -->|Sign-in action, profile inputs, meal text and save intent| S
    S -->|Profile, meal previews, saved meals, reports and feedback| U
    S -->|Google credential exchange and UID-scoped repository requests| F
    F -->|Auth state and document snapshots| S
    S -->|Optional parsing, translation, advice and key verification| G
    G -->|Parsed foods, translated names, advice or key status| S
    S -->|Fallback food names and search queries| N
    N -->|Food matches and nutrition facts| S
```

## 18. Level-1 DFD

The numbered processes expand the SmartPlate boundary. Firebase and external services return account or nutrition data. The Gemini key resides in device secure storage.

```mermaid
flowchart TB
    U[User]
    FA[Firebase Authentication]
    AI[Gemini API]
    EX["USDA FoodData Central and Open Food Facts"]
    subgraph S["SmartPlate"]
      A(("1.0 Authenticate and manage profile"))
      M(("2.0 Parse and resolve foods"))
      D(("3.0 Calculate, check and save meals"))
      R(("4.0 Read Today, History and Reports"))
      K(("5.0 Manage key and request advice"))
      KS[("D4 · Device secure key store")]
    end
    subgraph FS["Cloud Firestore"]
      P[("D1 · users by UID")]
      L[("D2 · meals by UID")]
      C[("D3 · food catalog and UID custom foods")]
    end
    U -->|Google sign-in and profile inputs| A
    A -->|Route and profile result| U
    A -->|Google credential| FA
    FA -->|Authenticated UID and auth state| A
    A -->|Profile update| P
    P -->|Live profile and calorie target| A
    A -->|Current UID| D
    U -->|Meal text and selected food| M
    C -->|Catalog and cached food| M
    M -->|Cache accepted remote food| C
    M -->|Optional parsing or translation| AI
    AI -->|Parsed items and translated names| M
    M -->|Fallback food search| EX
    EX -->|Matched nutrition facts| M
    M -->|Validated meal items and totals| D
    U -->|Check mode and explicit Save action| D
    D -->|Nutrition preview, projection and save status| U
    P -->|Daily calorie target| D
    L -->|Current day meal snapshots| D
    D -->|Explicit confirmed meal write by UID| L
    L -->|Day and period snapshots| R
    P -->|Profile and target| R
    R -->|Daily totals, saved meals and reports| U
    U -->|Key action and advice request| K
    K -->|Write or delete key| KS
    KS -->|Stored key| K
    KS -->|Authorized Gemini request credential| M
    K -->|Advice request or key verification| AI
    AI -->|Advice response or key status| K
    K -->|Advice, masked key status and feedback| U
```
