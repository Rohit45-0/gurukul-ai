import '../../core/app_export.dart';
import '../../services/auth_service.dart';
import '../../services/profile_service.dart';
import './widgets/student_attendance_summary_widget.dart';
import './widgets/student_fee_widget.dart';
import './widgets/student_greeting_widget.dart';
import './widgets/student_homework_card_widget.dart';
import './widgets/student_notice_widget.dart';
import './widgets/student_timetable_strip_widget.dart';

class StudentHomeScreen extends StatefulWidget {
  const StudentHomeScreen({super.key});

  @override
  State<StudentHomeScreen> createState() => _StudentHomeScreenState();
}

class _StudentHomeScreenState extends State<StudentHomeScreen>
    with SingleTickerProviderStateMixin {
  int _navIndex = 0;
  bool _isLoading = true;
  late AnimationController _entranceController;
  late List<Animation<double>> _cardAnimations;

  final _student = {
    'name': 'Aarav Joshi',
    'class': 'Std 8 Div A',
    'rollNo': '01',
    'avatarUrl':
        'https://images.pexels.com/photos/1516680/pexels-photo-1516680.jpeg',
    'avatarLabel':
        'Young Indian school boy with short hair smiling in school uniform',
  };

  @override
  void initState() {
    super.initState();
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _cardAnimations = List.generate(
      7,
      (i) => CurvedAnimation(
        parent: _entranceController,
        curve: Interval(i * 0.08, (i * 0.08) + 0.5, curve: Curves.easeOutCubic),
      ),
    );
    _loadStudentProfile();
    Future.delayed(const Duration(milliseconds: 600), () {
      if (mounted) {
        setState(() => _isLoading = false);
        _entranceController.forward();
      }
    });
  }

  Future<void> _loadStudentProfile() async {
    final profile = await ProfileService.profileForCurrentUser();
    if (!mounted || profile == null || profile.role != AppUserRole.student) {
      return;
    }

    setState(() {
      _student['name'] = profile.fullName;
      _student['class'] = profile.className;
      _student['rollNo'] = profile.rollNo ?? _student['rollNo'] ?? '01';
    });
  }

  @override
  void dispose() {
    _entranceController.dispose();
    super.dispose();
  }

  void _onNavTap(int index) {
    if (index == _navIndex) return;
    setState(() => _navIndex = index);
    switch (index) {
      case 1:
        Navigator.pushNamed(context, AppRoutes.studentTimetableScreen);
        break;
      case 2:
        Navigator.pushNamed(context, AppRoutes.studentHomeworkScreen);
        break;
      case 3:
        Navigator.pushNamed(context, AppRoutes.studentResultsScreen);
        break;
      case 4:
        Navigator.pushNamed(context, AppRoutes.studentInboxScreen);
        break;
    }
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

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.of(context).size.width >= 600;
    return Scaffold(
      backgroundColor: AppTheme.bgColor,
      body: SafeArea(
        child: isTablet ? _buildTabletLayout() : _buildPhoneLayout(),
      ),
      bottomNavigationBar: isTablet ? null : _buildStudentNav(),
    );
  }

  Widget _buildStudentNav() {
    return NavigationBar(
      selectedIndex: _navIndex,
      onDestinationSelected: _onNavTap,
      backgroundColor: AppTheme.surfaceColor,
      indicatorColor: AppTheme.accentContainer,
      elevation: 3,
      shadowColor: Colors.black.withAlpha(20),
      height: 72,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      animationDuration: const Duration(milliseconds: 200),
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home_rounded),
          label: 'Home',
        ),
        NavigationDestination(
          icon: Icon(Icons.schedule_outlined),
          selectedIcon: Icon(Icons.schedule_rounded),
          label: 'Timetable',
        ),
        NavigationDestination(
          icon: Icon(Icons.assignment_outlined),
          selectedIcon: Icon(Icons.assignment_rounded),
          label: 'Homework',
        ),
        NavigationDestination(
          icon: Icon(Icons.bar_chart_rounded),
          selectedIcon: Icon(Icons.bar_chart_rounded),
          label: 'Results',
        ),
        NavigationDestination(
          icon: Icon(Icons.inbox_outlined),
          selectedIcon: Icon(Icons.inbox_rounded),
          label: 'Inbox',
        ),
      ],
    );
  }

  Widget _buildPhoneLayout() {
    if (_isLoading) {
      return const HomeScreenSkeleton();
    }
    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        _buildSliverAppBar(),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              _animated(0, StudentGreetingWidget(student: _student)),
              const SizedBox(height: 12),
              _animated(1, const StudentTimetableStripWidget()),
              const SizedBox(height: 12),
              _animated(2, _buildLearningVideosCard()),
              const SizedBox(height: 12),
              _animated(
                3,
                Row(
                  children: [
                    Expanded(
                      child: StudentHomeworkCardWidget(
                        dueCount: 2,
                        onTap: () => Navigator.pushNamed(
                          context,
                          AppRoutes.studentHomeworkScreen,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: StudentAttendanceSummaryWidget(percentage: 92),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              _animated(4, const StudentNoticeWidget()),
              const SizedBox(height: 12),
              _animated(5, const StudentFeeWidget()),
              const SizedBox(height: 12),
              _animated(6, _buildVoiceAssistantCard()),
            ]),
          ),
        ),
      ],
    );
  }

  Widget _buildTabletLayout() {
    if (_isLoading) {
      return const HomeScreenSkeleton();
    }
    return Row(
      children: [
        NavigationRail(
          selectedIndex: _navIndex,
          onDestinationSelected: _onNavTap,
          backgroundColor: AppTheme.surfaceColor,
          indicatorColor: AppTheme.accentContainer,
          extended: MediaQuery.of(context).size.width >= 840,
          selectedIconTheme: const IconThemeData(
            color: AppTheme.accent500,
            size: 22,
          ),
          unselectedIconTheme: const IconThemeData(
            color: AppTheme.mutedColor,
            size: 22,
          ),
          destinations: const [
            NavigationRailDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: Text('Home'),
            ),
            NavigationRailDestination(
              icon: Icon(Icons.schedule_outlined),
              selectedIcon: Icon(Icons.schedule_rounded),
              label: Text('Timetable'),
            ),
            NavigationRailDestination(
              icon: Icon(Icons.assignment_outlined),
              selectedIcon: Icon(Icons.assignment_rounded),
              label: Text('Homework'),
            ),
            NavigationRailDestination(
              icon: Icon(Icons.bar_chart_rounded),
              selectedIcon: Icon(Icons.bar_chart_rounded),
              label: Text('Results'),
            ),
            NavigationRailDestination(
              icon: Icon(Icons.inbox_outlined),
              selectedIcon: Icon(Icons.inbox_rounded),
              label: Text('Inbox'),
            ),
          ],
        ),
        Expanded(
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              _buildSliverAppBar(),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    _animated(0, StudentGreetingWidget(student: _student)),
                    const SizedBox(height: 16),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 6,
                          child: Column(
                            children: [
                              _animated(1, const StudentTimetableStripWidget()),
                              const SizedBox(height: 16),
                              _animated(3, const StudentNoticeWidget()),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          flex: 4,
                          child: Column(
                            children: [
                              _animated(
                                2,
                                StudentHomeworkCardWidget(
                                  dueCount: 2,
                                  onTap: () => Navigator.pushNamed(
                                    context,
                                    AppRoutes.studentHomeworkScreen,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              _animated(3, _buildLearningVideosCard()),
                              const SizedBox(height: 16),
                              _animated(
                                4,
                                StudentAttendanceSummaryWidget(percentage: 92),
                              ),
                              const SizedBox(height: 16),
                              _animated(5, const StudentFeeWidget()),
                              const SizedBox(height: 16),
                              _animated(6, _buildVoiceAssistantCard()),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ]),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSliverAppBar() {
    return SliverAppBar(
      backgroundColor: AppTheme.bgColor,
      elevation: 0,
      scrolledUnderElevation: 3,
      surfaceTintColor: AppTheme.accent500,
      pinned: true,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'TeacherDesk',
            style: GoogleFonts.manrope(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppTheme.textColor,
            ),
          ),
          Text(
            'Student · ${_student['class']}',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              color: AppTheme.mutedColor,
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.person_outline_rounded),
          tooltip: 'Profile',
          color: AppTheme.textColor,
          onPressed: () => Navigator.pushNamed(context, AppRoutes.profileScreen),
        ),
        IconButton(
          icon: const Icon(Icons.notifications_outlined),
          tooltip: 'Notifications',
          color: AppTheme.textColor,
          onPressed: () {},
        ),
        IconButton(
          icon: const Icon(Icons.logout_rounded),
          tooltip: 'Sign Out',
          color: AppTheme.textColor,
          onPressed: () {
            showDialog(
              context: context,
              builder: (ctx) => AlertDialog(
                title: Text(
                  'Sign Out',
                  style: GoogleFonts.manrope(fontWeight: FontWeight.w700),
                ),
                content: Text(
                  'Are you sure you want to sign out?',
                  style: GoogleFonts.plusJakartaSans(fontSize: 14),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: Text(
                      'Cancel',
                      style: GoogleFonts.plusJakartaSans(
                        color: AppTheme.mutedColor,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () async {
                      Navigator.pop(ctx);
                      await _signOut();
                    },
                    child: Text(
                      'Sign Out',
                      style: GoogleFonts.plusJakartaSans(
                        color: AppTheme.danger,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _animated(int index, Widget child) {
    return FadeTransition(
      opacity: _cardAnimations[index],
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.12),
          end: Offset.zero,
        ).animate(_cardAnimations[index]),
        child: child,
      ),
    );
  }

  Widget _buildLearningVideosCard() {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () =>
            Navigator.pushNamed(context, AppRoutes.studentLearningScreen),
        borderRadius: BorderRadius.circular(16),
        splashColor: AppTheme.primaryContainer,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.surfaceColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.primary700.withAlpha(35)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(12),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppTheme.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.ondemand_video_rounded,
                  color: AppTheme.primary700,
                  size: 22,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Learning Videos',
                      style: GoogleFonts.manrope(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textColor,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Watch lessons, then try the Learn & Repeat tab',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        color: AppTheme.mutedColor,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppTheme.mutedColor,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildVoiceAssistantCard() {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () =>
            Navigator.pushNamed(context, AppRoutes.studentVoiceAssistantScreen),
        borderRadius: BorderRadius.circular(16),
        splashColor: AppTheme.accentContainer,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppTheme.accent500.withAlpha(20),
                AppTheme.primary700.withAlpha(20),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppTheme.accent500.withAlpha(50),
              width: 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppTheme.accent500, AppTheme.primary700],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.mic_rounded,
                  color: Colors.white,
                  size: 22,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'AI Voice Assistant',
                          style: GoogleFonts.manrope(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textColor,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.accentContainer,
                            borderRadius: BorderRadius.circular(100),
                          ),
                          child: Text(
                            'New',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.accent500,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Answer questions by voice · Get rated by AI',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        color: AppTheme.mutedColor,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppTheme.mutedColor,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
