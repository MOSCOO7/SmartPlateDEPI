import 'package:cloud_firestore/cloud_firestore.dart';

import 'food.dart';
import 'nutrients.dart';

enum MealType { breakfast, lunch, dinner, snack }

enum MealSource { manual, search, aiPhoto }

/// One food inside a meal. Stored in the meal's `items` array, not as its own
/// document. Nutrition is copied here so old meals never change.
class MealItem {
  const MealItem({
    required this.name,
    required this.amount,
    required this.nutrients,
    this.nameAr,
    this.unit = 'g',
    this.foodId,
    this.quantity,
    this.portion,
  });

  /// Builds an item from a food.
  /// - By portion: `MealItem.fromFood(bread, quantity: 2, portion: loaf)` → 2 loaves = 180 g
  /// - By g/ml:    `MealItem.fromFood(bread, quantity: 150)` → 150 g
  factory MealItem.fromFood(
    Food food, {
    required double quantity,
    Portion? portion,
  }) {
    final amount = portion == null ? quantity : quantity * portion.size;
    return MealItem(
      foodId: food.id,
      name: food.nameEn,
      nameAr: food.nameAr,
      amount: amount,
      unit: food.servingUnit,
      quantity: portion == null ? null : quantity,
      portion: portion,
      nutrients: food.forAmount(amount),
    );
  }

  final String? foodId;
  final String name;
  final String? nameAr;

  /// How much was eaten, always in [unit]. Calories are based on this.
  final double amount;

  /// "g" or "ml".
  final String unit;

  /// If logged by portion: how many (e.g. 2) and which portion (e.g. loaf).
  /// Both null if logged directly in g/ml.
  final double? quantity;
  final Portion? portion;

  final Nutrients nutrients;

  /// e.g. "2 × رغيف (180 g)" or "150 g".
  String amountLabel({required bool arabic}) {
    final base = '${_fmt(amount)} $unit';
    if (portion == null || quantity == null) return base;
    return '${_fmt(quantity!)} × ${portion!.name(arabic: arabic)} ($base)';
  }

  factory MealItem.fromMap(Map<String, dynamic> m) => MealItem(
    foodId: m['foodId'] as String?,
    name: m['name'] as String? ?? '',
    nameAr: m['nameAr'] as String?,
    amount: (m['amount'] as num?)?.toDouble() ?? 0,
    unit: m['unit'] as String? ?? 'g',
    quantity: (m['quantity'] as num?)?.toDouble(),
    portion: m['portion'] == null
        ? null
        : Portion.fromMap(Map<String, dynamic>.from(m['portion'] as Map)),
    nutrients: Nutrients.fromMap(m),
  );

  Map<String, dynamic> toMap() => {
    'foodId': foodId,
    'name': name,
    'nameAr': nameAr,
    'amount': amount,
    'unit': unit,
    'quantity': quantity,
    'portion': portion?.toMap(),
    ...nutrients.toMap(),
  };
}

/// 2.0 → "2", 32.5 → "32.5"
String _fmt(double v) =>
    v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(1);

/// A document in `users/{userId}/meals/{mealId}`.
class Meal {
  const Meal({
    required this.id,
    required this.type,
    required this.eatenAt,
    required this.items,
    this.source = MealSource.manual,
    this.photoUrl,
  });

  final String id;
  final MealType type;
  final DateTime eatenAt;
  final List<MealItem> items;
  final MealSource source;
  final String? photoUrl;

  /// "YYYY-MM-DD", lets us query one day's meals with a simple `where`.
  String get date => dateKey(eatenAt);

  Nutrients get totals =>
      items.fold(Nutrients.zero, (acc, item) => acc + item.nutrients);

  factory Meal.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return Meal(
      id: doc.id,
      type: MealType.values.asNameMap()[d['mealType']] ?? MealType.snack,
      eatenAt: (d['eatenAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      items: ((d['items'] as List?) ?? [])
          .map((e) => MealItem.fromMap(Map<String, dynamic>.from(e as Map)))
          .toList(),
      source: switch (d['source']) {
        'search' => MealSource.search,
        'ai_photo' => MealSource.aiPhoto,
        _ => MealSource.manual,
      },
      photoUrl: d['photoUrl'] as String?,
    );
  }

  Map<String, dynamic> toFirestore() => {
    'mealType': type.name,
    'eatenAt': Timestamp.fromDate(eatenAt),
    'date': date,
    'items': items.map((i) => i.toMap()).toList(),
    'totals': totals.toMap(),
    'source': switch (source) {
      MealSource.manual => 'manual',
      MealSource.search => 'search',
      MealSource.aiPhoto => 'ai_photo',
    },
    'photoUrl': photoUrl,
    'createdAt': FieldValue.serverTimestamp(),
  };
}

/// Formats a date as "YYYY-MM-DD" (local time).
String dateKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';
