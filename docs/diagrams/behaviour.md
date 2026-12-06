# Behaviour diagrams

## 01. Use cases

The user manages a profile, meals and reports. Google, Firebase, Gemini and the nutrition services support selected operations.

```mermaid
flowchart LR
    U([User])
    subgraph App["SmartPlate"]
        A(["Sign in and out<br/>AuthService"])
        P(["Set up or edit profile<br/>OnboardingScreen"])
        M(["Log or check a meal<br/>LogMealScreen"])
        D(["Review meals and totals<br/>TodayScreen and HistoryScreen"])
        R(["Review reports<br/>ReportsScreen"])
        W(["Request swap, recipe or tip<br/>AlternativesScreen"])
        K(["Manage Gemini key<br/>ApiKeySettingsCard"])
    end
    U --> A & P & M & D & R & W & K
    A --- G([Google and Firebase Auth])
    M --- F([USDA and Open Food Facts])
    M & W & K --- AI([Gemini])
```

## 02. Onboarding activity

Setup validates adult measurements, calculates a target and writes the profile through the repository. Editing prefills existing values and can be cancelled.

```mermaid
flowchart TD
    A([Open OnboardingScreen]) --> B["Prefill available UserProfile fields"]
    B --> C["Enter name and measurements<br/>Confirm disclaimer"]
    C --> D{"Inputs valid?"}
    D -- No --> C
    D -- Yes --> E["Choose activity, goal and restrictions"]
    E --> F["calculateBmr → calculateDailyBurn<br/>→ calculateCalorieTarget"]
    F --> G{"Target valid?"}
    G -- No --> C
    G -- Yes --> H["Confirm preview<br/>ProfileRepository.saveProfile"]
    H --> J{"Write succeeds?"}
    J -- No --> X["Show retry feedback"] --> H
    J -- Yes --> Y([profileProvider updates the shell])
    B -. Cancel edit .-> Z([Return to profile])
```

## 03. Meal logging activity

The service verifies parsed quantities, resolved foods and nutrients before producing the preview. A retry keeps the meal ID.

```mermaid
flowchart TD
    A([Open Log]) --> B["Enter foods, amounts and meal type"]
    B --> C["MealParser.parse"]
    C --> D{"MealParsed?"}
    D -- No --> E["Show feedback"] --> B
    D -- Yes --> F["MealLoggingService.buildMeal"]
    F --> G{"Food match?"}
    G -- Ambiguous --> H["User confirms candidate"] --> I
    G -- Missing --> E
    G -- Unique --> I["Validate units and quantities<br/>Calculate item nutrition"]
    I --> J{"Valid preview?"}
    J -- No --> E
    J -- Yes --> K{"Explicit Save?"}
    K -- No --> L([Leave without meal write])
    K -- Yes --> M["MealLoggingService.saveMeal"]
    M -- Write failed --> N["Show error and retain retry ID"] --> K
    M -- Saved --> O([Meal streams update])
```

## 04. Check before eating activity

Checking applies the planned calories to the user's current total. The preview and projection can be dismissed without adding a meal.

```mermaid
flowchart TD
    A([Open Check]) --> B["Obtain valid preview via buildMeal"]
    B --> C["checkBeforeYouEatProvider"]
    C --> D{"Daily summary ready?"}
    D -- No --> E["Show loading or error"]
    D -- Yes --> F["DailyNutritionService.checkCalories"]
    F --> G{"Daily target?"}
    G -- Missing --> H["Show projected total and missing target"]
    G -- Within --> I["Show projection and within-target result"]
    G -- Over --> J["Show projection and amount over target"]
    H & I & J --> K{"Explicit Save?"}
    K -- Yes --> L["MealLoggingService.saveMeal"]
    K -- No --> M([Leave without adding a meal])
```

## 05. Food lookup activity

The production override is used for shared-food misses. A cache hit skips translation and external API calls.

```mermaid
flowchart TD
    A["MealLoggingService.resolveFood"] --> B{"Shared food ID or name match?"}
    B -- Unique --> C["Use known Food"]
    B -- Partial or ambiguous --> D["Confirm matching food"] --> C
    B -- Missing --> E{"ExternalFoodSearch configured?"}
    E -- No --> F["Show food not found"]
    E -- Yes --> G{"FoodLookupService.search<br/>finds scoped cached food?"}
    G -- Yes --> C
    G -- No --> H["FoodNameTranslator.translate<br/>English can use original text"]
    H --> I{"Packaged product?"}
    I -- Yes --> J["OpenFoodFactsService.searchFoods"]
    I -- No --> K["UsdaService.searchFoods"]
    J -- No reliable match --> K
    J & K --> L{"pickBestMatch succeeded?"}
    L -- No --> F
    L -- Yes --> M["Cache Food for current user<br/>Validate nutrition in buildItem"]
    H & J & K -. Service error .-> N["Display actionable service error"]
```

