import '../../ai/meal_parse_result.dart';
import '../../models/food.dart';
import '../../models/meal.dart';
import '../repositories/foods_repository.dart';
import '../repositories/meals_repository.dart';

typedef ExternalFoodSearch = Future<List<Food>> Function(String query);
typedef ConfirmFood = Future<Food?> Function(String query, List<Food> choices);

enum MealLoggingErrorKind {
  emptyMeal,
  invalidQuantity,
  foodNotFound,
  ambiguousFood,
  incompatibleUnit,
  unknownPortion,
  invalidNutrition,
  notAuthenticated,
}

class MealLoggingException implements Exception {
  const MealLoggingException(
    this.kind,
    this.message, {
    this.choices = const [],
    this.failedItem,
    this.failedFood,
  });

  final MealLoggingErrorKind kind;
  final String message;
  final List<Food> choices;
  final ParsedFoodItem? failedItem;
  final Food? failedFood;

  @override
  String toString() => message;
}

class MealLoggingService {
  MealLoggingService({
    required this.foodsRepository,
    required this.mealsRepository,
    this.externalFoodSearch,
  });

  final FoodsRepository foodsRepository;
  final MealsRepository mealsRepository;
  final ExternalFoodSearch? externalFoodSearch;

  String _normalize(String value) =>
      normalizeArabic(value.trim().toLowerCase())
          .replaceAll(RegExp(r'\s+'), ' ');

  List<Food> _exactMatches(List<Food> foods, String query) {
    final normalized = _normalize(query);

    return foods.where((food) {
      return _normalize(food.nameEn) == normalized ||
          _normalize(food.nameAr) == normalized;
    }).toList();
  }

  Future<Food> resolveFood(ParsedFoodItem item) async {
    final query = item.food.trim();

    if (item.foodId != null && item.foodId!.isNotEmpty) {
      final food = await foodsRepository.getFood(item.foodId!);

      if (food != null) return food;
    }

    if (query.isEmpty) {
      throw const MealLoggingException(
        MealLoggingErrorKind.foodNotFound,
        'Please enter a food name.',
      );
    }

    final foods = await foodsRepository.getFoods();
    final exact = _exactMatches(foods, query);

    if (exact.length == 1) return exact.first;

    if (exact.length > 1) {
      throw MealLoggingException(
        MealLoggingErrorKind.ambiguousFood,
        'Multiple foods match "$query". Please select one.',
        choices: List.unmodifiable(exact),
      );
    }

    final partial = foods.where((food) => food.matches(query)).toList();

    if (partial.isNotEmpty) {
      throw MealLoggingException(
        MealLoggingErrorKind.ambiguousFood,
        'Please confirm the matching food for "$query".',
        choices: List.unmodifiable(partial),
      );
    }

    final search = externalFoodSearch;

    if (search != null) {
      final results = await search(query);
      final matches = _exactMatches(results, query);

      if (matches.length == 1) return matches.first;

      if (results.isNotEmpty) {
        throw MealLoggingException(
          MealLoggingErrorKind.ambiguousFood,
          'Please select an external food result for "$query".',
          choices: List.unmodifiable(results),
        );
      }
    }

    throw MealLoggingException(
      MealLoggingErrorKind.foodNotFound,
      'Food "$query" was not found. Please search or add it manually.',
    );
  }

  void _validateFood(Food food) {
    final values = [
      food.perServing.calories,
      food.perServing.proteinG,
      food.perServing.carbsG,
      food.perServing.fatG,
    ];

    if (!food.servingSize.isFinite ||
        food.servingSize <= 0 ||
        !['g', 'ml'].contains(food.servingUnit) ||
        values.any((value) => !value.isFinite || value < 0)) {
      throw MealLoggingException(
        MealLoggingErrorKind.invalidNutrition,
        'Invalid nutritional information for ${food.nameEn}.',
      );
    }
  }

  Portion _resolvePortion(Food food, ParsedFoodItem item) {
    if (item.unit == MealUnit.serving && item.size == PortionSize.none) {
      return Portion(nameAr: 'حصة', nameEn: 'serving', size: food.servingSize);
    }

    final unit = item.unit.name;
    final size = item.size.name;

    final names = item.size == PortionSize.none
        ? [unit, '${unit}s']
        : ['$size $unit', '$unit $size'];

    final matches = food.portions.where((portion) {
      return names.contains(_normalize(portion.nameEn));
    }).toList();

    if (matches.length != 1) {
      throw MealLoggingException(
        MealLoggingErrorKind.unknownPortion,
        'Please specify the amount of ${food.nameEn} '
        'in ${food.servingUnit}.',
      );
    }

    final portion = matches.first;

    if (!portion.size.isFinite || portion.size <= 0) {
      throw MealLoggingException(
        MealLoggingErrorKind.unknownPortion,
        'Invalid portion size for ${food.nameEn}.',
      );
    }

    return portion;
  }

