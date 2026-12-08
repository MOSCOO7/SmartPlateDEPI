import '../../models/food.dart';
import '../../models/meal.dart';
import '../../models/nutrients.dart';

/// Turns a homemade recipe into a food that can be logged by the serving.
///
/// One serving = everything in the pot divided by [servings]. Amounts in ml
/// are counted as grams, which is close enough for home cooking.
Food buildRecipeFood({
  required String id,
  required String name,
  required List<MealItem> ingredients,
  required int servings,
}) {
  if (name.trim().isEmpty) throw ArgumentError('A recipe needs a name.');
  if (ingredients.isEmpty) throw ArgumentError('Add at least one ingredient.');
  if (servings < 1 || servings > 100) {
    throw ArgumentError('Servings must be between 1 and 100.');
  }

  final weight = ingredients.fold(0.0, (sum, i) => sum + i.amount);
  final total = ingredients.fold(Nutrients.zero, (sum, i) => sum + i.nutrients);
  if (weight <= 0) throw ArgumentError('The ingredients have no amount.');

  return Food(
    id: id,
    nameEn: name.trim(),
    nameAr: name.trim(),
    servingSize: weight / servings,
    servingUnit: 'g',
    perServing: Nutrients(
      calories: total.calories / servings,
      proteinG: total.proteinG / servings,
      carbsG: total.carbsG / servings,
      fatG: total.fatG / servings,
    ),
    // portionChoices adds "serving" automatically.
  );
}

/// Checks the numbers the user typed for their own food. Returns null if they
/// make sense, otherwise what is wrong (English, for tests and logs).
String? checkCustomFood({
  required double amount,
  required Nutrients nutrients,
}) {
  final values = [
    amount,
    nutrients.calories,
    nutrients.proteinG,
    nutrients.carbsG,
    nutrients.fatG,
  ];
  if (values.any((v) => !v.isFinite || v < 0) || amount <= 0) {
    return 'Values must be positive numbers.';
  }
  if (amount > 2000) return 'The amount is too large.';
  // Fat has the most energy: 9 kcal per gram.
  if (nutrients.calories > amount * 9.5) return 'Too many calories.';
  final macros = nutrients.proteinG + nutrients.carbsG + nutrients.fatG;
  if (macros > amount * 1.01) return 'Macros weigh more than the food.';
  return null;
}

/// A new id that can't clash with the shared food list.
String newUserFoodId() => 'user_${DateTime.now().microsecondsSinceEpoch}';