## 06. Google authentication sequence

The Firebase auth stream and profile listener route a user to onboarding or the account-keyed shell.

```mermaid
sequenceDiagram
    actor U as User
    participant L as LoginScreen
    participant A as AuthService
    participant G as GoogleSignIn
    participant F as FirebaseAuth
    participant App as SmartPlateApp
    participant P as profileProvider
    U->>L: Tap Google sign-in
    L->>A: signInWithGoogle()
    A->>G: initialize() and authenticate()
    alt Account selected
        G-->>A: Google account and ID token
        A->>F: signInWithCredential()
        A->>A: Merge account basics in Firestore transaction
        F-->>App: authStateProvider emits user
        App->>P: Watch profile for currentUserIdProvider
        alt Valid calorie target
            P-->>App: Render authenticated shell
        else Missing or invalid target
            P-->>App: Open OnboardingScreen
        else Read failure
            P-->>App: Offer retry
        end
    else Cancellation or failure
        G-->>L: Cancel or safe feedback
    end
    U->>A: signOut()
    A->>F: Clear Firebase session
    F-->>App: Show LoginScreen and dispose user routes
```

## 07. Meal calculation and save sequence

The log validates each item's nutrition and provides a stored result through the meal repository after explicit user action.

```mermaid
sequenceDiagram
    actor U as User
    participant UI as LogMealScreen
    participant P as MealParser
    participant S as MealLoggingService
    participant F as FoodsRepository
    participant R as MealsRepository
    U->>UI: Calculate nutrition
    UI->>P: parse(description)
    alt MealParsed
        P-->>UI: ParsedFoodItem list
        UI->>S: buildMeal(items, type, confirmFood)
        loop For each item
            S->>F: getFood() or getFoods()
            opt Ambiguous result
                S->>UI: confirmFood(query, choices)
                UI-->>S: Selected food
            end
            S->>S: buildItem() and MealItem.fromFood()
        end
        S-->>UI: Preview or typed validation error
        opt User explicitly saves valid preview
            UI->>S: saveMeal(uid, meal)
            S->>R: addMeal(uid, meal)
            R-->>UI: Acknowledgment or write failure
        end
    else Parse error
        P-->>UI: MealParseError
    end
```

## 08. Dashboard update sequence

The daily summary combines a profile target and local-day meal stream. Midnight invalidates the day subscription.

```mermaid
sequenceDiagram
    participant T as TodayScreen
    participant D as dailyNutritionSummaryProvider
    participant M as todayMealsProvider
    participant P as dailyCalorieTargetProvider
    participant R as MealsRepository
    participant S as DailyNutritionService
    T->>D: Watch AsyncValue
    D->>M: Watch local-day meals
    D->>P: Watch profile target
    M->>R: watchMealsForDay(uid, local day)
    alt Meal or target update
        R-->>M: Meal snapshot
        D->>S: summarize(meals, target)
        S-->>T: Calories, macros, remaining and count
    else Pending or failed data
        D-->>T: Progress indicator or retry
    end
    Note over M,R: Re-create day subscription at local midnight
```

## 09. Weekly and monthly report sequence

The period controls the Riverpod date range. Charts leave gaps for unlogged days and use the report's logged-day average.

```mermaid
sequenceDiagram
    actor U as User
    participant UI as ReportsScreen
    participant P as nutritionReportProvider
    participant M as mealsForRangeProvider
    participant R as MealsRepository
    participant S as NutritionReportsService
    U->>UI: Select Week or Month
    UI->>P: Watch weeklyReportProvider or monthlyReportProvider
    P->>S: startDateFor(period, reportDateProvider)
    P->>M: Subscribe to inclusive date interval
    M->>R: watchMealsForRange(uid, start, end)
    alt Meals and target available
        P->>S: generate(period, meals, target, endDate)
        S-->>UI: NutritionReport including nullable chartY
    else Pending or failed data
        P-->>UI: Loading or retry view
    end
```

## 10. AI wellness advice sequence

The advisor checks requests and applies dietary and safety checks to the structured response before presenting it.

