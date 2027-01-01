import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lawlink/core/errors/app_exception.dart';
import 'package:lawlink/features/admin/data/admin_repository.dart';
import 'package:lawlink/features/lawyers/domain/lawyer.dart';

/// All lawyers, newest signup first (admin verification panel).
final adminLawyersProvider = FutureProvider<List<Lawyer>>(
  (ref) => ref.watch(adminRepositoryProvider).fetchAllLawyers(),
);

/// One lawyer application for `/admin/lawyers/:id`.
final adminLawyerProvider = FutureProvider.autoDispose.family<Lawyer?, String>(
  (ref, lawyerId) => ref.watch(adminRepositoryProvider).fetchLawyer(lawyerId),
);

/// Verify / reject actions for one lawyer. State is "an action is running".
final lawyerReviewProvider = NotifierProvider.autoDispose
    .family<LawyerReviewNotifier, bool, String>(LawyerReviewNotifier.new);

class LawyerReviewNotifier extends Notifier<bool> {
  LawyerReviewNotifier(this.lawyerId);

  final String lawyerId;

  static const maxReasonLength = 500;

  @override
  bool build() => false;

  /// The lawyer sees this reason on their dashboard, so it is required.
  static String? validateReason(String? reason) {
    final text = reason?.trim() ?? '';
    if (text.isEmpty)
      return 'Please give a reason so the lawyer knows what to fix.';
    if (text.length > maxReasonLength) {
      return 'Keep the reason under $maxReasonLength characters.';
    }
    return null;
  }

  Future<void> verify() =>
      _run(() => ref.read(adminRepositoryProvider).verifyLawyer(lawyerId));

  /// Throws [ValidationException] for an invalid reason.
  Future<void> reject(String reason) {
    final problem = validateReason(reason);
    if (problem != null) throw ValidationException(problem);
    return _run(
      () => ref
          .read(adminRepositoryProvider)
          .rejectLawyer(lawyerId, reason.trim()),
    );
  }

  Future<void> _run(Future<void> Function() action) async {
    if (state) return;
    state = true;
    try {
      await action();
      ref
        ..invalidate(adminLawyersProvider)
        ..invalidate(adminLawyerProvider(lawyerId));
    } catch (e, st) {
      throw AppException.from(e, st);
    } finally {
      if (ref.mounted) state = false;
    }
  }
}
