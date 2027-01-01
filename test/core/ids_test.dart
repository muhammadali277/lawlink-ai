import 'package:flutter_test/flutter_test.dart';

import 'package:lawlink/core/utils/ids.dart';

void main() {
  test('isUuid accepts canonical UUIDs in any case', () {
    expect(isUuid('11111111-1111-4111-8111-111111111111'), isTrue);
    expect(isUuid('ABCDEF01-2345-4789-ABCD-EF0123456789'), isTrue);
  });

  test('isUuid rejects anything else before it reaches the database', () {
    for (final bad in [
      null,
      '',
      'abc',
      '123',
      '11111111111141118111111111111111',
      '11111111-1111-4111-8111-11111111111', // one short
      "11111111-1111-4111-8111-111111111111' or 1=1",
      '../11111111-1111-4111-8111-111111111111',
    ]) {
      expect(isUuid(bad), isFalse, reason: '$bad');
    }
  });
}
