import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../services/auth_service.dart';
import '../../services/profile_service.dart';
import '../../services/supabase_service.dart';
import '../../theme/app_theme.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  StreamSubscription<AuthState>? _authSubscription;

  @override
  void initState() {
    super.initState();
    if (SupabaseService.isInitialized) {
      _authSubscription = Supabase.instance.client.auth.onAuthStateChange
          .listen((state) {
            if (!mounted) return;
            if (state.session == null) {
              Navigator.pushReplacementNamed(context, '/login');
            } else {
              _routeSignedInUser();
            }
          });
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _routeSignedInUser();
    });
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }

  String _routeForRole(AppUserRole role) {
    switch (role) {
      case AppUserRole.admin:
        return '/admin-dashboard';
      case AppUserRole.student:
        return '/student-home-screen';
      case AppUserRole.teacher:
        return '/home-screen';
    }
  }

  Future<void> _routeSignedInUser() async {
    if (!mounted) return;

    final isSignedOutLocally = await AuthService.isSignedOutLocally();
    if (!mounted) return;

    if (!SupabaseService.isInitialized ||
        isSignedOutLocally ||
        Supabase.instance.client.auth.currentSession == null) {
      if (isSignedOutLocally) {
        unawaited(AuthService.finishSignOut());
      }
      Navigator.pushReplacementNamed(context, '/login');
      return;
    }

    final profile = await ProfileService.completePendingOnboardingIfNeeded();
    if (!mounted) return;

    if (profile == null) {
      Navigator.pushReplacementNamed(context, '/login');
      return;
    }

    Navigator.pushReplacementNamed(context, _routeForRole(profile.role));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgColor,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(color: AppTheme.primary700),
            const SizedBox(height: 16),
            Text(
              'Opening TeacherDesk',
              style: GoogleFonts.manrope(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppTheme.textColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
