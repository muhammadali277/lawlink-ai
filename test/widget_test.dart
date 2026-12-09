import 'package:flutter_test/flutter_test.dart';

import 'package:lawlink/core/config/env.dart';

// Real widget/integration tests arrive in Phase 5. This placeholder replaces
// the default counter test (which did not match this app and always failed).
void main() {
  test('Env reports required build-time values that are missing', () {
    // `flutter test` runs without --dart-define, so both must be reported.
    expect(
      Env.missing,
      containsAll(['SUPABASE_URL', 'SUPABASE_PUBLISHABLE_KEY']),
    );
  });
}
