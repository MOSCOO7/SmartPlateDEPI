# Own foods and homemade recipes (FR-10)

Users can add a food from a package label, or a recipe made from other foods.
Both are saved in `users/{userId}/customFoods/{foodId}`, next to the foods the
app found online. The existing Firestore rules already allow only the owner.

## Where

Reports → **My foods and recipes**.

- **Add food**: name, nutrition for an amount (g or ml), calories, protein,
  carbs, fat, and optionally the weight of one piece.
  Numbers that can't be right are refused, e.g. more than 9.5 kcal per gram,
  or macros heavier than the food.
- **Add recipe**: name, number of servings, and ingredients chosen from the
  food list. One serving = everything in the pot ÷ servings
  (ml counted as g). The ingredients are saved, so the recipe can be edited.
- Tap a saved food or recipe to edit it, or delete it.
  Meals already logged keep their own numbers.

## How it is used

`foodsRepositoryProvider` returns `CombinedFoodsRepository`: the shared list
plus the signed-in user's foods. So the offline parser, meal logging and the
search all find them, e.g. "1 serving rice with molokhia" or
"حصة ملوخية ماما". Another user never sees them.

## Code and tests

- `lib/logic/repositories/custom_foods_repository.dart`
- `lib/logic/services/recipe_builder.dart`
- `lib/features/my_foods/`
- `test/services/recipe_builder_test.dart`, `test/features/my_foods_test.dart`
