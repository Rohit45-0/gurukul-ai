import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:universal_html/html.dart' as html;

import 'supabase_service.dart';

enum AppUserRole { admin, teacher, student }

extension AppUserRoleDetails on AppUserRole {
  String get label {
    switch (this) {
      case AppUserRole.admin:
        return 'Admin';
      case AppUserRole.teacher:
        return 'Teacher';
      case AppUserRole.student:
        return 'Student';
    }
  }

  String get storageValue {
    switch (this) {
      case AppUserRole.admin:
        return 'admin';
      case AppUserRole.teacher:
        return 'teacher';
      case AppUserRole.student:
        return 'student';
    }
  }
}

AppUserRole appUserRoleFromStorage(String? value) {
  switch (value) {
    case 'admin':
      return AppUserRole.admin;
    case 'student':
      return AppUserRole.student;
    case 'teacher':
    default:
      return AppUserRole.teacher;
  }
}

class AuthSetupException implements Exception {
  final String message;

  const AuthSetupException(this.message);

  @override
  String toString() => message;
}

class AuthService {
  static const String _roleKey = 'teacherdesk_preferred_role';
  static const String _signedOutKey = 'teacherdesk_signed_out';
  static const List<String> _googleAuthScopes = <String>[
    'email',
    'profile',
    'openid',
  ];

  static const String _webClientId = String.fromEnvironment(
    'GOOGLE_WEB_CLIENT_ID',
    defaultValue: '',
  );
  static const String _configuredRedirectUrl = String.fromEnvironment(
    'AUTH_REDIRECT_URL',
    defaultValue: '',
  );

  static bool get hasSupabaseConfig => SupabaseService.isConfigured;
  static bool get isReady => SupabaseService.isInitialized;
  static bool get isSignedIn =>
      SupabaseService.isInitialized && _client.auth.currentSession != null;

  static SupabaseClient get _client {
    if (!SupabaseService.isInitialized) {
      throw const AuthSetupException(
        'Supabase is not configured. Run with --dart-define-from-file=env.json.',
      );
    }
    return Supabase.instance.client;
  }

  static Future<AppUserRole> preferredRole() async {
    final prefs = await SharedPreferences.getInstance();
    return appUserRoleFromStorage(prefs.getString(_roleKey));
  }

  static Future<void> setPreferredRole(AppUserRole role) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_roleKey, role.storageValue);
  }

  static Future<bool> isSignedOutLocally() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_signedOutKey) ?? false;
  }

  static Future<void> _clearSignedOutMarker() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_signedOutKey);
  }

  static Future<void> prepareSignOut() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_signedOutKey, true);

    if (kIsWeb) {
      _clearWebAuthStorage();
    }
  }

  static String? get currentUserEmail =>
      SupabaseService.isInitialized ? _client.auth.currentUser?.email : null;

  static String get _webRedirectUrl {
    if (_configuredRedirectUrl.isNotEmpty) return _configuredRedirectUrl;
    if (!kIsWeb || !Uri.base.hasAuthority) return '';

    return '${Uri.base.scheme}://${Uri.base.authority}';
  }

  static bool isCanceledSignIn(Object error) {
    return error is GoogleSignInException &&
        error.code == GoogleSignInExceptionCode.canceled;
  }

  static Future<bool> signInWithGoogle({AppUserRole? role}) async {
    await _clearSignedOutMarker();
    if (role != null) {
      await setPreferredRole(role);
    }

    final client = _client;

    if (kIsWeb) {
      final redirectUrl = _webRedirectUrl;
      await client.auth.signInWithOAuth(
        OAuthProvider.google,
        redirectTo: redirectUrl.isEmpty ? null : redirectUrl,
        queryParams: const {'prompt': 'select_account'},
      );
      return false;
    }

    if (_webClientId.isEmpty || _webClientId == 'your_google_web_client_id') {
      throw const AuthSetupException(
        'GOOGLE_WEB_CLIENT_ID is missing. Add your Google web OAuth client ID to env.json.',
      );
    }

    final googleSignIn = GoogleSignIn.instance;
    await googleSignIn.initialize(serverClientId: _webClientId);

    GoogleSignInAccount? googleUser;
    final lightweightAuth = googleSignIn.attemptLightweightAuthentication();
    if (lightweightAuth != null) {
      googleUser = await lightweightAuth;
    }

    googleUser ??= await googleSignIn.authenticate(
      scopeHint: _googleAuthScopes,
    );

    final googleAuth = googleUser.authentication;
    final idToken = googleAuth.idToken;

    if (idToken == null) {
      throw const AuthSetupException(
        'Google did not return an ID token. Check the web OAuth client ID.',
      );
    }

    final authorization =
        await googleUser.authorizationClient.authorizationForScopes(
          _googleAuthScopes,
        ) ??
        await googleUser.authorizationClient.authorizeScopes(_googleAuthScopes);

    await client.auth.signInWithIdToken(
      provider: OAuthProvider.google,
      idToken: idToken,
      accessToken: authorization.accessToken,
    );
    return true;
  }

  static Future<void> signOut() async {
    await prepareSignOut();
    await finishSignOut();
  }

  static Future<void> finishSignOut() async {
    if (SupabaseService.isInitialized) {
      try {
        await _client.auth.signOut().timeout(const Duration(seconds: 6));
      } catch (_) {
        // Continue with local cleanup so the UI can still leave the signed-in area.
      }
    }

    if (kIsWeb) {
      _clearWebAuthStorage();
      return;
    }

    try {
      await GoogleSignIn.instance.signOut().timeout(const Duration(seconds: 4));
    } catch (_) {
      // The app can sign out of Supabase even if Google Sign-In was never initialized.
    }
  }

  static void _clearWebAuthStorage() {
    final stores = [html.window.localStorage, html.window.sessionStorage];

    for (final store in stores) {
      final keys = List<String>.from(store.keys);
      for (final key in keys) {
        final normalized = key.toLowerCase();
        final isAuthKey =
            normalized.startsWith('sb-') ||
            normalized.contains('supabase') ||
            normalized.contains('gotrue') ||
            normalized == 'g_state';

        if (isAuthKey) {
          store.remove(key);
        }
      }
    }
  }
}
