# State Management and Repositories

## Overview

SmartPlate uses Riverpod for state management and repositories
to separate application logic from Firestore.

Screens consume providers instead of accessing Firestore directly.

## Architecture

UI Screens
    -> Riverpod Providers
    -> Repository Interfaces
    -> Firestore or Fake Repositories

## Repositories

### ProfileRepository

- getProfile(userId)
- watchProfile(userId)
- saveProfile(profile)

Firestore path: users/{userId}

Profile writes use merge operations to preserve existing fields.

### FoodsRepository

- getFoods()
- watchFoods()
- getFood(foodId)
- searchFoods(query)

Firestore path: foods/{foodId}

Supports Arabic and English food searches.
The shared foods collection is read-only for application users.

### MealsRepository

- watchMealsForDay(userId, day)
- watchMealsForRange(userId, start, end)
- addMeal(userId, meal)
- deleteMeal(userId, mealId)

Firestore path: users/{userId}/meals/{mealId}

Date ranges include both boundary dates.
Meals are returned in chronological order.
Existing meal IDs are preserved to support repeat writes.

## Provider Reference

Import:

    import 'package:smartplate/logic/providers.dart';

Available providers:

| Provider | Purpose |
|---|---|
| authStateProvider | Firebase authentication state |
| currentUserIdProvider | Current authenticated user ID |
| profileRepositoryProvider | Profile operations |
| foodsRepositoryProvider | Food database operations |
| mealRepositoryProvider | Meal operations |
| mealsRepositoryProvider | Alias for mealRepositoryProvider |
| profileProvider | Reactive user profile |
| foodsProvider | Reactive food database |
| foodSearchProvider(query) | Filtered food results |
| dailyCalorieTargetProvider | User calorie target |
| todayMealsProvider | Today's meals |
| mealsForDayProvider(day) | Meals for a selected date |
| mealsForRangeProvider(range) | Meals within a date range |

## UI Integration

Read reactive data inside a ConsumerWidget:

    final profile = ref.watch(profileProvider);
    final meals = ref.watch(todayMealsProvider);
    final target = ref.watch(dailyCalorieTargetProvider);

Handle loading, error and data states before displaying values.

Repository operations should be accessed through providers.

## Fake Data Mode

Fake repositories support development and testing without
Firebase authentication.

    ProviderScope(
      overrides: [
        useFakeRepositoriesProvider.overrideWithValue(true),
      ],
      child: MyApp(),
    )

Fake mode is disabled by default.
Fake data is stored in memory and is not production nutrition data.

## Compatibility

Existing providers.dart and meal_repository.dart imports
are preserved.

The existing meal parser consumes the shared foodsProvider.

## Testing

44 automated tests passed:

- Profile repository: 6
- Foods repository: 10
- Meals repository: 12
- Riverpod providers: 13
- Reactive providers: 3

Verified behavior includes:

- Profile retrieval and updates
- Arabic and English food searches
- Meal creation, deletion and nutritional totals
- User data isolation in fake repositories
- Date filtering and chronological ordering
- Reactive meal and calorie target updates

## Commands

    flutter analyze lib/logic/repositories lib/logic/providers
    flutter test test/repositories test/providers
    flutter test

## Known Limitations

- Live Firestore operations require integration testing.
- Authentication transitions require dedicated tests.
- Midnight refresh is implemented but not yet tested.
- Fake repositories are in-memory implementations.
- Reactive tests currently use short asynchronous delays.
- Screen integration remains a separate assignment.
- Firestore write acknowledgement may wait for connectivity.
- Null profile fields are omitted during Firestore merge writes.

