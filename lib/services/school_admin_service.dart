import 'package:supabase_flutter/supabase_flutter.dart';

import 'auth_service.dart';
import 'profile_service.dart';
import 'supabase_service.dart';

class ClassTeacherAssignment {
  final String className;
  final String teacherName;
  final String teacherEmail;
  final String subject;
  final DateTime? updatedAt;

  const ClassTeacherAssignment({
    required this.className,
    required this.teacherName,
    required this.teacherEmail,
    required this.subject,
    this.updatedAt,
  });

  static ClassTeacherAssignment fromRow(Map<String, dynamic> row) {
    return ClassTeacherAssignment(
      className: row['class_name']?.toString() ?? '',
      teacherName: row['teacher_name']?.toString() ?? '',
      teacherEmail: row['teacher_email']?.toString() ?? '',
      subject: row['subject']?.toString() ?? '',
      updatedAt: DateTime.tryParse(row['updated_at']?.toString() ?? ''),
    );
  }
}

class TimetablePeriod {
  final String? id;
  final String className;
  final int dayIndex;
  final int periodNumber;
  final String subject;
  final String teacherName;
  final String teacherEmail;
  final String startsAt;
  final String endsAt;
  final String room;

  const TimetablePeriod({
    this.id,
    required this.className,
    required this.dayIndex,
    required this.periodNumber,
    required this.subject,
    required this.teacherName,
    required this.teacherEmail,
    required this.startsAt,
    required this.endsAt,
    required this.room,
  });

  String get timeLabel => '$startsAt-$endsAt';

  Map<String, dynamic> toRow({String? updatedBy}) {
    return {
      if (id != null) 'id': id,
      'class_name': className,
      'day_index': dayIndex,
      'period_number': periodNumber,
      'subject': subject,
      'teacher_name': teacherName,
      'teacher_email': teacherEmail,
      'starts_at': startsAt,
      'ends_at': endsAt,
      'room': room,
      'updated_by': updatedBy,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    };
  }

  static TimetablePeriod fromRow(Map<String, dynamic> row) {
    return TimetablePeriod(
      id: row['id']?.toString(),
      className: row['class_name']?.toString() ?? '',
      dayIndex: (row['day_index'] as num?)?.toInt() ?? 0,
      periodNumber: (row['period_number'] as num?)?.toInt() ?? 1,
      subject: row['subject']?.toString() ?? '',
      teacherName: row['teacher_name']?.toString() ?? '',
      teacherEmail: row['teacher_email']?.toString() ?? '',
      startsAt: row['starts_at']?.toString() ?? '',
      endsAt: row['ends_at']?.toString() ?? '',
      room: row['room']?.toString() ?? '',
    );
  }
}

class BroadcastNotice {
  final String message;
  final String? subject;
  final String targetClass;
  final DateTime? createdAt;

  const BroadcastNotice({
    required this.message,
    required this.subject,
    required this.targetClass,
    this.createdAt,
  });

  static BroadcastNotice fromRow(Map<String, dynamic> row) {
    return BroadcastNotice(
      message: row['message']?.toString() ?? '',
      subject: row['subject']?.toString(),
      targetClass: row['target_class']?.toString() ?? 'All',
      createdAt: DateTime.tryParse(row['created_at']?.toString() ?? ''),
    );
  }
}

class SchoolAdminService {
  static const List<String> classes = [
    'Std 8 Div A',
    'Std 8 Div B',
    'Std 9 Div A',
    'Std 10 Div A',
  ];

  static const List<String> subjects = [
    'General',
    'Mathematics',
    'Science',
    'English',
    'History',
    'Geography',
    'Marathi',
    'Physical Education',
  ];

  static SupabaseClient get _client => Supabase.instance.client;

  static Future<bool> currentUserIsAdmin() async {
    final profile = await ProfileService.profileForCurrentUser();
    return profile?.role == AppUserRole.admin;
  }

  static Future<List<AppUserProfile>> teachers() async {
    if (!SupabaseService.isInitialized) return const [];
    try {
      final rows = await _client
          .from('app_user_profiles')
          .select()
          .eq('role', AppUserRole.teacher.storageValue)
          .order('full_name', ascending: true);
      return (rows as List)
          .map(
            (row) => AppUserProfile.fromSupabaseRow(
              Map<String, dynamic>.from(row as Map),
            ),
          )
          .whereType<AppUserProfile>()
          .toList(growable: false);
    } catch (_) {
      return const [];
    }
  }

  static Future<List<ClassTeacherAssignment>> classTeacherAssignments() async {
    if (!SupabaseService.isInitialized) return const [];
    try {
      final rows = await _client
          .from('class_teacher_assignments')
          .select()
          .order('class_name', ascending: true);
      return (rows as List)
          .map(
            (row) => ClassTeacherAssignment.fromRow(
              Map<String, dynamic>.from(row as Map),
            ),
          )
          .toList(growable: false);
    } catch (_) {
      return const [];
    }
  }

