import 'dart:async';

import '../../core/app_export.dart';
import '../../services/profile_service.dart';
import '../../services/school_admin_service.dart';
import './widgets/attendance_bulk_action_widget.dart';
import './widgets/attendance_filter_widget.dart';
import './widgets/attendance_header_widget.dart';
import './widgets/attendance_student_row_widget.dart';
import './widgets/attendance_submit_bar_widget.dart';

// ── Mock Data ──────────────────────────────────────────────
final List<Map<String, dynamic>> _studentMaps = [
  {
    'id': 's01',
    'rollNo': '01',
    'name': 'Aarav Joshi',
    'avatarUrl':
        'https://images.pexels.com/photos/1516680/pexels-photo-1516680.jpeg',
    'semanticLabel':
        'Young Indian school boy with short hair smiling in school uniform',
    'status': 'present',
    'consecutiveAbsent': 0,
    'lastAbsent': '',
  },
  {
    'id': 's02',
    'rollNo': '02',
    'name': 'Aditi Pawar',
    'avatarUrl':
        'https://images.pexels.com/photos/3807571/pexels-photo-3807571.jpeg',
    'semanticLabel':
        'Young Indian school girl with braided hair in school uniform',
    'status': 'absent',
    'consecutiveAbsent': 2,
    'lastAbsent': '07 Apr',
  },
  {
    'id': 's03',
    'rollNo': '03',
    'name': 'Akash Nair',
    'avatarUrl':
        'https://images.pexels.com/photos/2379005/pexels-photo-2379005.jpeg',
    'semanticLabel':
        'Young Indian teenage boy with casual hairstyle wearing shirt',
    'status': 'present',
    'consecutiveAbsent': 0,
    'lastAbsent': '',
  },
  {
    'id': 's04',
    'rollNo': '04',
    'name': 'Ananya Kulkarni',
    'avatarUrl':
        'https://images.pexels.com/photos/1181519/pexels-photo-1181519.jpeg',
    'semanticLabel':
        'Young Indian girl with long dark hair smiling in school setting',
    'status': 'present',
    'consecutiveAbsent': 0,
    'lastAbsent': '',
  },
  {
    'id': 's05',
    'rollNo': '05',
    'name': 'Arjun Shinde',
    'avatarUrl':
        'https://images.pexels.com/photos/1222271/pexels-photo-1222271.jpeg',
    'semanticLabel':
        'Young Indian boy with short dark hair and confident expression',
    'status': 'absent',
    'consecutiveAbsent': 3,
    'lastAbsent': '04 Apr',
  },
  {
    'id': 's06',
    'rollNo': '06',
    'name': 'Chaitali Desai',
    'avatarUrl':
        'https://images.pexels.com/photos/733872/pexels-photo-733872.jpeg',
    'semanticLabel':
        'Young Indian school girl with tied hair wearing blue uniform',
    'status': 'present',
    'consecutiveAbsent': 0,
    'lastAbsent': '',
  },
  {
    'id': 's07',
    'rollNo': '07',
    'name': 'Dhruv Mehta',
    'avatarUrl':
        'https://images.pexels.com/photos/1680172/pexels-photo-1680172.jpeg',
    'semanticLabel':
        'Young Indian teenage boy with glasses and neat appearance',
    'status': 'present',
    'consecutiveAbsent': 0,
    'lastAbsent': '',
  },
  {
    'id': 's08',
    'rollNo': '08',
    'name': 'Gauri Patil',
    'avatarUrl':
        'https://images.pexels.com/photos/1181690/pexels-photo-1181690.jpeg',
    'semanticLabel': 'Young Indian girl with curly hair wearing school uniform',
    'status': 'present',
    'consecutiveAbsent': 1,
    'lastAbsent': '06 Apr',
  },
  {
    'id': 's09',
    'rollNo': '09',
    'name': 'Ishaan Bhosale',
    'avatarUrl':
        'https://images.pexels.com/photos/1681010/pexels-photo-1681010.jpeg',
    'semanticLabel': 'Young Indian school boy with short hair looking forward',
    'status': 'absent',
    'consecutiveAbsent': 1,
    'lastAbsent': '07 Apr',
  },
  {
    'id': 's10',
    'rollNo': '10',
    'name': 'Kavya Rao',
    'avatarUrl':
        'https://img.rocket.new/generatedImages/rocket_gen_img_1eb0a6503-1774533683997.png',
    'semanticLabel':
        'Young Indian girl with dark long hair and cheerful expression',
    'status': 'present',
    'consecutiveAbsent': 0,
    'lastAbsent': '',
  },
  {
    'id': 's11',
    'rollNo': '11',
    'name': 'Manish Gaikwad',
    'avatarUrl':
        'https://img.rocket.new/generatedImages/rocket_gen_img_188b80b39-1763295870215.png',
    'semanticLabel': 'Young Indian school boy with neat hair in formal shirt',
    'status': 'present',
    'consecutiveAbsent': 0,
    'lastAbsent': '',
  },
  {
    'id': 's12',
    'rollNo': '12',
    'name': 'Neha Sawant',
    'avatarUrl':
        'https://img.rocket.new/generatedImages/rocket_gen_img_147794430-1763300922986.png',
    'semanticLabel':
        'Young Indian school girl with ponytail smiling in classroom',
    'status': 'present',
    'consecutiveAbsent': 0,
    'lastAbsent': '',
  },
  {
    'id': 's13',
    'rollNo': '13',
    'name': 'Om Kale',
    'avatarUrl':
        'https://img.rocket.new/generatedImages/rocket_gen_img_12acdfd3e-1763295869310.png',
    'semanticLabel':
        'Young Indian boy with light complexion and short hair smiling',
    'status': 'present',
    'consecutiveAbsent': 0,
    'lastAbsent': '',
  },
  {
    'id': 's14',
    'rollNo': '14',
    'name': 'Pooja Jadhav',
    'avatarUrl':
        'https://img.rocket.new/generatedImages/rocket_gen_img_147794430-1763300922986.png',
    'semanticLabel':
        'Young Indian girl with shoulder length hair in school uniform',
    'status': 'absent',
    'consecutiveAbsent': 4,
    'lastAbsent': '03 Apr',
  },
  {
    'id': 's15',
    'rollNo': '15',
    'name': 'Rahul Wagh',
    'avatarUrl':
        'https://img.rocket.new/generatedImages/rocket_gen_img_1aca0fbf3-1763293623203.png',
    'semanticLabel':
        'Young Indian teenage boy with confident expression wearing shirt',
    'status': 'present',
    'consecutiveAbsent': 0,
    'lastAbsent': '',
  },
];

