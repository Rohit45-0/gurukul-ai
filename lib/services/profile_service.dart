import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'auth_service.dart';
import 'supabase_service.dart';

class AppUserProfile {
  final String? authUserId;
  final String email;
  final String fullName;
  final AppUserRole role;
  final String className;
  final String? rollNo;
  final String? subject;
  final String? parentMobile;

  const AppUserProfile({
    this.authUserId,
    required this.email,
    required this.fullName,
    required this.role,
    required this.className,
    this.rollNo,
    this.subject,
    this.parentMobile,
  });

  String get firstName => fullName.trim().split(RegExp(r'\s+')).first;

  Map<String, dynamic> toJson() {
    return {
      'authUserId': authUserId,
      'email': email,
      'fullName': fullName,
      'role': role.storageValue,
      'className': className,
      'rollNo': rollNo,
      'subject': subject,
      'parentMobile': parentMobile,
    };
  }

  Map<String, dynamic> toSupabaseRow() {
    return {
      'auth_user_id': authUserId,
      'email': email,
      'full_name': fullName,
      'role': role.storageValue,
      'class_name': className,
      'roll_no': rollNo,
      'subject': subject,
      'parent_mobile': parentMobile,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    };
  }

  AppUserProfile copyWith({String? authUserId, String? email}) {
    return AppUserProfile(
      authUserId: authUserId ?? this.authUserId,
      email: email ?? this.email,
      fullName: fullName,
      role: role,
      className: className,
      rollNo: rollNo,
      subject: subject,
      parentMobile: parentMobile,
    );
  }

  static AppUserProfile? fromJson(Map<String, dynamic>? json) {
    if (json == null) return null;
    final email = (json['email'] as String? ?? '').trim();
    final fullName = (json['fullName'] as String? ?? '').trim();
    final className = (json['className'] as String? ?? '').trim();
    if (email.isEmpty || fullName.isEmpty || className.isEmpty) return null;

    return AppUserProfile(
      authUserId: json['authUserId'] as String?,
      email: email,
      fullName: fullName,
      role: appUserRoleFromStorage(json['role'] as String?),
      className: className,
      rollNo: json['rollNo'] as String?,
      subject: json['subject'] as String?,
      parentMobile: json['parentMobile'] as String?,
    );
  }

  static AppUserProfile? fromSupabaseRow(Map<String, dynamic>? row) {
    if (row == null) return null;
    return fromJson({
      'authUserId': row['auth_user_id'],
      'email': row['email'],
      'fullName': row['full_name'],
      'role': row['role'],
      'className': row['class_name'],
      'rollNo': row['roll_no'],
      'subject': row['subject'],
      'parentMobile': row['parent_mobile'],
    });
  }
}

class OnboardingDraft {
  final String fullName;
  final AppUserRole role;
  final String className;
  final String? rollNo;
  final String? subject;
  final String? parentMobile;

  const OnboardingDraft({
    required this.fullName,
    required this.role,
    required this.className,
    this.rollNo,
    this.subject,
    this.parentMobile,
  });

  Map<String, dynamic> toJson() {
    return {
      'fullName': fullName,
      'role': role.storageValue,
      'className': className,
      'rollNo': rollNo,
      'subject': subject,
      'parentMobile': parentMobile,
    };
  }

  static OnboardingDraft? fromJson(Map<String, dynamic>? json) {
    if (json == null) return null;
    final fullName = (json['fullName'] as String? ?? '').trim();
    final className = (json['className'] as String? ?? '').trim();
    if (fullName.isEmpty || className.isEmpty) return null;

    return OnboardingDraft(
      fullName: fullName,
      role: appUserRoleFromStorage(json['role'] as String?),
      className: className,
      rollNo: json['rollNo'] as String?,
      subject: json['subject'] as String?,
      parentMobile: json['parentMobile'] as String?,
    );
  }
}

class ProfileService {
  static const String _pendingKey = 'teacherdesk_pending_onboarding';
  static const String _profilePrefix = 'teacherdesk_profile_';

