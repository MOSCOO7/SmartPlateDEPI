# SmartPlate Diagrams

## Architecture

```mermaid
flowchart LR
    user(["User"])

    subgraph app["SmartPlate Flutter app"]
        direction TB
        ui["UI<br/>Screens"]
        logic["Logic<br/>Riverpod providers and services"]
        ai["AI<br/>Prompts and safety checks"]
        repos["Data<br/>Firestore repositories"]
        dio["Network<br/>Dio client"]
        key[("Secure storage<br/>User's AI key")]
        ui --> logic
        logic --> ai
        logic --> repos
        logic --> dio
        ai --> dio
        dio --> key
    end

    subgraph firebase["Firebase"]
        direction TB
        auth["Firebase Auth<br/>Google sign-in"]
        db[("Cloud Firestore<br/>Users, meals, foods")]
    end

    subgraph apis["External APIs"]
        direction TB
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

## Data model (ERD)

Main fields only. The full list is in [data-model.md](data-model.md).

```mermaid
erDiagram
    USER ||--o{ MEAL : logs
    USER ||--o{ CUSTOM_FOOD : saves
    MEAL ||--|{ MEAL_ITEM : contains
    FOOD |o--o{ MEAL_ITEM : "used in"
    CUSTOM_FOOD |o--o{ MEAL_ITEM : "used in"

    USER {
        string userId PK
        string displayName
        string email
        string sex
        timestamp birthDate
        number heightCm
        number weightKg
        string activityLevel
        string goal
        number dailyCalorieTarget
        array restrictions
    }
    MEAL {
        string mealId PK
        string userId FK
        string mealType
        timestamp eatenAt
        string date
        map totals
        string source
    }
    MEAL_ITEM {
        string foodId FK
        string name
        number amount
        string unit
        number calories
        number proteinG
        number carbsG
        number fatG
    }
    FOOD {
        string foodId PK
        string nameEn
        string nameAr
        number servingSize
        string servingUnit
        map perServing
        array portions
        boolean verified
    }
    CUSTOM_FOOD {
        string foodId PK
        string userId FK
        string nameEn
        string nameAr
        number servingSize
        string servingUnit
        map perServing
        string source
    }
```

`userId` in MEAL and CUSTOM_FOOD comes from the document's path, not a stored field. MEAL_ITEM is a list inside each meal document.

## Use cases

```mermaid
flowchart LR
    user["👤<br/>User"]

    subgraph app["SmartPlate"]
        direction TB
        signin(["Sign in with Google"])
        profile(["Set up profile"])
        log(["Log meal"])
        check(["Check meal before eating"])
        reports(["View reports"])
        tips(["Get wellness tips"])
        aikey(["Manage AI key"])
    end

    user --- signin
    user --- profile
    user --- log
    user --- check
    user --- reports
    user --- tips
    user --- aikey
```

## Technology stack

| Technology | Used for |
|---|---|
| Flutter and Dart | The mobile app |
| Riverpod | State management |
| Dio | Calls to external APIs |
| Firebase Auth | Google sign-in |
| Cloud Firestore | Profiles, meals and foods |
| Gemini API | Understanding meal descriptions, food names and wellness tips |
| USDA FoodData Central, Open Food Facts | Nutrition values |
| fl_chart | Report charts |
| flutter_secure_storage | Keeping the user's AI key encrypted on the phone |