class AttendanceStudent {
  final String id;
  final String rollNo;
  final String name;
  final String avatarUrl;
  final String semanticLabel;
  String status; // 'present' | 'absent'
  final int consecutiveAbsent;
  final String lastAbsent;

  AttendanceStudent({
    required this.id,
    required this.rollNo,
    required this.name,
    required this.avatarUrl,
    required this.semanticLabel,
    required this.status,
    required this.consecutiveAbsent,
    required this.lastAbsent,
  });

  factory AttendanceStudent.fromMap(Map<String, dynamic> map) {
    return AttendanceStudent(
      id: map['id'] as String,
      rollNo: map['rollNo'] as String,
      name: map['name'] as String,
      avatarUrl: map['avatarUrl'] as String,
      semanticLabel: map['semanticLabel'] as String,
      status: map['status'] as String,
      consecutiveAbsent: map['consecutiveAbsent'] as int,
      lastAbsent: map['lastAbsent'] as String,
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'rollNo': rollNo,
    'name': name,
    'avatarUrl': avatarUrl,
    'semanticLabel': semanticLabel,
    'status': status,
    'consecutiveAbsent': consecutiveAbsent,
    'lastAbsent': lastAbsent,
  };
}

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen>
    with SingleTickerProviderStateMixin {
  // TODO: Replace with Riverpod/Bloc for production
  late List<AttendanceStudent> _students;
  List<AttendanceStudent> _filtered = [];
  String _searchQuery = '';
  String _filterStatus = 'all'; // 'all' | 'present' | 'absent'
  String _className = 'Std 8 Div A';
  String _subject = 'Mathematics';
  String _periodLabel = 'Period 2';
  List<String> _teacherClassOptions = [];
  List<TimetablePeriod> _teacherPeriods = [];
  bool _isDraft = false;
  bool _isSubmitting = false;
  int _navIndex = 1;
  late AnimationController _listController;

  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _students = _studentMaps.map(AttendanceStudent.fromMap).toList();
    _filtered = List.from(_students);
    unawaited(_loadTeacherRoster());

    _listController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..forward();
  }

