import 'package:cloud_firestore/cloud_firestore.dart';

import 'nutrients.dart';

/// A named way to measure a food, e.g. "رغيف / loaf" = 90 g.
class Portion {
  const Portion({
    required this.nameAr,
    required this.nameEn,
    required this.size,
  });

  final String nameAr;
  final String nameEn;

  /// Size in the food's unit (g or ml).
  final double size;

  String name({required bool arabic}) => arabic ? nameAr : nameEn;

  factory Portion.fromMap(Map<String, dynamic> m) => Portion(
    nameAr: m['nameAr'] as String? ?? '',
    nameEn: m['nameEn'] as String? ?? '',
    size: (m['size'] as num?)?.toDouble() ?? 0,
  );

  Map<String, dynamic> toMap() => {
    'nameAr': nameAr,
    'nameEn': nameEn,
    'size': size,
  };
}

/// A document in the shared `foods/{foodId}` collection (read-only for the app).
/// Uploaded from tools/foods/foods.json.
class Food {
  const Food({
    required this.id,
    required this.nameEn,
    required this.nameAr,
    required this.servingSize,
    required this.servingUnit,
    required this.perServing,
    this.portions = const [],
    this.verified = false,
  });

  final String id;
  final String nameEn;
  final String nameAr;

  /// Size of one serving, e.g. 100 (g) or 17 (one taameya).
  final double servingSize;

  /// "g" or "ml".
  final String servingUnit;

  /// Calories and macros for ONE serving of [servingSize].
  final Nutrients perServing;

  /// Named portions (piece, loaf, cup...). Can be empty.
  final List<Portion> portions;

  /// false = the numbers still need review.
  final bool verified;

  /// Every way the user can measure this food, besides plain g/ml:
  /// the named portions, plus the standard serving if no portion has that size.
  List<Portion> get portionChoices => [
    ...portions,
    if (!portions.any((p) => p.size == servingSize))
      Portion(nameAr: 'حصة', nameEn: 'serving', size: servingSize),
  ];

  /// Name in the user's language.
  String name({required bool arabic}) => arabic ? nameAr : nameEn;

  /// Nutrients for a given amount (same unit as [servingUnit]).
  Nutrients forAmount(double amount) {
    final f = amount / servingSize;
    return Nutrients(
      calories: perServing.calories * f,
      proteinG: perServing.proteinG * f,
      carbsG: perServing.carbsG * f,
      fatG: perServing.fatG * f,
    );
  }

  /// True if [query] appears in the English or Arabic name.
  bool matches(String query) {
    final q = normalizeArabic(query.trim().toLowerCase());
    return q.isEmpty ||
        nameEn.toLowerCase().contains(q) ||
        normalizeArabic(nameAr).contains(q);
  }

  factory Food.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return Food(
      id: doc.id,
      nameEn: d['nameEn'] as String? ?? '',
      nameAr: d['nameAr'] as String? ?? '',
      servingSize: (d['servingSize'] as num?)?.toDouble() ?? 100,
      servingUnit: d['servingUnit'] as String? ?? 'g',
      perServing: Nutrients.fromMap(d['perServing'] as Map<String, dynamic>?),
      portions: ((d['portions'] as List?) ?? [])
          .map((e) => Portion.fromMap(Map<String, dynamic>.from(e as Map)))
          .toList(),
      verified: d['verified'] as bool? ?? false,
    );
  }

  /// The fields [Food.fromFirestore] reads. The ID is the document's name.
  Map<String, dynamic> toMap() => {
    'nameEn': nameEn,
    'nameAr': nameAr,
    'servingSize': servingSize,
    'servingUnit': servingUnit,
    'perServing': perServing.toMap(),
    'portions': [for (final p in portions) p.toMap()],
    'verified': verified,
  };
}

/// Makes Arabic search forgiving: "أرز", "ارز" and "إرز" all match, and so do
/// "ة"/"ه" and "ى"/"ي". Also removes tashkeel (diacritics).
String normalizeArabic(String s) => s
    .replaceAll(RegExp('[ً-ْـ]'), '')
    .replaceAll(RegExp('[أإآ]'), 'ا')
    .replaceAll('ة', 'ه')
    .replaceAll('ى', 'ي');
