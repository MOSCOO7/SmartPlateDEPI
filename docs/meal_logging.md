# Meal Logging Logic

## Overview

MealLoggingService converts parsed food descriptions into
nutritionally calculated meals and saves confirmed meals
through MealsRepository.

## Architecture

MealParser
    -> ParsedFoodItem
    -> MealLoggingService
    -> Food and Portion Resolution
    -> MealItem
    -> Meal
    -> MealsRepository
    -> Firestore

## Food Resolution

Foods are resolved using:

1. Existing food ID supplied by the parser.
2. Exact normalized English or Arabic name.
3. Optional external food search.

Ambiguous and partial matches require user confirmation.
Unknown foods are not assigned invented nutritional values.

## Portion Conversion

Supported measurements include:

- Grams
- Milliliters
- Standard servings
- Named portions defined in the food database
- Fractional quantities
- Explicitly defined portion sizes

Incompatible units and unknown portions are rejected.

## Nutritional Calculations

The service reuses Food.forAmount and MealItem.fromFood.

Formula:

    multiplier = consumed amount / serving size

    calories = calories per serving * multiplier
    protein = protein per serving * multiplier
    carbohydrates = carbohydrates per serving * multiplier
    fat = fat per serving * multiplier

Meal totals are calculated by adding all item nutrients.

## Example

200 g cooked rice and 150 g chicken breast:

- Calories: 507.5 kcal
- Protein: 51.9 g
- Carbohydrates: 56.4 g
- Fat: 6.0 g

These values use the fake repository sample data.

## Riverpod Integration

Import:

    import 'package:smartplate/logic/providers.dart';

Read the service:

    final service = ref.read(mealLoggingServiceProvider);

After MealParser returns MealParsed:

    final meal = await service.buildMeal(
      parsedItems: parsed.items,
      type: MealType.lunch,
    );

Display the calculated meal for confirmation.

After confirmation, using the authenticated user's ID:

    await service.saveMeal(
      userId: userId,
      meal: meal,
    );

Building a meal does not save it. This allows the same
logic to support the Check Before You Eat feature.

## Firestore Storage

Meals are stored through MealsRepository under:

    users/{userId}/meals/{mealId}

The existing Meal model serializes items, calories, macros,
meal type, date, timestamp and source.

## External Food Search

externalFoodSearchProvider accepts a function with the type:

    Future<List<Food>> Function(String query)

The default implementation is null.

Ahmed's external food search can be injected through this
provider when available.

## Error Handling

MealLoggingException provides typed errors for:

- Empty meals
- Invalid quantities
- Unknown foods
- Ambiguous foods
- Incompatible measurement units
- Unknown portions
- Invalid nutritional information
- Missing user ID

## Testing

Run:

    flutter test test/services

Tests cover food resolution, nutritional scaling,
portion conversion, validation, meal storage and
simulated external search.

## Known Limitations

- Actual external food search integration is pending.
- Live Firestore writes require integration testing.
- Real food database portion names require verification.
- UI confirmation and error presentation remain separate tasks.
- Text-parsed meals use the existing manual source.
- Offline Firestore write acknowledgement may wait for connectivity.
- The UI must obtain the current authenticated user ID.
- Repeated saves with an empty meal ID can create duplicates.
