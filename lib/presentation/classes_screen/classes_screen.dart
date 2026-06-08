import '../../core/app_export.dart';
import '../../services/profile_service.dart';
import '../../services/school_admin_service.dart';
import './widgets/classes_card_widget.dart';
import './widgets/classes_filter_widget.dart';

// ── Mock Data ──────────────────────────────────────────────
final List<Map<String, dynamic>> _classMaps = [
  {
    'id': 'c01',
    'standard': 'Std 8',
    'division': 'Div A',
    'subject': 'Mathematics',
    'periodNumber': 'Period 2',
    'periodTime': '09:00 – 09:45',
    'role': 'Class Teacher',
    'attendanceStatus': 'pending',
    'homeworkPending': 12,
    'totalStudents': 41,
    'weeklyAttendance': [94.0, 97.0, 90.0, 93.0, 96.0],
    'isMyDivision': true,
    'hasClassToday': true,
  },
  {
    'id': 'c02',
    'standard': 'Std 9',
    'division': 'Div B',
    'subject': 'Mathematics',
    'periodNumber': 'Period 4',
    'periodTime': '11:15 – 12:00',
    'role': 'Subject Teacher',
    'attendanceStatus': 'marked',
    'homeworkPending': 5,
    'totalStudents': 38,
    'weeklyAttendance': [88.0, 92.0, 85.0, 90.0, 94.0],
    'isMyDivision': false,
    'hasClassToday': true,
  },
  {
    'id': 'c03',
    'standard': 'Std 10',
    'division': 'Div C',
    'subject': 'Mathematics',
    'periodNumber': 'Period 6',
    'periodTime': '13:30 – 14:15',
    'role': 'Subject Teacher',
    'attendanceStatus': 'marked',
    'homeworkPending': 0,
    'totalStudents': 35,
    'weeklyAttendance': [91.0, 89.0, 93.0, 87.0, 92.0],
    'isMyDivision': false,
    'hasClassToday': true,
  },
  {
    'id': 'c04',
    'standard': 'Std 7',
    'division': 'Div A',
    'subject': 'Mathematics',
    'periodNumber': 'Period 1',
    'periodTime': '08:00 – 08:45',
    'role': 'Subject Teacher',
    'attendanceStatus': 'marked',
    'homeworkPending': 8,
    'totalStudents': 42,
    'weeklyAttendance': [86.0, 91.0, 88.0, 95.0, 89.0],
    'isMyDivision': false,
    'hasClassToday': false,
  },
  {
    'id': 'c05',
    'standard': 'Std 6',
    'division': 'Div B',
    'subject': 'Mathematics',
    'periodNumber': '–',
    'periodTime': 'No period today',
    'role': 'Subject Teacher',
    'attendanceStatus': 'no_period',
    'homeworkPending': 3,
    'totalStudents': 44,
    'weeklyAttendance': [92.0, 94.0, 91.0, 88.0, 90.0],
    'isMyDivision': false,
    'hasClassToday': false,
  },
];

class ClassItem {
  final String id;
  final String standard;
  final String division;
  final String subject;
  final String periodNumber;
  final String periodTime;
  final String role;
  final String attendanceStatus;
  final int homeworkPending;
  final int totalStudents;
  final List<double> weeklyAttendance;
  final bool isMyDivision;
  final bool hasClassToday;

  const ClassItem({
    required this.id,
    required this.standard,
    required this.division,
    required this.subject,
    required this.periodNumber,
    required this.periodTime,
    required this.role,
    required this.attendanceStatus,
    required this.homeworkPending,
    required this.totalStudents,
    required this.weeklyAttendance,
    required this.isMyDivision,
    required this.hasClassToday,
  });

  ClassItem copyWith({
    String? id,
    String? standard,
    String? division,
    String? subject,
    String? periodNumber,
    String? periodTime,
    String? role,
    String? attendanceStatus,
    int? homeworkPending,
    int? totalStudents,
    List<double>? weeklyAttendance,
    bool? isMyDivision,
    bool? hasClassToday,
  }) {
    return ClassItem(
      id: id ?? this.id,
      standard: standard ?? this.standard,
      division: division ?? this.division,
      subject: subject ?? this.subject,
      periodNumber: periodNumber ?? this.periodNumber,
      periodTime: periodTime ?? this.periodTime,
      role: role ?? this.role,
      attendanceStatus: attendanceStatus ?? this.attendanceStatus,
      homeworkPending: homeworkPending ?? this.homeworkPending,
      totalStudents: totalStudents ?? this.totalStudents,
      weeklyAttendance: weeklyAttendance ?? this.weeklyAttendance,
      isMyDivision: isMyDivision ?? this.isMyDivision,
      hasClassToday: hasClassToday ?? this.hasClassToday,
    );
  }