  Future<void> _loadTeacherRoster() async {
    final profile = await ProfileService.profileForCurrentUser();
    final className = profile?.className ?? _className;
    final subject = profile?.subject ?? _subject;
    final classOptions = profile == null
        ? <String>[className]
        : await SchoolAdminService.teacherClassrooms(profile);
    final classrooms = classOptions.isEmpty ? <String>[className] : classOptions;
    final selectedClass = classrooms.contains(_className)
        ? _className
        : classrooms.first;
    final periods = profile == null
        ? <TimetablePeriod>[]
        : await SchoolAdminService.timetableForTeacher(profile);
    final students = await ProfileService.studentsForClass(selectedClass);
    final period = _periodForClass(selectedClass, periods);

    if (!mounted) return;

    setState(() {
      _className = selectedClass;
      _subject = period?.subject ?? subject;
      _periodLabel = period == null ? 'No period' : 'Period ${period.periodNumber}';
      _teacherClassOptions = classrooms;
      _teacherPeriods = periods;
      _students = students.map(_attendanceStudentFromProfile).toList();
    });
    _applyFilter();
  }

  TimetablePeriod? _periodForClass(
    String className,
    List<TimetablePeriod> periods,
  ) {
    final todayIndex = DateTime.now().weekday - 1;
    for (final period in periods) {
      if (period.className == className && period.dayIndex == todayIndex) {
        return period;
      }
    }
    for (final period in periods) {
      if (period.className == className) return period;
    }
    return null;
  }

  Future<void> _switchTeacherClassroom(String? className) async {
    final selectedClass = className?.trim();
    if (selectedClass == null ||
        selectedClass.isEmpty ||
        selectedClass == _className) {
      return;
    }

    final students = await ProfileService.studentsForClass(selectedClass);
    final period = _periodForClass(selectedClass, _teacherPeriods);
    if (!mounted) return;
    setState(() {
      _className = selectedClass;
      _subject = period?.subject ?? _subject;
      _periodLabel = period == null ? 'No period' : 'Period ${period.periodNumber}';
      _students = students.map(_attendanceStudentFromProfile).toList();
      _isDraft = false;
    });
    _applyFilter();
  }

  AttendanceStudent _attendanceStudentFromProfile(AppUserProfile profile) {
    return AttendanceStudent(
      id: profile.authUserId ?? profile.email,
      rollNo: profile.rollNo ?? '-',
      name: profile.fullName,
      avatarUrl: 'assets/images/no-image.jpg',
      semanticLabel: 'Student profile placeholder',
      status: 'present',
      consecutiveAbsent: 0,
      lastAbsent: '',
    );
  }

