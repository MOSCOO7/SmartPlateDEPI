import 'package:flutter_test/flutter_test.dart';
import 'package:smartplate/models/user_profile.dart';

void main() {
  test('reported age requires no manufactured birthday', () {
    const profile = UserProfile(id: 'test-uid', ageYears: 30);
    expect(profile.ageForProfile(DateTime(2026, 12, 6)), 30);
    expect(profile.birthDate, isNull);
  });

  test('legacy birth dates derive an age using the birthday boundary', () {
    final profile = UserProfile(
      id: 'test-uid',
      birthDate: DateTime(1996, 12, 6),
    );
    expect(profile.ageForProfile(DateTime(2026, 12, 5)), 29);
    expect(profile.ageForProfile(DateTime(2026, 12, 6)), 30);
  });

  test('a reported age takes priority over a legacy stored birth date', () {
    final profile = UserProfile(
      id: 'test-uid',
      ageYears: 31,
      birthDate: DateTime(1996, 12, 6),
    );
    expect(profile.ageForProfile(DateTime(2026, 12, 6)), 31);
    expect(profile.birthDate, DateTime(1996, 12, 6));
  });
}
