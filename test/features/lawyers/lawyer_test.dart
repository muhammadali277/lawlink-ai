import 'package:flutter_test/flutter_test.dart';

import 'package:lawlink/features/lawyers/domain/lawyer.dart';

void main() {
  test('Lawyer.fromMap tolerates numeric strings and missing fields', () {
    final l = Lawyer.fromMap({
      'id': 'l1',
      'name': 'Adv. Khan',
      'experience_years': '7',
      'fee': 5000,
      'verification_status': 'verified',
    });

    expect(l.experienceYears, 7);
    expect(l.fee, 5000);
    expect(l.isVerified, isTrue);
    expect(l.city, '');
    expect(l.email, isNull);
    expect(l.profileImage, isNull);
  });

  test('unknown verification defaults to pending', () {
    final l = Lawyer.fromMap({'id': 'l1', 'name': 'X'});
    expect(l.verificationStatus, VerificationStatus.pending);
    expect(l.isVerified, isFalse);
  });
}