  factory ClassItem.fromMap(Map<String, dynamic> map) {
    return ClassItem(
      id: map['id'] as String,
      standard: map['standard'] as String,
      division: map['division'] as String,
      subject: map['subject'] as String,
      periodNumber: map['periodNumber'] as String,
      periodTime: map['periodTime'] as String,
      role: map['role'] as String,
      attendanceStatus: map['attendanceStatus'] as String,
      homeworkPending: map['homeworkPending'] as int,
      totalStudents: map['totalStudents'] as int,
      weeklyAttendance: (map['weeklyAttendance'] as List)
          .map((e) => (e as num).toDouble())
          .toList(),
      isMyDivision: map['isMyDivision'] as bool,
      hasClassToday: map['hasClassToday'] as bool,
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'standard': standard,
    'division': division,
    'subject': subject,
    'periodNumber': periodNumber,
    'periodTime': periodTime,
    'role': role,
    'attendanceStatus': attendanceStatus,
    'homeworkPending': homeworkPending,
    'totalStudents': totalStudents,
    'weeklyAttendance': weeklyAttendance,
    'isMyDivision': isMyDivision,
    'hasClassToday': hasClassToday,
  };
}

class ClassesScreen extends StatefulWidget {
  const ClassesScreen({super.key});

  @override
  State<ClassesScreen> createState() => _ClassesScreenState();
}

class _ClassesScreenState extends State<ClassesScreen>
    with SingleTickerProviderStateMixin {
  // TODO: Replace with Riverpod/Bloc for production
  late List<ClassItem> _allClasses;
  List<ClassItem> _filtered = [];
  List<AppUserProfile> _classStudents = [];
  List<String> _teacherClassOptions = [];
  String _teacherClassName = 'Std 8 Div A';
  String _teacherSubject = 'Mathematics';
  String _activeFilter = 'all'; // 'all' | 'today' | 'my_division'
  int _navIndex = 2;
  bool _isLoading = true;
  late AnimationController _entranceController;

  @override
  void initState() {
    super.initState();
    _allClasses = _classMaps.map(ClassItem.fromMap).toList();

    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _loadTeacherClassroom();
  }

  @override
  void dispose() {
    _entranceController.dispose();
    super.dispose();
  }

  Future<void> _loadTeacherClassroom() async {
    final profile = await ProfileService.profileForCurrentUser();
    final className = profile?.className ?? _teacherClassName;
    final subject = profile?.subject ?? _teacherSubject;
    final classOptions = profile == null
        ? <String>[className]
        : await SchoolAdminService.teacherClassrooms(profile);
    final classrooms = classOptions.isEmpty ? <String>[className] : classOptions;
    final selectedClass = classrooms.contains(_teacherClassName)
        ? _teacherClassName
        : classrooms.first;
    final rosterLists = await Future.wait(
      classrooms.map(ProfileService.studentsForClass),
    );
    final periods = profile == null
        ? <TimetablePeriod>[]
        : await SchoolAdminService.timetableForTeacher(profile);
    final selectedIndex = classrooms.indexOf(selectedClass);

    if (!mounted) return;

    setState(() {
      _teacherClassName = selectedClass;
      _teacherSubject = subject;
      _teacherClassOptions = classrooms;
      _classStudents = selectedIndex == -1 ? const [] : rosterLists[selectedIndex];
      _allClasses = _buildTeacherClassItems(
        classrooms: classrooms,
        rosters: rosterLists,
        periods: periods,
        profile: profile,
        fallbackSubject: subject,
      );

      _isLoading = false;
    });
    _applyFilter(_activeFilter);
    _entranceController.forward();
  }

  List<ClassItem> _buildTeacherClassItems({
    required List<String> classrooms,
    required List<List<AppUserProfile>> rosters,
    required List<TimetablePeriod> periods,
    required AppUserProfile? profile,
    required String fallbackSubject,
  }) {
    final todayIndex = DateTime.now().weekday - 1;
    return List.generate(classrooms.length, (index) {
      final className = classrooms[index];
      final classParts = _splitClassName(className);
      final roster = index < rosters.length ? rosters[index] : const [];
      TimetablePeriod? todayPeriod;
      for (final period in periods) {
        if (period.className == className && period.dayIndex == todayIndex) {
          todayPeriod = period;
          break;
        }
      }
      final isMyDivision = profile?.className.trim() == className.trim();

      return ClassItem(
        id: className.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_'),
        standard: classParts.$1,
        division: classParts.$2,
        subject: todayPeriod?.subject ?? fallbackSubject,
        periodNumber: todayPeriod == null
            ? '-'
            : 'Period ${todayPeriod.periodNumber}',
        periodTime: todayPeriod?.timeLabel ?? 'No period today',
        role: isMyDivision ? 'Class Teacher' : 'Subject Teacher',
        attendanceStatus: todayPeriod == null ? 'no_period' : 'pending',
        homeworkPending: 0,
        totalStudents: roster.length,
        weeklyAttendance: const [0.0, 0.0, 0.0, 0.0, 0.0],
        isMyDivision: isMyDivision,
        hasClassToday: todayPeriod != null,
      );
    });
  }

  Future<void> _switchTeacherClassroom(String? className) async {
    final selectedClass = className?.trim();
    if (selectedClass == null ||
        selectedClass.isEmpty ||
        selectedClass == _teacherClassName) {
      return;
    }

    final students = await ProfileService.studentsForClass(selectedClass);
    if (!mounted) return;
    setState(() {
      _teacherClassName = selectedClass;
      _classStudents = students;
    });
  }

  (String, String) _splitClassName(String className) {
    final match = RegExp(r'^(Std\s+\d+)\s+(.+)$').firstMatch(className.trim());
    if (match == null) return (className.trim(), '');
    return (match.group(1)!, match.group(2)!);
  }

  void _applyFilter(String filter) {
    // TODO: Replace with Riverpod/Bloc for production
    setState(() {
      _activeFilter = filter;
      switch (filter) {
        case 'today':
          _filtered = _allClasses.where((c) => c.hasClassToday).toList();
          break;
        case 'my_division':
          _filtered = _allClasses.where((c) => c.isMyDivision).toList();
          break;
        default:
          _filtered = List.from(_allClasses);
      }
    });
  }

  void _onNavTap(int index) {
    // TODO: Replace with Riverpod/Bloc navigation state
    if (index == _navIndex) return;
    setState(() => _navIndex = index);
    switch (index) {
      case 0:
        Navigator.pushReplacementNamed(context, AppRoutes.homeScreen);
        break;
      case 1:
        Navigator.pushReplacementNamed(context, AppRoutes.attendanceScreen);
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

  int get _pendingAttendanceCount =>
      _allClasses.where((c) => c.attendanceStatus == 'pending').length;

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.of(context).size.width >= 600;
    final isLargeTablet = MediaQuery.of(context).size.width >= 840;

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
                  Expanded(
                    child: _buildBody(
                      isTablet: true,
                      isLargeTablet: isLargeTablet,
                    ),
                  ),
                ],
              )
            : _buildBody(isTablet: false, isLargeTablet: false),
      ),
      bottomNavigationBar: isTablet
          ? null
          : AppNavigation(
              currentIndex: _navIndex,
              onDestinationSelected: _onNavTap,
            ),
    );
  }

  Widget _buildBody({required bool isTablet, required bool isLargeTablet}) {
    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        _buildSliverAppBar(),
        SliverToBoxAdapter(
          child: ClassesFilterWidget(
            activeFilter: _activeFilter,
            onFilterChanged: _applyFilter,
            pendingCount: _pendingAttendanceCount,
          ),
        ),
        SliverToBoxAdapter(child: _buildClassroomRoster()),
        if (_isLoading)
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(
              delegate: SliverChildListDelegate(
                List.generate(
                  4,
                  (_) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: LoadingSkeletonWidget(height: 180, borderRadius: 16),
                  ),
                ),
              ),
            ),
          )
        else if (_filtered.isEmpty)
          SliverFillRemaining(
            child: EmptyStateWidget(
              icon: Icons.class_outlined,
              title: 'No classes found',
              description: _activeFilter == 'today'
                  ? 'You have no classes scheduled for today.'
                  : _activeFilter == 'my_division'
                  ? 'No classes found for your division.'
                  : 'No classes assigned yet.',
            ),
          )
        else
          SliverPadding(
            padding: EdgeInsets.fromLTRB(16, 8, 16, isTablet ? 32 : 100),
            sliver: isLargeTablet
                ? _buildLargeTabletGrid()
                : isTablet
                ? _buildTabletGrid()
                : _buildPhoneList(),
          ),
      ],
    );
  }

  SliverAppBar _buildSliverAppBar() {
    return SliverAppBar(
      backgroundColor: AppTheme.bgColor,
      elevation: 0,
      scrolledUnderElevation: 3,
      surfaceTintColor: AppTheme.primary700,
      floating: true,
      snap: true,
      pinned: false,
      automaticallyImplyLeading: false,
      title: Text(
        'My Classes',
        style: GoogleFonts.manrope(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: AppTheme.textColor,
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.search_rounded, color: AppTheme.textColor),
          tooltip: 'Search classes',
          onPressed: () {},
        ),
        IconButton(
          icon: const Icon(Icons.tune_rounded, color: AppTheme.textColor),
          tooltip: 'Sort and filter',
          onPressed: () => _showSortSheet(),
        ),
        const SizedBox(width: 4),
      ],
    );
  }

  Widget _buildPhoneList() {
    return SliverList(
      delegate: SliverChildBuilderDelegate((context, i) {
        final cls = _filtered[i];
        return _AnimatedClassCard(
          index: i,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: ClassesCardWidget(
              classItem: cls,
              onAttendanceTap: () =>
                  Navigator.pushNamed(context, AppRoutes.attendanceScreen),
              onHomeworkTap: () {},
            ),
          ),
        );
      }, childCount: _filtered.length),
    );
  }

  Widget _buildClassroomRoster() {
    final students = _classStudents;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppTheme.surfaceColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppTheme.outlineColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryContainer,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.groups_rounded,
                    color: AppTheme.primary700,
                    size: 19,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'My classroom roster',
                        style: GoogleFonts.manrope(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.textColor,
                        ),
                      ),
                      Text(
                        '$_teacherClassName - ${students.length} onboarded student${students.length == 1 ? '' : 's'}',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          color: AppTheme.mutedColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (_teacherClassOptions.length > 1) ...[
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                value: _teacherClassOptions.contains(_teacherClassName)
                    ? _teacherClassName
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
                onChanged: _switchTeacherClassroom,
              ),
            ],
            const SizedBox(height: 10),
            if (students.isEmpty)
              Text(
                'No onboarded students found for this classroom yet.',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  color: AppTheme.mutedColor,
                ),
              )
            else
              ...students.take(5).map(
                (student) => Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 15,
                        backgroundColor: AppTheme.accentContainer,
                        child: Text(
                          student.firstName.isEmpty
                              ? '?'
                              : student.firstName[0].toUpperCase(),
                          style: GoogleFonts.manrope(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.accent500,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          student.fullName,
                          style: GoogleFonts.manrope(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textColor,
                          ),
                        ),
                      ),
                      Text(
                        'Roll ${student.rollNo ?? '-'}',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          color: AppTheme.mutedColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabletGrid() {
    return SliverGrid(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.85,
      ),
      delegate: SliverChildBuilderDelegate((context, i) {
        final cls = _filtered[i];
        return ClassesCardWidget(
          classItem: cls,
          onAttendanceTap: () =>
              Navigator.pushNamed(context, AppRoutes.attendanceScreen),
          onHomeworkTap: () {},
        );
      }, childCount: _filtered.length),
    );
  }

  Widget _buildLargeTabletGrid() {
    return SliverGrid(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.82,
      ),
      delegate: SliverChildBuilderDelegate((context, i) {
        final cls = _filtered[i];
        return ClassesCardWidget(
          classItem: cls,
          onAttendanceTap: () =>
              Navigator.pushNamed(context, AppRoutes.attendanceScreen),
          onHomeworkTap: () {},
        );
      }, childCount: _filtered.length),
    );
  }

  void _showSortSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      backgroundColor: AppTheme.surfaceColor,
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: AppTheme.outlineColor,
                  borderRadius: BorderRadius.circular(100),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Sort Classes',
              style: GoogleFonts.manrope(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppTheme.textColor,
              ),
            ),
            const SizedBox(height: 16),
            ...[
              ('Period time (earliest first)', Icons.schedule_rounded),
              ('Standard (ascending)', Icons.sort_rounded),
              ('Pending attendance first', Icons.pending_actions_rounded),
              ('Homework pending first', Icons.assignment_late_rounded),
            ].map(
              (item) => ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(item.$2, color: AppTheme.primary700, size: 18),
                ),
                title: Text(
                  item.$1,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.textColor,
                  ),
                ),
                onTap: () => Navigator.pop(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AnimatedClassCard extends StatefulWidget {
  final int index;
  final Widget child;

  const _AnimatedClassCard({required this.index, required this.child});

  @override
  State<_AnimatedClassCard> createState() => _AnimatedClassCardState();
}

class _AnimatedClassCardState extends State<_AnimatedClassCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _fade;
  late Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
    );
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.05),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic));

    final delay = (widget.index * 60).clamp(0, 360);
    Future.delayed(Duration(milliseconds: delay), () {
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
