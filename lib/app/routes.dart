import 'package:lawlink/features/profile/domain/user_role.dart';

/// Every URL in the app. Use these constants with `context.go` / `context.push`
/// instead of hard-coding strings.
abstract final class AppRoutes {
  static const splash = '/';
  static const login = '/login';
  static const signup = '/signup';
  static const accountProblem = '/account-problem';

  // Client shell: /client/home | /client/appointments | /client/chats | /client/profile
  static const clientShell = '/client';
  static String client(ClientTab tab) => '$clientShell/${tab.name}';

  // Lawyer shell: /lawyer/dashboard | /lawyer/appointments | /lawyer/chats | /lawyer/profile
  static const lawyerShell = '/lawyer';
  static String lawyer(LawyerTab tab) => '$lawyerShell/${tab.name}';
  static const lawyerSlots = '/lawyer/manage-slots';

  static const admin = '/admin';
  static const adminVerifyLawyers = '/admin/verify-lawyers';

  static const notifications = '/notifications';

  /// Landing page for a signed-in user.
  static String homeFor(UserRole role) => switch (role) {
    UserRole.admin => admin,
    UserRole.lawyer => lawyer(LawyerTab.dashboard),
    UserRole.client => client(ClientTab.home),
  };

  /// Pages anyone can see without signing in.
  static bool isPublic(String location) =>
      location == login || location == signup;

  /// Role guard: may [role] open [location]?
  static bool isAllowed(String location, UserRole role) {
    bool under(String prefix) =>
        location == prefix || location.startsWith('$prefix/');
    if (under(admin)) return role == UserRole.admin;
    if (under(lawyerShell)) return role == UserRole.lawyer;
    if (under(clientShell)) return role == UserRole.client;
    return true; // shared pages, e.g. /notifications
  }
}

/// Bottom-navigation tabs of the client shell, in display order.
enum ClientTab {
  home,
  appointments,
  chats,
  profile;

  static ClientTab fromName(String? name) => ClientTab.values.firstWhere(
    (t) => t.name == name,
    orElse: () => ClientTab.home,
  );
}

/// Bottom-navigation tabs of the lawyer shell, in display order.
enum LawyerTab {
  dashboard,
  appointments,
  chats,
  profile;

  static LawyerTab fromName(String? name) => LawyerTab.values.firstWhere(
    (t) => t.name == name,
    orElse: () => LawyerTab.dashboard,
  );
}
