import 'package:cloud_firestore/cloud_firestore.dart';

import '../../models/user_profile.dart';

abstract class ProfileRepository {
  Future<UserProfile?> getProfile(String userId);

  Stream<UserProfile?> watchProfile(String userId);

  Future<void> saveProfile(
    UserProfile profile, {
    bool clearTargetWeight = false,
  });
}

class FirestoreProfileRepository implements ProfileRepository {
  FirestoreProfileRepository(this._db);

  final FirebaseFirestore _db;

  DocumentReference<Map<String, dynamic>> _profile(String userId) =>
      _db.collection('users').doc(userId);

  @override
  Future<UserProfile?> getProfile(String userId) async {
    final doc = await _profile(userId).get();
    return doc.exists ? UserProfile.fromFirestore(doc) : null;
  }

  @override
  Stream<UserProfile?> watchProfile(String userId) {
    return _profile(userId)
        .snapshots()
        .map((doc) => doc.exists ? UserProfile.fromFirestore(doc) : null);
  }

  @override
  Future<void> saveProfile(
    UserProfile profile, {
    bool clearTargetWeight = false,
  }) {
    return _profile(profile.id).set({
      if (profile.displayName != null) 'displayName': profile.displayName,
      if (profile.email != null) 'email': profile.email,
      if (profile.photoUrl != null) 'photoUrl': profile.photoUrl,
      if (profile.sex != null) 'sex': profile.sex,
      if (profile.birthDate != null)
        'birthDate': Timestamp.fromDate(profile.birthDate!),
      if (profile.ageYears != null) 'ageYears': profile.ageYears,
      if (profile.heightCm != null) 'heightCm': profile.heightCm,
      if (profile.weightKg != null) 'weightKg': profile.weightKg,
      if (clearTargetWeight)
        'targetWeightKg': FieldValue.delete()
      else if (profile.targetWeightKg != null)
        'targetWeightKg': profile.targetWeightKg,
      if (profile.activityLevel != null)
        'activityLevel': profile.activityLevel == ActivityLevel.veryActive
            ? 'very_active'
            : profile.activityLevel!.name,
      if (profile.goal != null) 'goal': profile.goal!.name,
      if (profile.dailyCalorieTarget != null)
        'dailyCalorieTarget': profile.dailyCalorieTarget,
      'restrictions': profile.restrictions,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}
