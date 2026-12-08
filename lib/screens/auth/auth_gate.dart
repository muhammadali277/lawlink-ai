import 'dart:async';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/log.dart';
import '../../services/auth_service.dart';
import '../../services/role_service.dart';
import '../admin/admin_dashboard.dart';
import '../client/client_main_screen.dart';
import '../lawyer/lawyer_main_screen.dart';
import 'login_screen.dart';

/// Decides which shell to show based on the auth session and the user's role.
///
/// Handles the three states that previously left users on an endless spinner:
/// loading, failed to load, and "signed in but no profile row".
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  final SupabaseClient _supabase = Supabase.instance.client;

  late final StreamSubscription<AuthState> _authSub;
  Session? _session;
  Future<Map<String, dynamic>?>? _profileFuture;

  @override
  void initState() {
    super.initState();
    _session = _supabase.auth.currentSession;
    _loadProfile();

    _authSub = _supabase.auth.onAuthStateChange.listen((data) {
      if (!mounted) return;
      final userChanged = data.session?.user.id != _session?.user.id;
      _session = data.session;
      if (userChanged) _loadProfile();
      setState(() {});
    });
  }

  @override
  void dispose() {
    _authSub.cancel();
    super.dispose();
  }

  void _loadProfile() {
    _profileFuture = _session == null ? null : RoleService().getUserData();
  }

  void _retry() => setState(_loadProfile);

  @override
  Widget build(BuildContext context) {
    if (_session == null) return const LoginScreen();

    return FutureBuilder<Map<String, dynamic>?>(
      future: _profileFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasError || snapshot.data == null) {
          if (snapshot.hasError) {
            logDebug('Loading profile failed', snapshot.error);
          }
          return _ProfileErrorView(
            message: snapshot.hasError
                ? "We couldn't load your account. Check your connection and try again."
                : "Your account profile is incomplete. Please sign in again or contact support.",
            onRetry: _retry,
          );
        }

        switch (snapshot.data!['role']) {
          case 'admin':
            return const AdminDashboard();
          case 'lawyer':
            return const LawyerMainScreen();
          default:
            return const ClientMainScreen();
        }
      },
    );
  }
}

class _ProfileErrorView extends StatelessWidget {
  const _ProfileErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 48),
              const SizedBox(height: 16),
              Text(message, textAlign: TextAlign.center),
              const SizedBox(height: 24),
              FilledButton(onPressed: onRetry, child: const Text('Try again')),
              TextButton(
                onPressed: () => AuthService().logout(),
                child: const Text('Sign out'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
