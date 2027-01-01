import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lawlink/app/app.dart';
import 'package:lawlink/app/router.dart';
import 'package:lawlink/features/auth/presentation/providers/session_providers.dart';
import 'package:lawlink/features/profile/domain/user_profile.dart';
import 'package:lawlink/features/profile/domain/user_role.dart';

import 'fakes.dart';

const clientUser = UserProfile(
  id: clientId,
  name: 'Bilal Ahmed',
  role: UserRole.client,
);
const lawyerUser = UserProfile(
  id: lawyerId,
  name: 'Ayesha Khan',
  role: UserRole.lawyer,
);
const adminUser = UserProfile(id: adminId, name: 'Admin', role: UserRole.admin);

/// Overrides for a session that starts at [location] as [user] (null =
/// signed out). Spread into a container's overrides with the fakes a test
/// needs.
List<dynamic> session({required String location, UserProfile? user}) => [
  initialLocationProvider.overrideWithValue(location),
  currentUserIdProvider.overrideWithValue(user?.id),
  currentProfileProvider.overrideWith((ref) async => user),
];

/// Pumps the real app (router, guards, theme) on a large surface, so whole
/// pages are laid out without scrolling.
Future<void> pumpApp(WidgetTester tester, ProviderContainer container) async {
  tester.view
    ..physicalSize = const Size(1200, 2400)
    ..devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  addTearDown(container.dispose);

  // The guard needs the profile resolved, as after a real sign-in.
  await container.read(currentProfileProvider.future);
  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const LawLinkApp()),
  );
  await settle(tester);
}

/// Lets futures resolve and pages build without waiting for endless
/// animations (spinners) like `pumpAndSettle` would.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

/// The URL the router is showing.
String currentLocation(ProviderContainer container) => container
    .read(routerProvider)
    .routerDelegate
    .currentConfiguration
    .uri
    .toString();
