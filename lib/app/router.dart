import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lawlink/app/not_found_screen.dart';
import 'package:lawlink/app/routes.dart';
import 'package:lawlink/core/navigation/app_keys.dart';
import 'package:lawlink/features/admin/presentation/admin_dashboard.dart';
import 'package:lawlink/features/admin/presentation/verify_lawyers_screen.dart';
import 'package:lawlink/features/appointments/presentation/manage_slots_screen.dart';
import 'package:lawlink/features/auth/presentation/account_problem_screen.dart';
import 'package:lawlink/features/auth/presentation/login_screen.dart';
import 'package:lawlink/features/auth/presentation/providers/session_providers.dart';
import 'package:lawlink/features/auth/presentation/signup_screen.dart';
import 'package:lawlink/features/auth/presentation/splash_screen.dart';
import 'package:lawlink/features/notifications/presentation/notification_screen.dart';
import 'package:lawlink/features/shell/presentation/client_main_screen.dart';
import 'package:lawlink/features/shell/presentation/lawyer_main_screen.dart';

/// App-wide router with URL-based routes and auth/role guards.
///
/// The guard re-runs whenever the signed-in user or their profile changes,
/// so signing in/out anywhere in the app navigates automatically.
final routerProvider = Provider<GoRouter>((ref) {
  final refresh = _RouterRefresh(ref);

  final router = GoRouter(
    navigatorKey: navigatorKey,
    initialLocation: AppRoutes.splash,
    refreshListenable: refresh,
    redirect: (context, state) => _guard(ref, state),
    errorBuilder: (context, state) => const NotFoundScreen(),
    routes: [
      GoRoute(path: AppRoutes.splash, builder: (_, __) => const SplashScreen()),
      GoRoute(path: AppRoutes.login, builder: (_, __) => const LoginScreen()),
      GoRoute(path: AppRoutes.signup, builder: (_, __) => const SignupScreen()),
      GoRoute(
        path: AppRoutes.accountProblem,
        builder: (_, __) => const AccountProblemScreen(),
      ),

      // ---- Client -----------------------------------------------------------
      GoRoute(
        path: AppRoutes.clientShell,
        redirect: (_, __) => AppRoutes.client(ClientTab.home),
      ),
      GoRoute(
        path: '${AppRoutes.clientShell}/:tab',
        // A constant page key keeps the same shell (and its tab state) alive
        // while only the :tab segment changes.
        pageBuilder: (_, state) => MaterialPage(
          key: const ValueKey('client-shell'),
          child: ClientMainScreen(
            initialIndex: ClientTab.fromName(state.pathParameters['tab']).index,
          ),
        ),
      ),

      // ---- Lawyer (specific paths before the :tab catch-all) -----------------
      GoRoute(
        path: AppRoutes.lawyerSlots,
        builder: (_, __) => const ManageSlotsScreen(),
      ),
      GoRoute(
        path: AppRoutes.lawyerShell,
        redirect: (_, __) => AppRoutes.lawyer(LawyerTab.dashboard),
      ),
      GoRoute(
        path: '${AppRoutes.lawyerShell}/:tab',
        pageBuilder: (_, state) => MaterialPage(
          key: const ValueKey('lawyer-shell'),
          child: LawyerMainScreen(
            initialIndex: LawyerTab.fromName(state.pathParameters['tab']).index,
          ),
        ),
      ),

      // ---- Admin ------------------------------------------------------------
      GoRoute(
        path: AppRoutes.admin,
        builder: (_, __) => const AdminDashboard(),
      ),
      GoRoute(
        path: AppRoutes.adminVerifyLawyers,
        builder: (_, __) => const VerifyLawyersScreen(),
      ),

      // ---- Shared -----------------------------------------------------------
      GoRoute(
        path: AppRoutes.notifications,
        builder: (_, __) => const NotificationScreen(),
      ),
    ],
  );

  ref.onDispose(() {
    refresh.dispose();
    router.dispose();
  });
  return router;
});

/// Decides where the user may be. Returns null to stay, or a new location.
String? _guard(Ref ref, GoRouterState state) {
  final location = state.matchedLocation;
  final isPublic = AppRoutes.isPublic(location);

  // 1. Signed out → only public pages.
  if (ref.read(currentUserIdProvider) == null) {
    return isPublic ? null : AppRoutes.login;
  }

  // 2. Signed in, profile still loading → splash.
  final profile = ref.read(currentProfileProvider);
  if (profile.isLoading && !profile.hasValue) {
    return location == AppRoutes.splash ? null : AppRoutes.splash;
  }

  // 3. Profile failed to load or is missing → explain instead of spinning.
  final user = profile.value;
  if (profile.hasError || user == null) {
    return location == AppRoutes.accountProblem
        ? null
        : AppRoutes.accountProblem;
  }

  // 4. Signed in and ready → leave auth/transitional pages, enforce role.
  final home = AppRoutes.homeFor(user.role);
  if (isPublic ||
      location == AppRoutes.splash ||
      location == AppRoutes.accountProblem) {
    return home;
  }
  if (!AppRoutes.isAllowed(location, user.role)) return home;
  return null;
}

/// Bridges Riverpod → GoRouter: re-run redirects when auth state changes.
class _RouterRefresh extends ChangeNotifier {
  _RouterRefresh(Ref ref) {
    ref
      ..listen(currentUserIdProvider, (_, __) => notifyListeners())
      ..listen(currentProfileProvider, (_, __) => notifyListeners());
  }
}