  @override
  void dispose() {
    _listController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _applyFilter() {
    // TODO: Replace with Riverpod/Bloc for production
    setState(() {
      _filtered = _students.where((s) {
        final matchesSearch =
            _searchQuery.isEmpty ||
            s.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            s.rollNo.contains(_searchQuery);
        final matchesFilter =
            _filterStatus == 'all' || s.status == _filterStatus;
        return matchesSearch && matchesFilter;
      }).toList();
    });
  }

  void _toggleStudent(String id) {
    // TODO: Replace with Riverpod/Bloc for production
    setState(() {
      final idx = _students.indexWhere((s) => s.id == id);
      if (idx != -1) {
        _students[idx].status = _students[idx].status == 'present'
            ? 'absent'
            : 'present';
        _isDraft = true;
      }
      _applyFilter();
    });
  }

  void _markAllPresent() {
    // TODO: Replace with Riverpod/Bloc for production
    setState(() {
      for (final s in _students) {
        s.status = 'present';
      }
      _isDraft = true;
      _applyFilter();
    });
  }

  void _saveDraft() {
    // TODO: Replace with actual draft save API
    setState(() => _isDraft = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Draft saved · $_absentCount absent marked',
          style: GoogleFonts.plusJakartaSans(fontSize: 13),
        ),
        backgroundColor: AppTheme.primary700,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  Future<void> _submitAttendance() async {
    // TODO: Replace with actual attendance submission API
    setState(() => _isSubmitting = true);
    await Future.delayed(const Duration(milliseconds: 1200));
    if (mounted) {
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Attendance submitted · $_presentCount present, $_absentCount absent',
            style: GoogleFonts.plusJakartaSans(fontSize: 13),
          ),
          backgroundColor: AppTheme.success,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          margin: const EdgeInsets.all(16),
        ),
      );
    }
  }

  int get _presentCount => _students.where((s) => s.status == 'present').length;
  int get _absentCount => _students.where((s) => s.status == 'absent').length;

  void _onNavTap(int index) {
    // TODO: Replace with Riverpod/Bloc navigation state
    if (index == _navIndex) return;
    setState(() => _navIndex = index);
    switch (index) {
      case 0:
        Navigator.pushReplacementNamed(context, AppRoutes.homeScreen);
        break;
      case 2:
        Navigator.pushReplacementNamed(context, AppRoutes.classesScreen);
        break;
      case 3:
        Navigator.pushNamed(context, AppRoutes.examsScreen);
        break;
      case 4:
        Navigator.pushNamed(context, AppRoutes.messagesScreen);
        break;
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.of(context).size.width >= 600;

    return Scaffold(
      backgroundColor: AppTheme.bgColor,
      body: SafeArea(
        child: isTablet
            ? Row(
                children: [
                  AppNavigation(
                    currentIndex: _navIndex,
                    onDestinationSelected: _onNavTap,
                  ),
                  Expanded(child: _buildBody(isTablet: true)),
                ],
              )
            : _buildBody(isTablet: false),
      ),
      bottomNavigationBar: isTablet
          ? null
          : AppNavigation(
              currentIndex: _navIndex,
              onDestinationSelected: _onNavTap,
            ),
    );
  }

  Widget _buildBody({required bool isTablet}) {
    return Column(
      children: [
        // Sticky header
        AttendanceHeaderWidget(
          className: _className,
          subject: _subject,
          period: _periodLabel,
          date: '08 Apr 2026',
          presentCount: _presentCount,
          absentCount: _absentCount,
          totalCount: _students.length,
          isDraft: _isDraft,
          onSaveDraft: _saveDraft,
          onBack: () => Navigator.of(context).pop(),
        ),
        if (_teacherClassOptions.length > 1) _buildClassroomSwitcher(),
        // Filter bar
        AttendanceFilterWidget(
          searchController: _searchController,
          filterStatus: _filterStatus,
          onSearchChanged: (q) {
            _searchQuery = q;
            _applyFilter();
          },
          onFilterChanged: (f) {
            // TODO: Replace with Riverpod/Bloc for production
            setState(() => _filterStatus = f);
            _applyFilter();
          },
        ),
        // Bulk action
        AttendanceBulkActionWidget(
          totalCount: _students.length,
          presentCount: _presentCount,
          onMarkAllPresent: _markAllPresent,
        ),
        // Student list
        Expanded(
          child: _filtered.isEmpty
              ? EmptyStateWidget(
                  icon: Icons.search_off_rounded,
                  title: 'No students found',
                  description:
                      'Try clearing your search or changing the filter.',
                )
              : isTablet
              ? _buildTabletGrid()
              : _buildPhoneList(),
        ),
        // Submit bar
        AttendanceSubmitBarWidget(
          presentCount: _presentCount,
          absentCount: _absentCount,
          totalCount: _students.length,
          isSubmitting: _isSubmitting,
          onSubmit: _submitAttendance,
        ),
      ],
    );
  }

  Widget _buildClassroomSwitcher() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
      child: DropdownButtonFormField<String>(
        value: _teacherClassOptions.contains(_className)
            ? _className
            : _teacherClassOptions.first,
        decoration: const InputDecoration(
          labelText: 'Switch classroom',
          prefixIcon: Icon(Icons.swap_horiz_rounded),
        ),
        items: _teacherClassOptions
            .map(
              (className) => DropdownMenuItem(
                value: className,
                child: Text(className),
              ),
            )
            .toList(),
        onChanged: _isSubmitting ? null : _switchTeacherClassroom,
      ),
    );
  }

  Widget _buildPhoneList() {
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 8),
      itemCount: _filtered.length,
      itemBuilder: (context, i) {
        final student = _filtered[i];
        final delay = (i * 40).clamp(0, 400);
        return _AnimatedListItem(
          delay: delay,
          child: AttendanceStudentRowWidget(
            student: student,
            onToggle: () => _toggleStudent(student.id),
          ),
        );
      },
    );
  }

  Widget _buildTabletGrid() {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 3.2,
      ),
      itemCount: _filtered.length,
      itemBuilder: (context, i) {
        final student = _filtered[i];
        return AttendanceStudentRowWidget(
          student: student,
          onToggle: () => _toggleStudent(student.id),
          isCard: true,
        );
      },
    );
  }
}

class _AnimatedListItem extends StatefulWidget {
  final Widget child;
  final int delay;

  const _AnimatedListItem({required this.child, required this.delay});

  @override
  State<_AnimatedListItem> createState() => _AnimatedListItemState();
}

class _AnimatedListItemState extends State<_AnimatedListItem>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _fade;
  late Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.04),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic));

    Future.delayed(Duration(milliseconds: widget.delay), () {
      if (mounted) _ctrl.forward();
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fade,
      child: SlideTransition(position: _slide, child: widget.child),
    );
  }
}
