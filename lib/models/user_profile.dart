import 'package:cloud_firestore/cloud_firestore.dart';

enum Goal { lose, maintain, gain }

enum ActivityLevel { sedentary, light, moderate, active, veryActive }

/// The `users/{userId}` document. Body/goal fields are null until the user
/// fills in their profile.
class UserProfile {
  const UserProfile({
    required this.id,
    this.displayName,
    this.email,
    this.photoUrl,
    this.sex,
    this.birthDate,
    this.ageYears,
    this.heightCm,
    this.weightKg,
    this.targetWeightKg,
    this.activityLevel,
    this.goal,
    this.dailyCalorieTarget,
    this.restrictions = const [],
  });

  final String id;
  final String? displayName;
  final String? email;
  final String? photoUrl;
  final String? sex;
  final DateTime? birthDate;

  /// Age explicitly supplied by the user at their most recent profile save.
  final int? ageYears;

  int? ageForProfile(DateTime today) {
    if (ageYears != null) return ageYears;
    final birth = birthDate;
    if (birth == null) return null;
    final hasHadBirthday =
        today.month > birth.month ||
        (today.month == birth.month && today.day >= birth.day);
    return today.year - birth.year - (hasHadBirthday ? 0 : 1);
  }

  final double? heightCm;
  final double? weightKg;
  final double? targetWeightKg;
  final ActivityLevel? activityLevel;
  final Goal? goal;
  final double? dailyCalorieTarget;

  /// What the user can't or won't eat: "vegetarian", "lactose_free",
  /// "gluten_free", "nut_allergy", "less_sugar", or their own words.
  final List<String> restrictions;

  factory UserProfile.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final d = doc.data() ?? {};
    return UserProfile(
      id: doc.id,
      displayName: d['displayName'] as String?,
      email: d['email'] as String?,
      photoUrl: d['photoUrl'] as String?,
      sex: d['sex'] as String?,
      birthDate: (d['birthDate'] as Timestamp?)?.toDate(),
      ageYears: (d['ageYears'] as num?)?.toInt(),
      heightCm: (d['heightCm'] as num?)?.toDouble(),
      weightKg: (d['weightKg'] as num?)?.toDouble(),
      targetWeightKg: (d['targetWeightKg'] as num?)?.toDouble(),
      activityLevel: switch (d['activityLevel']) {
        'very_active' => ActivityLevel.veryActive,
        final String s => ActivityLevel.values.asNameMap()[s],
        _ => null,
      },
      goal: Goal.values.asNameMap()[d['goal']],
      dailyCalorieTarget: (d['dailyCalorieTarget'] as num?)?.toDouble(),
      restrictions: [...?(d['restrictions'] as List?)?.whereType<String>()],
    );
  }
}