```mermaid
sequenceDiagram
    actor U as User
    participant UI as AlternativesScreen
    participant K as hasAiKeyProvider
    participant A as WellnessAdvisor
    participant S as wellness_safety.dart
    participant G as Gemini
    U->>UI: Request snack swap, recipe or tip
    UI->>K: Read stored key availability
    alt Key missing
        K-->>UI: Show settings guidance
    else Key available
        UI->>A: getAdvice(kind, profile, request, arabic)
        A->>S: checkUserText(request and restrictions)
        alt Local safety stop
            A-->>UI: Fixed safety response
        else Allowed
            A->>G: askGeminiJson with dietary context
            G-->>A: Structured response or service error
            A->>S: Check status and dietary restrictions
            A-->>UI: Advice, safety response or typed error
        end
    end
```

## 11. Secure API key sequence

The view receives masked storage state and a typed test result. The test sends the explicit key in a Gemini request header.

```mermaid
sequenceDiagram
    actor U as User
    participant UI as ApiKeySettingsCard
    participant N as ApiKeySettings
    participant S as ApiKeyStore
    participant T as ApiKeyTester
    participant G as Gemini Models API
    U->>UI: Enter obscured key and save
    UI->>N: saveKey(input)
    alt Format and storage succeed
        N->>S: save(provider, normalized key)
        N-->>UI: Show masked value
    else Rejected input or storage failure
        N-->>UI: Show local feedback
    end
    U->>UI: Test key
    UI->>N: testKey()
    N->>S: read(provider)
    N->>T: test(provider, key)
    T->>G: GET models using explicit key header
    G-->>T: HTTP outcome
    T-->>UI: KeyTestResult
    U->>UI: Confirm deletion
    UI->>N: deleteKey()
    N->>S: delete(provider)
    N-->>UI: Clear mask and refresh availability
```

## 19. Check before you eat sequence

Check watches the active user's daily summary and compares it with the preview calories. A meal write follows the explicit Save action.

```mermaid
sequenceDiagram
    actor U as User
    participant V as LogMealScreen in check mode
    participant P as MealParser
    participant M as MealLoggingService
    participant C as checkBeforeYouEatProvider
    participant D as DailyNutritionService
    participant R as MealsRepository
    U->>V: Enter meal and calculate
    V->>P: parse(text)
    P-->>V: ParsedFoodItem list or error
    alt Valid parse
        V->>M: buildMeal with confirmFood callback
        M-->>V: Valid nutrition preview or feedback
        opt Preview available
            V->>C: watch with preview calories
            C->>C: Read dailyNutritionSummaryProvider
            alt Summary ready
                C->>D: checkCalories with current summary and planned calories
                D-->>C: Projected total and target status
                C-->>V: Within target, over target or target missing
            else Summary loading or failed
                C-->>V: Loading or error
            end
            alt Explicit Save
                U->>V: Save the preview
                V->>M: saveMeal for current user
                M->>R: addMeal by UID
                R-->>M: Success or error
                M-->>V: Close on success or show retry
            else Leave the preview
                U->>V: Close screen
            end
        end
    else Parse failed
        V-->>U: Show input or parser feedback
    end
```

## 20. Meal-entry state diagram

These states describe the observable entry flow. A parsed meal can request candidate confirmation before preview. Save retries reuse the pending meal ID.

```mermaid
stateDiagram-v2
    [*] --> Typed: Enter description
    Typed --> Parsing: Calculate with nonempty input
    Parsing --> Parsed: MealParser returns MealParsed
    Parsing --> InputError: Parse or dependency error
    Parsed --> NeedsChoice: Ambiguous catalog match
    NeedsChoice --> Parsed: Select a candidate
    NeedsChoice --> InputError: Dismiss candidate picker
    Parsed --> Preview: Resolve foods and validate nutrition
    Parsed --> InputError: Lookup, quantity or nutrient error
    Preview --> Preview: Watch projected calories in Check mode
    Preview --> Typed: Change description or meal type
    Preview --> Confirmed: Tap Save
    Confirmed --> Saved: Repository write succeeds
    Confirmed --> SaveError: UID or persistence error
    SaveError --> Confirmed: Retry Save
    SaveError --> Typed: Change description
    InputError --> Typed: Edit or retry
    Typed --> Cancelled: Leave
    InputError --> Cancelled: Leave
    Preview --> Cancelled: Leave before saving
    SaveError --> Cancelled: Leave
    Saved --> [*]
    Cancelled --> [*]
```
