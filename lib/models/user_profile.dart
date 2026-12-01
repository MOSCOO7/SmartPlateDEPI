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
    this.heightCm,
    this.weightKg,
    this.activityLevel,
    this.goal,
    this.dailyCalorieTarget,
  });

  final String id;
  final String? displayName;
  final String? email;
  final String? photoUrl;
  final String? sex;
  final DateTime? birthDate;
  final double? heightCm;
  final double? weightKg;
  final ActivityLevel? activityLevel;
  final Goal? goal;
  final double? dailyCalorieTarget;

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
      heightCm: (d['heightCm'] as num?)?.toDouble(),
      weightKg: (d['weightKg'] as num?)?.toDouble(),
      activityLevel: switch (d['activityLevel']) {
        'very_active' => ActivityLevel.veryActive,
        final String s => ActivityLevel.values.asNameMap()[s],
        _ => null,
      },
      goal: Goal.values.asNameMap()[d['goal']],
      dailyCalorieTarget: (d['dailyCalorieTarget'] as num?)?.toDouble(),
    );
  }
}
