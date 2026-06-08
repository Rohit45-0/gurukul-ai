import 'package:flutter/material.dart';

import '../presentation/attendance_screen/attendance_screen.dart';
import '../presentation/admin_dashboard_screen/admin_dashboard_screen.dart';
import '../presentation/classes_screen/classes_screen.dart';
import '../presentation/home_screen/home_screen.dart';
import '../presentation/exams_screen/exams_screen.dart';
import '../presentation/auth_gate/auth_gate.dart';
import '../presentation/messages_screen/messages_screen.dart';
import '../presentation/profile_screen/profile_screen.dart';
import '../presentation/student_home_screen/student_home_screen.dart';
import '../presentation/student_timetable_screen/student_timetable_screen.dart';
import '../presentation/student_homework_screen/student_homework_screen.dart';
import '../presentation/student_results_screen/student_results_screen.dart';
import '../presentation/student_inbox_screen/student_inbox_screen.dart';
import '../presentation/student_learning_screen/student_learning_screen.dart';
import '../presentation/student_voice_assistant_screen/student_voice_assistant_screen.dart';
import '../presentation/teacher_homework_generator_screen/teacher_homework_generator_screen.dart';
import '../presentation/teacher_ai_assistant_screen/teacher_ai_assistant_screen.dart';
import '../presentation/login_screen/login_screen.dart';

class AppRoutes {
  static const String initial = '/auth';
  static const String authGate = '/auth';
  static const String loginScreen = '/login';
  static const String adminDashboardScreen = '/admin-dashboard';
  static const String homeScreen = '/home-screen';
  static const String attendanceScreen = '/attendance-screen';
  static const String classesScreen = '/classes-screen';
  static const String examsScreen = '/exams-screen';
  static const String messagesScreen = '/messages-screen';
  static const String profileScreen = '/profile-screen';
  static const String studentHomeScreen = '/student-home-screen';
  static const String studentTimetableScreen = '/student-timetable-screen';
  static const String studentHomeworkScreen = '/student-homework-screen';
  static const String studentResultsScreen = '/student-results-screen';
  static const String studentInboxScreen = '/student-inbox-screen';
  static const String studentLearningScreen = '/student-learning-screen';
  static const String studentVoiceAssistantScreen = '/student-voice-assistant';
  static const String teacherHomeworkGeneratorScreen =
      '/teacher-homework-generator';
  static const String teacherAiAssistantScreen = '/teacher-ai-assistant';

  static Map<String, WidgetBuilder> routes = {
    authGate: (context) => const AuthGate(),
    loginScreen: (context) => const LoginScreen(),
    adminDashboardScreen: (context) => const AdminDashboardScreen(),
    homeScreen: (context) => const HomeScreen(),
    attendanceScreen: (context) => const AttendanceScreen(),
    classesScreen: (context) => const ClassesScreen(),
    examsScreen: (context) => const ExamsScreen(),
    messagesScreen: (context) => const MessagesScreen(),
    profileScreen: (context) => const ProfileScreen(),
    studentHomeScreen: (context) => const StudentHomeScreen(),
    studentTimetableScreen: (context) => const StudentTimetableScreen(),
    studentHomeworkScreen: (context) => const StudentHomeworkScreen(),
    studentResultsScreen: (context) => const StudentResultsScreen(),
    studentInboxScreen: (context) => const StudentInboxScreen(),
    studentLearningScreen: (context) => const StudentLearningScreen(),
    studentVoiceAssistantScreen: (context) =>
        const StudentVoiceAssistantScreen(),
    teacherHomeworkGeneratorScreen: (context) =>
        const TeacherHomeworkGeneratorScreen(),
    teacherAiAssistantScreen: (context) => const TeacherAiAssistantScreen(),
  };
}
