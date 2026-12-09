import 'package:flutter_test/flutter_test.dart';

import 'package:lawlink/core/utils/json_parsing.dart';

void main() {
  test('nonEmptyString trims and turns blanks into null', () {
    expect(nonEmptyString('  Ali  '), 'Ali');
    expect(nonEmptyString('   '), isNull);
    expect(nonEmptyString(null), isNull);
  });

  test('parseInt accepts ints, nums and numeric strings', () {
    expect(parseInt(5), 5);
    expect(parseInt(5.9), 5);
    expect(parseInt('12'), 12);
    expect(parseInt('abc', fallback: 3), 3);
    expect(parseInt(null), 0);
  });

  test('toDateKey zero-pads and ignores time of day', () {
    expect(toDateKey(DateTime(2026, 3, 7, 23, 59)), '2026-03-07');
  });

  test('parseDateTimeOr falls back for invalid input', () {
    final fallback = DateTime(2000);
    expect(parseDateTimeOr('nope', fallback: fallback), fallback);
    expect(
      parseDateTimeOr('2026-01-02T03:04:05Z').toUtc(),
      DateTime.utc(2026, 1, 2, 3, 4, 5),
    );
  });

  test(
    'parseDateTimeOr returns local time for the same instant (any device timezone)',
    () {
      final parsed = parseDateTimeOr('2026-12-01T12:10:00Z');
      expect(parsed.isUtc, isFalse);
      expect(
        parsed.isAtSameMomentAs(DateTime.utc(2026, 12, 1, 12, 10)),
        isTrue,
      );
      expect(parsed.toUtc(), DateTime.utc(2026, 12, 1, 12, 10));
    },
  );
}
