import 'package:flutter_test/flutter_test.dart';

import 'package:lawlink/app/routes.dart';
import 'package:lawlink/features/profile/domain/user_role.dart';

void main() {
  group('AppRoutes.homeFor', () {
    test('sends each role to its own home', () {
      expect(AppRoutes.homeFor(UserRole.client), '/client/home');
      expect(AppRoutes.homeFor(UserRole.lawyer), '/lawyer/dashboard');
      expect(AppRoutes.homeFor(UserRole.admin), '/admin');
    });
  });

  group('AppRoutes.isAllowed (role guard)', () {
    test('clients cannot open lawyer or admin pages', () {
      expect(
        AppRoutes.isAllowed('/lawyer/dashboard', UserRole.client),
        isFalse,
      );
      expect(
        AppRoutes.isAllowed('/lawyer/manage-slots', UserRole.client),
        isFalse,
      );
      expect(
        AppRoutes.isAllowed('/admin/verify-lawyers', UserRole.client),
        isFalse,
      );
    });

    test('lawyers cannot open client or admin pages', () {
      expect(AppRoutes.isAllowed('/client/home', UserRole.lawyer), isFalse);
      expect(AppRoutes.isAllowed('/admin', UserRole.lawyer), isFalse);
    });

    test('shared pages are open to every signed-in role', () {
      for (final role in UserRole.values) {
        expect(AppRoutes.isAllowed(AppRoutes.notifications, role), isTrue);
      }
    });

    test('prefix matching does not leak (/administrator is not /admin)', () {
      expect(AppRoutes.isAllowed('/administrator', UserRole.client), isTrue);
    });
  });

  group('id-based detail routes', () {
    const id = '11111111-1111-4111-8111-111111111111';

    test('builders produce the documented URLs', () {
      expect(AppRoutes.lawyerProfile(id), '/lawyers/$id');
      expect(AppRoutes.lawyerBooking(id), '/lawyers/$id/book');
      expect(AppRoutes.chat(id), '/chats/$id');
      expect(AppRoutes.appointmentNotes(id), '/appointments/$id/notes');
      expect(AppRoutes.adminLawyer(id), '/admin/lawyers/$id');
    });

    test('lawyer profiles: clients and admins, not lawyers', () {
      final path = AppRoutes.lawyerProfile(id);
      expect(AppRoutes.isAllowed(path, UserRole.client), isTrue);
      expect(AppRoutes.isAllowed(path, UserRole.admin), isTrue);
      expect(AppRoutes.isAllowed(path, UserRole.lawyer), isFalse);
    });

    test('booking is for clients only', () {
      final path = AppRoutes.lawyerBooking(id);
      expect(AppRoutes.isAllowed(path, UserRole.client), isTrue);
      expect(AppRoutes.isAllowed(path, UserRole.admin), isFalse);
      expect(AppRoutes.isAllowed(path, UserRole.lawyer), isFalse);
    });

    test('chats and meeting notes: the two parties, not admins', () {
      for (final path in [AppRoutes.chat(id), AppRoutes.appointmentNotes(id)]) {
        expect(AppRoutes.isAllowed(path, UserRole.client), isTrue);
        expect(AppRoutes.isAllowed(path, UserRole.lawyer), isTrue);
        expect(AppRoutes.isAllowed(path, UserRole.admin), isFalse);
      }
    });

    test('admin review is admin only', () {
      final path = AppRoutes.adminLawyer(id);
      expect(AppRoutes.isAllowed(path, UserRole.admin), isTrue);
      expect(AppRoutes.isAllowed(path, UserRole.client), isFalse);
      expect(AppRoutes.isAllowed(path, UserRole.lawyer), isFalse);
    });

    test('query strings do not change the decision', () {
      expect(
        AppRoutes.isAllowed('${AppRoutes.chat(id)}?from=push', UserRole.admin),
        isFalse,
      );
    });

    test('/lawyer/... (lawyer shell) is not confused with /lawyers/...', () {
      expect(
        AppRoutes.isAllowed('/lawyer/dashboard', UserRole.client),
        isFalse,
      );
      expect(AppRoutes.isAllowed('/lawyers/$id', UserRole.client), isTrue);
    });
  });

  test('unknown tab names fall back to the first tab', () {
    expect(ClientTab.fromName('nope'), ClientTab.home);
    expect(LawyerTab.fromName(null), LawyerTab.dashboard);
  });
}
