import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lawlink/core/errors/app_exception.dart';
import 'package:lawlink/features/admin/data/admin_repository.dart';
import 'package:lawlink/features/admin/presentation/providers/admin_providers.dart';
import 'package:lawlink/features/lawyers/domain/lawyer.dart';

import '../support/fakes.dart';

void main() {
  late FakeAdminRepository repo;
  late ProviderContainer container;

  LawyerReviewNotifier review() =>
      container.read(lawyerReviewProvider(lawyerId).notifier);

  setUp(() {
    repo = FakeAdminRepository(
      lawyers: {lawyerId: verifiedLawyer(status: VerificationStatus.pending)},
    );
    container = ProviderContainer(
      overrides: [adminRepositoryProvider.overrideWithValue(repo)],
    );
    container.listen(lawyerReviewProvider(lawyerId), (_, __) {});
  });
  tearDown(() => container.dispose());

  test('a rejection reason is required and bounded', () {
    expect(LawyerReviewNotifier.validateReason('  '), isNotNull);
    expect(
      LawyerReviewNotifier.validateReason(
        'x' * (LawyerReviewNotifier.maxReasonLength + 1),
      ),
      isNotNull,
    );
    expect(LawyerReviewNotifier.validateReason('License not legible'), isNull);
  });

  test('an empty reason never reaches the server', () async {
    expect(() => review().reject('   '), throwsA(isA<ValidationException>()));
    expect(repo.rejected, isEmpty);
  });

  test('reject sends the trimmed reason', () async {
    await review().reject('  License number not found  ');
    expect(repo.rejected.single.reason, 'License number not found');
    expect(container.read(lawyerReviewProvider(lawyerId)), isFalse);
  });

  test(
    'verify refreshes the lawyer so the page shows the new status',
    () async {
      container.listen(adminLawyerProvider(lawyerId), (_, __) {});
      await container.read(adminLawyerProvider(lawyerId).future);

      await review().verify();

      expect(repo.verified, [lawyerId]);
      // The cached application was invalidated and loaded again.
      await container.read(adminLawyerProvider(lawyerId).future);
      expect(repo.lawyerFetches, 2);
    },
  );
}
