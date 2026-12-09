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

  test('unknown tab names fall back to the first tab', () {
    expect(ClientTab.fromName('nope'), ClientTab.home);
    expect(LawyerTab.fromName(null), LawyerTab.dashboard);
  });
}
