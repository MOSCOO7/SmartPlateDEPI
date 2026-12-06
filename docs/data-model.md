# SmartPlate – Firestore Data Model

Four collections. `meals` and `customFoods` live *inside* each user document (subcollections).

```
users/{userId}                      ← one per user, userId = Firebase Auth uid
  ├── meals/{mealId}                ← that user's meals
  └── customFoods/{foodId}          ← foods found with AI + USDA for that user
foods/{foodId}                      ← shared food list, read-only for the app
```

## Entities

### User — `users/{userId}`

| Field              | Type      | Notes                                         |
|--------------------|-----------|-----------------------------------------------|
| displayName        | string    |                                               |
| email              | string    |                                               |
| photoUrl           | string?   | from Google Sign-In                           |
| sex                | string    | `male` \| `female`                            |
| birthDate          | timestamp? | retained for existing profiles |
| ageYears           | number?   | actual age entered on the most recent profile save |
| heightCm           | number    |                                               |
| weightKg           | number    | current weight                                |
| targetWeightKg     | number?   | optional goal weight entered by the user |
| activityLevel      | string    | `sedentary` \| `light` \| `moderate` \| `active` \| `very_active` |
| goal               | string    | `lose` \| `maintain` \| `gain`                |
| dailyCalorieTarget | number    | kcal per day                                  |
| restrictions       | array     | strings: `vegetarian`, `lactose_free`, `gluten_free`, `nut_allergy`, `less_sugar`, or the user's own words |
| createdAt          | timestamp |                                               |
| updatedAt          | timestamp |                                               |

### Meal — `users/{userId}/meals/{mealId}`

| Field     | Type      | Notes                                                    |
|-----------|-----------|----------------------------------------------------------|
| mealType  | string    | `breakfast` \| `lunch` \| `dinner` \| `snack`            |
| eatenAt   | timestamp | when it was eaten                                        |
| date      | string    | `YYYY-MM-DD`, makes "all meals today" a simple query     |
| items     | array     | list of **MealItem** (below)                             |
| totals    | map       | `{ calories, proteinG, carbsG, fatG }`, sum of items     |
| source    | string    | `manual` \| `search` \| `ai_photo`                       |
| photoUrl  | string?   | if logged from a photo                                   |
| createdAt | timestamp |                                                          |

**MealItem** (embedded in `items`, not its own collection)

| Field       | Type    | Notes                                   |
|-------------|---------|-----------------------------------------|
| foodId      | string? | ID of the Food or CustomFood; null if neither |
| name        | string  | English name, copied from the food      |
| nameAr      | string? | Arabic name, copied from the food       |
| amount      | number  | how much was eaten, always in `unit`; calories are based on this |
| unit        | string  | `g` \| `ml` (same as the food's unit)   |
| quantity    | number? | if logged by portion: how many (e.g. `2`) |
| portion     | map?    | if logged by portion: `{ nameAr, nameEn, size }` copied from the food |
| calories    | number  | for this amount                         |
| proteinG    | number  |                                         |
| carbsG      | number  |                                         |
| fatG        | number  |                                         |

### Food — `foods/{foodId}`

Uploaded from `tools/foods/foods.json` by `tools/foods/upload-foods.js`. The doc ID is the `id` from the JSON.

| Field       | Type      | Notes                                              |
|-------------|-----------|----------------------------------------------------|
| nameEn      | string    | English name                                       |
| nameAr      | string    | Arabic name                                        |
| servingSize | number    | size of one serving, e.g. `100`, `17`              |
| servingUnit | string    | `g` \| `ml`                                        |
| perServing  | map       | `{ calories, proteinG, carbsG, fatG }` for one serving |
| portions    | array     | named portions, each `{ nameAr, nameEn, size }`; `size` in `servingUnit`. Can be empty |
| verified    | boolean   | `false` = numbers still need review                |
| source      | string    | where the numbers came from                        |
| updatedAt   | timestamp | set by the upload script                           |

**Flexible portions.** A user can log a food in g/ml, by the standard serving, or by a named portion. Example for baladi bread (240 kcal per 100 g, portion `رغيف / loaf` = 90 g): "2 loaves" → `amount = 2 × 90 = 180 g` → `240 × 180 / 100 = 432 kcal`. The meal item keeps `quantity` + `portion` so the app can show "2 × رغيف".

Search is done in the app (the list is small): it matches English or Arabic names, ignoring hamza/taa marbuta differences.

### CustomFood — `users/{userId}/customFoods/{foodId}`

A food that wasn't in `foods`, so the app looked it up. Same fields as **Food**, always per 100 g/ml and `verified: false`, except that it has no `updatedAt` and these differ. The doc ID is the name the user typed, normalized, so typing it again finds it without an AI call.

| Field      | Type      | Notes                                             |
|------------|-----------|---------------------------------------------------|
| source     | string    | `usda` \| `openfoodfacts`                         |
| sourceName | string    | the name there, e.g. `Avocado, raw`               |
| createdAt  | timestamp |                                                   |

## Relationships (for the ERD)

- **User 1 — N CustomFood**: each custom food belongs to one user (by its path).
- **User 1 — N Meal**: a user has many meals; each meal belongs to one user (by its path).
- **Meal 1 — N MealItem**: embedded array inside the meal document.
- **MealItem N — 0..1 Food**: an item may reference a food by `foodId`. The nutrition values are **copied** into the item, so editing a food later doesn't change past meals.

## Access rules (summary)

| Data                         | Who can read     | Who can write          |
|------------------------------|------------------|------------------------|
| `users/{userId}`             | that user only   | that user only         |
| `users/{userId}/meals/*`     | that user only   | that user only         |
| `users/{userId}/customFoods/*` | that user only | that user only         |
| `foods/*`                    | any signed-in user | nobody from the app (console / Admin SDK) |

Rules file: [`firestore.rules`](../firestore.rules)
