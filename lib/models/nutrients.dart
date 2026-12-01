/// Calories and macros. Used by foods (per 100 g), meal items and meal totals.
class Nutrients {
  const Nutrients({
    this.calories = 0,
    this.proteinG = 0,
    this.carbsG = 0,
    this.fatG = 0,
  });

  final double calories;
  final double proteinG;
  final double carbsG;
  final double fatG;

  static const zero = Nutrients();

  Nutrients operator +(Nutrients other) => Nutrients(
    calories: calories + other.calories,
    proteinG: proteinG + other.proteinG,
    carbsG: carbsG + other.carbsG,
    fatG: fatG + other.fatG,
  );

  factory Nutrients.fromMap(Map<String, dynamic>? map) {
    if (map == null) return zero;
    return Nutrients(
      calories: _toDouble(map['calories']),
      proteinG: _toDouble(map['proteinG']),
      carbsG: _toDouble(map['carbsG']),
      fatG: _toDouble(map['fatG']),
    );
  }

  Map<String, dynamic> toMap() => {
    'calories': calories,
    'proteinG': proteinG,
    'carbsG': carbsG,
    'fatG': fatG,
  };
}

/// Firestore may return an int or a double for numbers; this handles both.
double _toDouble(Object? value) => (value as num?)?.toDouble() ?? 0;
