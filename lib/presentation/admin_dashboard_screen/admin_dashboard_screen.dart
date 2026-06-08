import '../../core/app_export.dart';
import '../../services/auth_service.dart';
import '../../services/profile_service.dart';
import '../../services/school_admin_service.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final _teacherNameController = TextEditingController();
  final _teacherEmailController = TextEditingController();
  final _noticeController = TextEditingController();
  final _roomController = TextEditingController(text: 'Room 12');
  final _startsAtController = TextEditingController(text: '09:00');
  final _endsAtController = TextEditingController(text: '09:45');

  AppUserProfile? _adminProfile;
  List<AppUserProfile> _teachers = [];
  List<ClassTeacherAssignment> _assignments = [];
  List<TimetablePeriod> _periods = [];
  List<BroadcastNotice> _notices = [];
  String _selectedClass = SchoolAdminService.classes.first;
  String _noticeTarget = 'All';
  String? _selectedTeacherEmail;
  String _selectedSubject = 'Mathematics';
  int _selectedDay = DateTime.now().weekday > 6
      ? 5
      : DateTime.now().weekday - 1;
  int _periodNumber = 1;
  bool _isLoading = true;
  bool _isSaving = false;
  bool _isForbidden = false;

  static const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];

  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  @override
  void dispose() {
    _teacherNameController.dispose();
    _teacherEmailController.dispose();
    _noticeController.dispose();
    _roomController.dispose();
    _startsAtController.dispose();
    _endsAtController.dispose();
    super.dispose();
  }

  Future<void> _loadDashboard() async {
    setState(() => _isLoading = true);
    final profile = await ProfileService.profileForCurrentUser();
    if (!mounted) return;

    if (profile?.role != AppUserRole.admin) {
      setState(() {
        _adminProfile = profile;
        _isForbidden = true;
        _isLoading = false;
      });
      return;
    }

    final results = await Future.wait([
      SchoolAdminService.teachers(),
      SchoolAdminService.classTeacherAssignments(),
      SchoolAdminService.timetableForClass(_selectedClass),
      SchoolAdminService.recentBroadcasts(limit: 6),
    ]);
    if (!mounted) return;

    final teachers = results[0] as List<AppUserProfile>;
    setState(() {
      _adminProfile = profile;
      _teachers = teachers;
      _assignments = results[1] as List<ClassTeacherAssignment>;
      _periods = results[2] as List<TimetablePeriod>;
      _notices = results[3] as List<BroadcastNotice>;
      if (teachers.isEmpty) {
        _selectedTeacherEmail = null;
      } else if (!teachers.any((item) => item.email == _selectedTeacherEmail)) {
        _selectedTeacherEmail = teachers.first.email;
      }
      _isForbidden = false;
      _isLoading = false;
    });
  }

  Future<void> _refreshTeachers() async {
    final teachers = await SchoolAdminService.teachers();
    if (!mounted) return;
    setState(() {
      _teachers = teachers;
      if (teachers.isEmpty) {
        _selectedTeacherEmail = null;
      } else if (!teachers.any((item) => item.email == _selectedTeacherEmail)) {
        _selectedTeacherEmail = teachers.first.email;
      }
    });
  }

  Future<void> _reloadClassData() async {
    final results = await Future.wait([
      SchoolAdminService.classTeacherAssignments(),
      SchoolAdminService.timetableForClass(_selectedClass),
      SchoolAdminService.recentBroadcasts(limit: 6),
    ]);
    if (!mounted) return;
    setState(() {
      _assignments = results[0] as List<ClassTeacherAssignment>;
      _periods = results[1] as List<TimetablePeriod>;
      _notices = results[2] as List<BroadcastNotice>;
    });
  }

  Future<void> _signOut() async {
    await AuthService.prepareSignOut();
    if (mounted) {
      Navigator.of(context, rootNavigator: true).pushNamedAndRemoveUntil(
        AppRoutes.loginScreen,
        (route) => false,
      );
    }
    await AuthService.finishSignOut();
  }

  Future<void> _assignTeacher() async {
    final teacher = _selectedTeacher();
    if (teacher == null) {
      _showSnack('Create at least one teacher profile first.', AppTheme.warning);
      return;
    }

    setState(() => _isSaving = true);
    try {
      await SchoolAdminService.assignClassTeacher(
        className: _selectedClass,
        teacher: teacher,
        subject: _selectedSubject,
        updatedBy: _adminProfile?.email ?? '',
      );
      await _reloadClassData();
      _showSnack('Class teacher allocated.', AppTheme.success);
    } catch (_) {
      _showSnack('Could not allocate class teacher.', AppTheme.danger);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _createTeacher() async {
    final fullName = _teacherNameController.text.trim();
    final email = _teacherEmailController.text.trim().toLowerCase();

    if (fullName.length < 2 || !email.contains('@')) {
      _showSnack('Enter teacher name and email.', AppTheme.warning);
      return;
    }

    setState(() => _isSaving = true);
    try {
      await SchoolAdminService.createTeacherProfile(
        fullName: fullName,
        email: email,
        className: _selectedClass,
        subject: _selectedSubject,
      );
      _teacherNameController.clear();
      _teacherEmailController.clear();
      await _refreshTeachers();
      if (mounted && _teachers.any((item) => item.email == email)) {
        setState(() => _selectedTeacherEmail = email);
      }
      _showSnack('Teacher profile added. You can allocate now.', AppTheme.success);
    } catch (_) {
      _showSnack('Could not create teacher profile.', AppTheme.danger);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _savePeriod() async {
    if (_selectedSubject.trim().isEmpty ||
        _startsAtController.text.trim().isEmpty ||
        _endsAtController.text.trim().isEmpty) {
      _showSnack('Fill subject and time for the period.', AppTheme.warning);
      return;
    }

    final teacher = _selectedTeacher();

    setState(() => _isSaving = true);
    try {
      await SchoolAdminService.saveTimetablePeriod(
        TimetablePeriod(
          className: _selectedClass,
          dayIndex: _selectedDay,
          periodNumber: _periodNumber,
          subject: _selectedSubject,
          teacherName: teacher?.fullName ?? 'School Faculty',
          teacherEmail: teacher?.email ?? '',
          startsAt: _startsAtController.text.trim(),
          endsAt: _endsAtController.text.trim(),
          room: _roomController.text.trim(),
        ),
      );
      await _reloadClassData();
      _showSnack('Timetable period saved.', AppTheme.success);
    } catch (_) {
      _showSnack('Could not save timetable period.', AppTheme.danger);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _postNotice() async {
    final message = _noticeController.text.trim();
    if (message.isEmpty) {
      _showSnack('Write a notice first.', AppTheme.warning);
      return;
    }

    setState(() => _isSaving = true);
    try {
      await SchoolAdminService.postBroadcast(
        adminName: _adminProfile?.fullName ?? 'School Admin',
        message: message,
        targetClass: _noticeTarget,
        subject: _selectedSubject,
      );
      _noticeController.clear();
      await _reloadClassData();
      _showSnack('Notice posted to broadcast group.', AppTheme.success);
    } catch (_) {
      _showSnack('Could not post notice.', AppTheme.danger);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _showSnack(String message, Color color) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  AppUserProfile? _selectedTeacher() {
    for (final teacher in _teachers) {
      if (teacher.email == _selectedTeacherEmail) return teacher;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: AppTheme.bgColor,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_isForbidden) {
      return Scaffold(
        backgroundColor: AppTheme.bgColor,
        body: SafeArea(
          child: EmptyStateWidget(
            icon: Icons.admin_panel_settings_outlined,
            title: 'Admin access required',
            description: 'Sign in with an admin profile to manage the school.',
            ctaLabel: 'Go to Login',
            onCta: _signOut,
          ),
        ),
      );
    }

    final isWide = MediaQuery.of(context).size.width >= 760;

    return Scaffold(
      backgroundColor: AppTheme.bgColor,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadDashboard,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              _buildHeader(),
              SliverPadding(
                padding: EdgeInsets.fromLTRB(16, 8, 16, isWide ? 32 : 96),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    _buildSummaryRow(isWide),
                    const SizedBox(height: 12),
                    if (isWide)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: _buildTeacherAllocationCard()),
                          const SizedBox(width: 12),
                          Expanded(child: _buildTimetableCard()),
                        ],
                      )
                    else ...[
                      _buildTeacherAllocationCard(),
                      const SizedBox(height: 12),
                      _buildTimetableCard(),
                    ],
                    const SizedBox(height: 12),
                    _buildBroadcastCard(),
                    const SizedBox(height: 12),
                    _buildCurrentSetupCard(),
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  SliverAppBar _buildHeader() {
    return SliverAppBar(
      backgroundColor: AppTheme.bgColor,
      pinned: true,
      elevation: 0,
      scrolledUnderElevation: 3,
      automaticallyImplyLeading: false,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Admin Console',
            style: GoogleFonts.manrope(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: AppTheme.textColor,
            ),
          ),
          Text(
            _adminProfile?.fullName ?? 'School administration',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              color: AppTheme.mutedColor,
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          onPressed: _loadDashboard,
          icon: const Icon(Icons.refresh_rounded),
          tooltip: 'Refresh',
          color: AppTheme.textColor,
        ),
        IconButton(
          onPressed: _signOut,
          icon: const Icon(Icons.logout_rounded),
          tooltip: 'Sign out',
          color: AppTheme.textColor,
        ),
      ],
    );
  }

  Widget _buildSummaryRow(bool isWide) {
    final cards = [
      _metricCard(Icons.school_outlined, '${_teachers.length}', 'Teachers'),
      _metricCard(Icons.meeting_room_outlined, '${_assignments.length}', 'Classrooms'),
      _metricCard(Icons.schedule_outlined, '${_periods.length}', 'Periods'),
    ];
    if (isWide) {
      return Row(children: cards.map((card) => Expanded(child: card)).toList());
    }
    return Column(
      children: cards
          .map((card) => Padding(padding: const EdgeInsets.only(bottom: 8), child: card))
          .toList(),
    );
  }

  Widget _metricCard(IconData icon, String value, String label) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      padding: const EdgeInsets.all(14),
      decoration: _panelDecoration(),
      child: Row(
        children: [
          Icon(icon, color: AppTheme.primary700, size: 22),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: GoogleFonts.manrope(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.textColor,
                ),
              ),
              Text(
                label,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11,
                  color: AppTheme.mutedColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTeacherAllocationCard() {
    return _section(
      icon: Icons.assignment_ind_outlined,
      title: 'Class Teacher Allocation',
      child: Column(
        children: [
          _classDropdown(),
          const SizedBox(height: 10),
          _subjectDropdown(),
          const SizedBox(height: 10),
          TextField(
            controller: _teacherNameController,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Teacher name',
              prefixIcon: Icon(Icons.person_add_alt_outlined),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _teacherEmailController,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              labelText: 'Teacher email',
              prefixIcon: Icon(Icons.alternate_email_rounded),
            ),
          ),
          const SizedBox(height: 10),
          _secondaryButton(
            icon: Icons.person_add_alt_rounded,
            label: 'Add / Update Teacher',
            onPressed: _isSaving ? null : _createTeacher,
          ),
          const SizedBox(height: 12),
          _teacherDropdown(label: 'Class teacher', showRefresh: true),
          if (_teachers.isEmpty) ...[
            const SizedBox(height: 8),
            _muted('No teacher profiles found yet. Add one above first.'),
          ],
          const SizedBox(height: 12),
          _primaryButton(
            icon: Icons.save_rounded,
            label: 'Allocate Teacher',
            onPressed: _isSaving ? null : _assignTeacher,
          ),
        ],
      ),
    );
  }

  Widget _buildTimetableCard() {
    return _section(
      icon: Icons.calendar_month_outlined,
      title: 'Timetable Period',
      child: Column(
        children: [
          _classDropdown(),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<int>(
                  value: _selectedDay,
                  decoration: const InputDecoration(labelText: 'Day'),
                  items: List.generate(
                    _days.length,
                    (index) => DropdownMenuItem(
                      value: index,
                      child: Text(_days[index]),
                    ),
                  ),
                  onChanged: _isSaving
                      ? null
                      : (value) => setState(() => _selectedDay = value ?? 0),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: DropdownButtonFormField<int>(
                  value: _periodNumber,
                  decoration: const InputDecoration(labelText: 'Period'),
                  items: List.generate(
                    8,
                    (index) => DropdownMenuItem(
                      value: index + 1,
                      child: Text('${index + 1}'),
                    ),
                  ),
                  onChanged: _isSaving
                      ? null
                      : (value) => setState(() => _periodNumber = value ?? 1),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _teacherDropdown(label: 'Subject teacher', showRefresh: false),
          const SizedBox(height: 10),
          _subjectDropdown(),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: _timeField(_startsAtController, 'Start')),
              const SizedBox(width: 10),
              Expanded(child: _timeField(_endsAtController, 'End')),
            ],
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _roomController,
            decoration: const InputDecoration(
              labelText: 'Room',
              prefixIcon: Icon(Icons.meeting_room_outlined),
            ),
          ),
          const SizedBox(height: 12),
          _primaryButton(
            icon: Icons.event_available_rounded,
            label: 'Save Period',
            onPressed: _isSaving ? null : _savePeriod,
          ),
        ],
      ),
    );
  }

  Widget _buildBroadcastCard() {
    return _section(
      icon: Icons.campaign_outlined,
      title: 'Broadcast Notice',
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: _noticeTargetDropdown()),
              const SizedBox(width: 10),
              Expanded(child: _subjectDropdown()),
            ],
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _noticeController,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Notice message',
              prefixIcon: Icon(Icons.notes_outlined),
            ),
          ),
          const SizedBox(height: 12),
          _primaryButton(
            icon: Icons.send_rounded,
            label: 'Post Notice',
            onPressed: _isSaving ? null : _postNotice,
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentSetupCard() {
    return _section(
      icon: Icons.fact_check_outlined,
      title: 'Current Setup',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _subhead('Class teachers'),
          if (_assignments.isEmpty)
            _muted('No class teacher allocations yet.')
          else
            ..._assignments.map(
              (item) => _listRow(
                Icons.person_pin_circle_outlined,
                item.className,
                '${item.teacherName} - ${item.subject}',
              ),
            ),
          const SizedBox(height: 12),
          _subhead('$_selectedClass timetable'),
          if (_periods.isEmpty)
            _muted('No timetable periods saved for this classroom yet.')
          else
            ..._periods.take(8).map(
              (item) => _listRow(
                Icons.schedule_outlined,
                '${_days[item.dayIndex]} P${item.periodNumber} - ${item.subject}',
                '${item.timeLabel} - ${item.teacherName} - ${item.room}',
              ),
            ),
          const SizedBox(height: 12),
          _subhead('Recent notices'),
          if (_notices.isEmpty)
            _muted('No broadcast notices yet.')
          else
            ..._notices.map(
              (item) => _listRow(
                Icons.campaign_outlined,
                item.targetClass,
                item.message,
              ),
            ),
        ],
      ),
    );
  }

  Widget _classDropdown() {
    final values = SchoolAdminService.classes;
    return DropdownButtonFormField<String>(
      value: values.contains(_selectedClass) ? _selectedClass : values.first,
      decoration: const InputDecoration(
        labelText: 'Classroom',
        prefixIcon: Icon(Icons.class_outlined),
      ),
      items: values
          .map((item) => DropdownMenuItem(value: item, child: Text(item)))
          .toList(),
      onChanged: _isSaving
          ? null
          : (value) async {
              setState(() => _selectedClass = value ?? values.first);
              await _reloadClassData();
            },
    );
  }

  Widget _noticeTargetDropdown() {
    final values = ['All', ...SchoolAdminService.classes];
    return DropdownButtonFormField<String>(
      value: _noticeTarget,
      decoration: const InputDecoration(
        labelText: 'Send to',
        prefixIcon: Icon(Icons.groups_outlined),
      ),
      items: values
          .map((item) => DropdownMenuItem(value: item, child: Text(item)))
          .toList(),
      onChanged: _isSaving
          ? null
          : (value) => setState(() => _noticeTarget = value ?? 'All'),
    );
  }

  Widget _teacherDropdown({
    required String label,
    required bool showRefresh,
  }) {
    final dropdown = DropdownButtonFormField<String>(
      value: _selectedTeacherEmail,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: const Icon(Icons.person_outline_rounded),
      ),
      items: _teachers
          .map(
            (teacher) => DropdownMenuItem(
              value: teacher.email,
              child: Text(teacher.fullName),
            ),
          )
          .toList(),
      onChanged: _isSaving
          ? null
          : (value) => setState(() => _selectedTeacherEmail = value),
    );

    if (!showRefresh) return dropdown;

    return Row(
      children: [
        Expanded(child: dropdown),
        const SizedBox(width: 8),
        IconButton(
          onPressed: _isSaving ? null : _refreshTeachers,
          icon: const Icon(Icons.refresh_rounded),
          tooltip: 'Refresh teachers',
          color: AppTheme.primary700,
        ),
      ],
    );
  }

  Widget _subjectDropdown() {
    return DropdownButtonFormField<String>(
      value: _selectedSubject,
      decoration: const InputDecoration(
        labelText: 'Subject',
        prefixIcon: Icon(Icons.menu_book_outlined),
      ),
      items: SchoolAdminService.subjects
          .map((item) => DropdownMenuItem(value: item, child: Text(item)))
          .toList(),
      onChanged: _isSaving
          ? null
          : (value) => setState(() => _selectedSubject = value ?? 'General'),
    );
  }

  Widget _timeField(TextEditingController controller, String label) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: const Icon(Icons.access_time_rounded),
      ),
    );
  }

  Widget _primaryButton({
    required IconData icon,
    required String label,
    required VoidCallback? onPressed,
  }) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 18),
        label: Text(label),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.primary700,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
    );
  }

  Widget _secondaryButton({
    required IconData icon,
    required String label,
    required VoidCallback? onPressed,
  }) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 18),
        label: Text(label),
        style: OutlinedButton.styleFrom(
          foregroundColor: AppTheme.primary700,
          side: BorderSide(color: AppTheme.outlineColor),
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
    );
  }

  Widget _section({
    required IconData icon,
    required String title,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _panelDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppTheme.primary700, size: 20),
              const SizedBox(width: 8),
              Text(
                title,
                style: GoogleFonts.manrope(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.textColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }

  Widget _subhead(String text) {
    return Text(
      text,
      style: GoogleFonts.manrope(
        fontSize: 13,
        fontWeight: FontWeight.w800,
        color: AppTheme.textColor,
      ),
    );
  }

  Widget _muted(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Text(
        text,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 12,
          color: AppTheme.mutedColor,
        ),
      ),
    );
  }

  Widget _listRow(IconData icon, String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppTheme.mutedColor),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textColor,
                  ),
                ),
                Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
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
    );
  }

  BoxDecoration _panelDecoration() {
    return BoxDecoration(
      color: AppTheme.surfaceColor,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: AppTheme.outlineColor),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withAlpha(12),
          blurRadius: 8,
          offset: const Offset(0, 2),
        ),
      ],
    );
  }
}
