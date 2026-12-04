import 'repositories/meals_repository.dart';

export 'repositories/meals_repository.dart';

/// Compatibility with the original repository class.
class MealRepository extends FirestoreMealsRepository {
  MealRepository(super.db);
}