  static Future<void> savePendingOnboarding(OnboardingDraft draft) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_pendingKey, jsonEncode(draft.toJson()));
    await AuthService.setPreferredRole(draft.role);
  }

  static Future<void> clearPendingOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_pendingKey);
  }

  static Future<OnboardingDraft?> pendingOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_pendingKey);
    if (raw == null) return null;

    try {
      return OnboardingDraft.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  static Future<AppUserProfile?> completePendingOnboardingIfNeeded() async {
    final user = SupabaseService.isInitialized
        ? Supabase.instance.client.auth.currentUser
        : null;
    if (user == null) return null;

    final draft = await pendingOnboarding();
    if (draft == null) {
      return profileForCurrentUser();
    }

    final email = user.email ?? '';
    final existingRemote = await _loadRemoteProfile(user.id, email);
    final existing = existingRemote ?? await _loadLocalProfile(email);
    if (existing != null) {
      final linkedProfile = existing.copyWith(
        authUserId: user.id,
        email: email.isNotEmpty ? email : existing.email,
      );
      await saveProfile(linkedProfile);
      await clearPendingOnboarding();
      return linkedProfile;
    }

    if (await isFullNameTaken(draft.fullName, exceptEmail: email)) {
      await clearPendingOnboarding();
      return null;
    }

    final profile = AppUserProfile(
      authUserId: user.id,
      email: email,
      fullName: draft.fullName,
      role: draft.role,
      className: draft.className,
      rollNo: draft.rollNo,
      subject: draft.subject,
      parentMobile: draft.parentMobile,
    );

    await saveProfile(profile);
    await clearPendingOnboarding();
    return profile;
  }

  static Future<AppUserProfile?> profileForCurrentUser() async {
    final user = SupabaseService.isInitialized
        ? Supabase.instance.client.auth.currentUser
        : null;
    if (user == null) return null;

    final remote = await _loadRemoteProfile(user.id, user.email);
    if (remote != null) {
      await _saveLocalProfile(remote);
      return remote;
    }

    final local = await _loadLocalProfile(user.email);
    if (local != null) return local.copyWith(authUserId: user.id);

    return null;
  }

  static Future<void> saveProfile(AppUserProfile profile) async {
    await _saveLocalProfile(profile);
    await AuthService.setPreferredRole(profile.role);

    if (!SupabaseService.isInitialized) return;

    try {
      await Supabase.instance.client
          .from('app_user_profiles')
          .upsert(profile.toSupabaseRow(), onConflict: 'email');
    } catch (_) {
      // Local persistence keeps the demo flow working even before the SQL migration is applied.
    }
  }

  static Future<bool> isFullNameTaken(
    String fullName, {
    String? exceptEmail,
  }) async {
    final normalizedName = fullName.trim();
    if (normalizedName.isEmpty || !SupabaseService.isInitialized) {
      return false;
    }

    final profile = await _loadRemoteProfileByFullName(normalizedName);
    if (profile == null) return false;

    final normalizedExceptEmail = exceptEmail?.trim().toLowerCase();
    if (normalizedExceptEmail == null || normalizedExceptEmail.isEmpty) {
      return true;
    }

    return profile.email.trim().toLowerCase() != normalizedExceptEmail;
  }

  static Future<List<AppUserProfile>> studentsForClass(String className) async {
    final normalizedClassName = className.trim();
    if (normalizedClassName.isEmpty || !SupabaseService.isInitialized) {
      return const [];
    }

    try {
      final rows = await Supabase.instance.client
          .from('app_user_profiles')
          .select()
          .eq('role', AppUserRole.student.storageValue)
          .eq('class_name', normalizedClassName)
          .order('roll_no', ascending: true);

      return (rows as List)
          .map(
            (row) => AppUserProfile.fromSupabaseRow(
              Map<String, dynamic>.from(row as Map),
            ),
          )
          .whereType<AppUserProfile>()
          .toList();
    } catch (_) {
      return const [];
    }
  }

  static Future<void> _saveLocalProfile(AppUserProfile profile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _localKey(profile.email),
      jsonEncode(profile.toJson()),
    );
  }

  static Future<AppUserProfile?> _loadLocalProfile(String? email) async {
    if (email == null || email.trim().isEmpty) return null;
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_localKey(email));
    if (raw == null) return null;

    try {
      return AppUserProfile.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  static Future<AppUserProfile?> _loadRemoteProfile(
    String authUserId,
    String? email,
  ) async {
    if (!SupabaseService.isInitialized) return null;

    try {
      final row = await Supabase.instance.client
          .from('app_user_profiles')
          .select()
          .eq('auth_user_id', authUserId)
          .maybeSingle();
      final profile = AppUserProfile.fromSupabaseRow(row);
      if (profile != null) return profile;
    } catch (_) {}

    if (email == null || email.trim().isEmpty) return null;

    try {
      final row = await Supabase.instance.client
          .from('app_user_profiles')
          .select()
          .eq('email', email)
          .maybeSingle();
      return AppUserProfile.fromSupabaseRow(row)?.copyWith(
        authUserId: authUserId,
      );
    } catch (_) {
      return null;
    }
  }

  static Future<AppUserProfile?> _loadRemoteProfileByFullName(
    String fullName,
  ) async {
    if (!SupabaseService.isInitialized) return null;

    try {
      final row = await Supabase.instance.client
          .from('app_user_profiles')
          .select()
          .ilike('full_name', fullName.trim())
          .limit(1)
          .maybeSingle();
      return AppUserProfile.fromSupabaseRow(row);
    } catch (_) {
      return null;
    }
  }

  static String _localKey(String email) {
    return '$_profilePrefix${email.trim().toLowerCase()}';
  }
}