  static Future<void> assignClassTeacher({
    required String className,
    required AppUserProfile teacher,
    required String subject,
    required String updatedBy,
  }) async {
    final assignedSubject = subject.trim().isEmpty ? 'General' : subject.trim();
    await _client.from('class_teacher_assignments').upsert({
      'class_name': className,
      'teacher_name': teacher.fullName,
      'teacher_email': teacher.email,
      'subject': assignedSubject,
      'updated_by': updatedBy,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    }, onConflict: 'class_name');

    await _client
        .from('app_user_profiles')
        .update({
          'class_name': className,
          'subject': assignedSubject,
          'updated_at': DateTime.now().toUtc().toIso8601String(),
        })
        .eq('email', teacher.email);
  }

  static Future<void> createTeacherProfile({
    required String fullName,
    required String email,
    required String className,
    required String subject,
  }) async {
    await _client.from('app_user_profiles').upsert({
      'email': email.trim().toLowerCase(),
      'full_name': fullName.trim(),
      'role': AppUserRole.teacher.storageValue,
      'class_name': className.trim(),
      'subject': subject.trim().isEmpty ? 'General' : subject.trim(),
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    }, onConflict: 'email');
  }

  static Future<List<TimetablePeriod>> timetableForClass(
    String className,
  ) async {
    if (!SupabaseService.isInitialized) return const [];
    try {
      final rows = await _client
          .from('class_timetable_periods')
          .select()
          .eq('class_name', className)
          .order('day_index', ascending: true)
          .order('period_number', ascending: true);
      return (rows as List)
          .map(
            (row) => TimetablePeriod.fromRow(
              Map<String, dynamic>.from(row as Map),
            ),
          )
          .toList(growable: false);
    } catch (_) {
      return const [];
    }
  }

  static Future<void> saveTimetablePeriod(TimetablePeriod period) async {
    await _client
        .from('class_timetable_periods')
        .upsert(
          period.toRow(),
          onConflict: 'class_name,day_index,period_number',
        );
  }

  static Future<List<TimetablePeriod>> timetableForTeacher(
    AppUserProfile teacher,
  ) async {
    if (!SupabaseService.isInitialized || teacher.email.trim().isEmpty) {
      return const [];
    }
    try {
      final rows = await _client
          .from('class_timetable_periods')
          .select()
          .eq('teacher_email', teacher.email)
          .order('day_index', ascending: true)
          .order('period_number', ascending: true);
      return (rows as List)
          .map(
            (row) => TimetablePeriod.fromRow(
              Map<String, dynamic>.from(row as Map),
            ),
          )
          .toList(growable: false);
    } catch (_) {
      return const [];
    }
  }

  static Future<List<String>> teacherClassrooms(AppUserProfile teacher) async {
    final ordered = <String>[];

    void addClass(String? value) {
      final className = value?.trim() ?? '';
      if (className.isEmpty) return;
      if (!ordered.contains(className)) ordered.add(className);
    }

    addClass(teacher.className);

    if (!SupabaseService.isInitialized || teacher.email.trim().isEmpty) {
      return ordered;
    }

    try {
      final assignmentRows = await _client
          .from('class_teacher_assignments')
          .select('class_name')
          .eq('teacher_email', teacher.email)
          .order('class_name', ascending: true);
      for (final row in assignmentRows as List) {
        addClass((row as Map)['class_name']?.toString());
      }
    } catch (_) {}

    try {
      final periodRows = await _client
          .from('class_timetable_periods')
          .select('class_name')
          .eq('teacher_email', teacher.email)
          .order('class_name', ascending: true);
      for (final row in periodRows as List) {
        addClass((row as Map)['class_name']?.toString());
      }
    } catch (_) {}

    return ordered;
  }

  static Future<void> postBroadcast({
    required String adminName,
    required String message,
    required String targetClass,
    required String subject,
  }) async {
    await _client.from('broadcasts').insert({
      'teacher_name': adminName,
      'teacher_role': 'Administration',
      'message': message,
      'subject': subject == 'General' ? null : subject,
      'target_class': targetClass,
    });
  }

  static Future<void> postTeacherBroadcast({
    required AppUserProfile teacher,
    required String message,
    required String targetClass,
    required String subject,
  }) async {
    final role = targetClass.trim() == teacher.className.trim()
        ? 'Class Teacher'
        : 'Subject Teacher';
    await _client.from('broadcasts').insert({
      'teacher_name': teacher.fullName,
      'teacher_role': role,
      'message': message,
      'subject': subject == 'General' ? null : subject,
      'target_class': targetClass,
    });
  }

  static Future<List<BroadcastNotice>> recentBroadcasts({
    String? className,
    int limit = 5,
  }) async {
    if (!SupabaseService.isInitialized) return const [];
    try {
      var query = _client.from('broadcasts').select();
      if (className != null && className.trim().isNotEmpty) {
        query = query.inFilter('target_class', ['All', className.trim()]);
      }
      final rows = await query.order('created_at', ascending: false).limit(limit);
      return (rows as List)
          .map(
            (row) => BroadcastNotice.fromRow(
              Map<String, dynamic>.from(row as Map),
            ),
          )
          .where((notice) => notice.message.isNotEmpty)
          .toList(growable: false);
    } catch (_) {
      return const [];
    }
  }
}