  Future<MealItem> buildItem(
    ParsedFoodItem item, {
    ConfirmFood? confirmFood,
  }) async {
    if (!item.quantity.isFinite ||
        item.quantity <= 0 ||
        item.quantity > item.unit.maxQuantity) {
      throw MealLoggingException(
        MealLoggingErrorKind.invalidQuantity,
        'Invalid quantity for ${item.food}.',
      );
    }

    late final Food food;
    try {
      food = await resolveFood(item);
    } on MealLoggingException catch (error) {
      if (error.choices.isEmpty) {
        if (error.kind == MealLoggingErrorKind.foodNotFound &&
            error.failedItem == null) {
          throw MealLoggingException(
            error.kind,
            error.message,
            choices: error.choices,
            failedItem: item,
          );
        }
        rethrow;
      }
      if (confirmFood == null) rethrow;
      final confirmed = await confirmFood(item.food, error.choices);
      if (confirmed == null || !error.choices.contains(confirmed)) rethrow;
      food = confirmed;
    }
    _validateFood(food);

    late final MealItem result;

    if (item.unit.isWeightOrVolume) {
      if (item.unit.name != food.servingUnit) {
        throw MealLoggingException(
          MealLoggingErrorKind.incompatibleUnit,
          '${food.nameEn} must be measured in ${food.servingUnit}.',
          failedItem: item,
          failedFood: food,
        );
      }

      result = MealItem.fromFood(food, quantity: item.quantity);
    } else {
      final Portion portion;
      try {
        portion = _resolvePortion(food, item);
      } on MealLoggingException catch (error) {
        throw MealLoggingException(
          error.kind,
          error.message,
          choices: error.choices,
          failedItem: item,
          failedFood: food,
        );
      }

      result = MealItem.fromFood(
        food,
        quantity: item.quantity,
        portion: portion,
      );
    }

    final nutrients = result.nutrients;

    if ([
      nutrients.calories,
      nutrients.proteinG,
      nutrients.carbsG,
      nutrients.fatG,
    ].any((value) => !value.isFinite || value < 0)) {
      throw const MealLoggingException(
        MealLoggingErrorKind.invalidNutrition,
        'Calculated nutrition is invalid.',
      );
    }

    return result;
  }

  Future<Meal> buildMeal({
    required List<ParsedFoodItem> parsedItems,
    required MealType type,
    DateTime? eatenAt,
    String id = '',
    MealSource source = MealSource.manual,
    ConfirmFood? confirmFood,
  }) async {
    if (parsedItems.isEmpty) {
      throw const MealLoggingException(
        MealLoggingErrorKind.emptyMeal,
        'Please add at least one food.',
      );
    }

    final items = <MealItem>[];

    for (final parsedItem in parsedItems) {
      items.add(await buildItem(parsedItem, confirmFood: confirmFood));
    }

    final meal = Meal(
      id: id,
      type: type,
      eatenAt: (eatenAt ?? DateTime.now()).toLocal(),
      items: List.unmodifiable(items),
      source: source,
    );

    final totals = meal.totals;

    if ([
      totals.calories,
      totals.proteinG,
      totals.carbsG,
      totals.fatG,
    ].any((value) => !value.isFinite || value < 0)) {
      throw const MealLoggingException(
        MealLoggingErrorKind.invalidNutrition,
        'Meal nutrition totals are invalid.',
      );
    }

    return meal;
  }

  Future<void> saveMeal({required String userId, required Meal meal}) async {
    if (userId.trim().isEmpty) {
      throw const MealLoggingException(
        MealLoggingErrorKind.notAuthenticated,
        'Please sign in before saving a meal.',
      );
    }

    if (meal.items.isEmpty) {
      throw const MealLoggingException(
        MealLoggingErrorKind.emptyMeal,
        'Cannot save an empty meal.',
      );
    }

    for (final item in meal.items) {
      if (!item.amount.isFinite ||
          item.amount <= 0 ||
          !['g', 'ml'].contains(item.unit)) {
        throw const MealLoggingException(
          MealLoggingErrorKind.invalidQuantity,
          'Meal contains an invalid food amount.',
        );
      }

      final nutrients = item.nutrients;

      if ([
        nutrients.calories,
        nutrients.proteinG,
        nutrients.carbsG,
        nutrients.fatG,
      ].any((value) => !value.isFinite || value < 0)) {
        throw const MealLoggingException(
          MealLoggingErrorKind.invalidNutrition,
          'Meal contains invalid nutritional information.',
        );
      }
    }

    final totals = meal.totals;

    if ([
      totals.calories,
      totals.proteinG,
      totals.carbsG,
      totals.fatG,
    ].any((value) => !value.isFinite || value < 0)) {
      throw const MealLoggingException(
        MealLoggingErrorKind.invalidNutrition,
        'Meal totals are invalid.',
      );
    }

    await mealsRepository.addMeal(userId, meal);
  }
}
