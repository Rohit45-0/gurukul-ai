import '../../core/app_export.dart';
import '../../services/auth_service.dart';
import '../../services/profile_service.dart';
import './widgets/home_ai_widget.dart';
import './widgets/home_attendance_card_widget.dart';
import './widgets/home_attention_widget.dart';
import './widgets/home_broadcast_widget.dart';
import './widgets/home_chart_widget.dart';
import './widgets/home_greeting_widget.dart';
import './widgets/home_summary_row_widget.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  // TODO: Replace with Riverpod/Bloc for production
  int _navIndex = 0;
  bool _isLoading = true;
  late AnimationController _entranceController;
  late List<Animation<double>> _cardAnimations;

  // Mock teacher data
  final _teacher = {
    'name': 'Sunita Patil',
    'role': 'Class Teacher',
    'division': 'Std 8 Div A',
    'avatarUrl':
        'https://img.rocket.new/generatedImages/rocket_gen_img_11c0c561f-1763297347886.png',
    'avatarSemanticLabel':
        'Professional headshot of Indian woman teacher with black hair in formal attire',
  };

  @override
  void initState() {
    super.initState();
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _cardAnimations = List.generate(
      6,
      (i) => CurvedAnimation(
        parent: _entranceController,
        curve: Interval(i * 0.08, (i * 0.08) + 0.5, curve: Curves.easeOutCubic),
      ),
    );

    _loadTeacherProfile();

    // TODO: Replace with actual data fetch
    Future.delayed(const Duration(milliseconds: 600), () {
      if (mounted) {
        setState(() => _isLoading = false);
        _entranceController.forward();
      }
    });
  }

  Future<void> _loadTeacherProfile() async {
    final profile = await ProfileService.profileForCurrentUser();
    if (!mounted || profile == null || profile.role != AppUserRole.teacher) {
      return;
    }

    setState(() {
      _teacher['name'] = profile.fullName;
      _teacher['division'] = profile.className;
      _teacher['subject'] = profile.subject ?? _teacher['subject'] ?? '';
    });
  }

  @override
  void dispose() {
    _entranceController.dispose();
    super.dispose();
  }

  void _onNavTap(int index) {
    // TODO: Replace with Riverpod/Bloc navigation state
    if (index == _navIndex) return;
    setState(() => _navIndex = index);
    switch (index) {
      case 1:
        Navigator.pushNamed(context, AppRoutes.attendanceScreen);
        break;
      case 2:
        Navigator.pushNamed(context, AppRoutes.classesScreen);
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
      bottomNavigationBar: isTablet
          ? null
          : AppNavigation(
              currentIndex: _navIndex,
              onDestinationSelected: _onNavTap,
            ),
    );
  }

  Widget _buildPhoneLayout() {
    if (_isLoading) return const HomeScreenSkeleton();
    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        _buildSliverAppBar(),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              _buildAnimatedCard(0, HomeGreetingWidget(teacher: _teacher)),
              const SizedBox(height: 12),
              _buildAnimatedCard(
                1,
                HomeAttendanceCardWidget(
                  pendingCount: 41,
                  totalStudents: 41,
                  onMarkNow: () =>
                      Navigator.pushNamed(context, AppRoutes.attendanceScreen),
                ),
              ),
              const SizedBox(height: 12),
              _buildAnimatedCard(
                2,
                HomeSummaryRowWidget(
                  periodsToday: 4,
                  periodsCompleted: 2,
                  homeworkPending: 12,
                  onPeriodsTap: () =>
                      Navigator.pushNamed(context, AppRoutes.classesScreen),
                  onHomeworkTap: () {},
                ),
              ),
              const SizedBox(height: 12),
              _buildAnimatedCard(3, const HomeChartWidget()),
              const SizedBox(height: 12),
              _buildAnimatedCard(4, HomeAttentionWidget(onStudentTap: (_) {})),
              const SizedBox(height: 12),
              _buildAnimatedCard(5, HomeBroadcastWidget(onSendNotice: () {})),
              const SizedBox(height: 12),
              _buildAnimatedCard(
                5,
                HomeAiWidget(
                  onAskAi: () {
                    Navigator.pushNamed(
                      context,
                      AppRoutes.teacherAiAssistantScreen,
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              _buildAnimatedCard(5, _buildHomeworkGeneratorCard()),
              const SizedBox(height: 8),
            ]),
          ),
        ),
      ],
    );
  }

  Widget _buildTabletLayout() {
    if (_isLoading) return const HomeScreenSkeleton();
    return Row(
      children: [
        AppNavigation(
          currentIndex: _navIndex,
          onDestinationSelected: _onNavTap,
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
                    _buildAnimatedCard(
                      0,
                      HomeGreetingWidget(teacher: _teacher),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 6,
                          child: Column(
                            children: [
                              _buildAnimatedCard(
                                1,
                                HomeAttendanceCardWidget(
                                  pendingCount: 41,
                                  totalStudents: 41,
                                  onMarkNow: () => Navigator.pushNamed(
                                    context,
                                    AppRoutes.attendanceScreen,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              _buildAnimatedCard(3, const HomeChartWidget()),
                              const SizedBox(height: 16),
                              _buildAnimatedCard(
                                4,
                                HomeAttentionWidget(onStudentTap: (_) {}),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          flex: 4,
                          child: Column(
                            children: [
                              _buildAnimatedCard(
                                2,
                                HomeSummaryRowWidget(
                                  periodsToday: 4,
                                  periodsCompleted: 2,
                                  homeworkPending: 12,
                                  onPeriodsTap: () => Navigator.pushNamed(
                                    context,
                                    AppRoutes.classesScreen,
                                  ),
                                  onHomeworkTap: () {},
                                  vertical: true,
                                ),
                              ),
                              const SizedBox(height: 16),
                              _buildAnimatedCard(
                                5,
                                HomeBroadcastWidget(onSendNotice: () {}),
                              ),
                              const SizedBox(height: 16),
                              _buildAnimatedCard(
                                5,
                                HomeAiWidget(
                                  onAskAi: () {
                                    Navigator.pushNamed(
                                      context,
                                      AppRoutes.teacherAiAssistantScreen,
                                    );
                                  },
                                ),
                              ),
                              const SizedBox(height: 16),
                              _buildAnimatedCard(
                                5,
                                _buildHomeworkGeneratorCard(),
                              ),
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
      surfaceTintColor: AppTheme.primary700,
      floating: true,
      snap: true,
      pinned: false,
      automaticallyImplyLeading: false,
      title: Row(
        children: [
          Image.network(
            'https://images.pexels.com/photos/159844/cellular-education-classroom-159844.jpeg',
            width: 28,
            height: 28,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => const Icon(
              Icons.school_rounded,
              color: AppTheme.primary700,
              size: 28,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            'TeacherDesk',
            style: GoogleFonts.manrope(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppTheme.primary700,
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(
            Icons.notifications_outlined,
            color: AppTheme.textColor,
          ),
          tooltip: 'Notifications',
          onPressed: () {},
        ),
        IconButton(
          icon: const Icon(Icons.logout_rounded, color: AppTheme.textColor),
          tooltip: 'Sign Out',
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
        Padding(
          padding: const EdgeInsets.only(right: 12),
          child: GestureDetector(
            onTap: () => Navigator.pushNamed(context, AppRoutes.profileScreen),
            child: CircleAvatar(
              radius: 18,
              backgroundColor: AppTheme.primaryContainer,
              child: CustomImageWidget(
                imageUrl:
                    'https://images.pexels.com/photos/3769021/pexels-photo-3769021.jpeg',
                width: 36,
                height: 36,
                fit: BoxFit.cover,
                semanticLabel:
                    'Profile photo of teacher Sunita Patil, Indian woman with professional appearance',
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAnimatedCard(int index, Widget child) {
    final animation = index < _cardAnimations.length
        ? _cardAnimations[index]
        : _cardAnimations.last;
    return FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.04),
          end: Offset.zero,
        ).animate(animation),
        child: child,
      ),
    );
  }

  Widget _buildHomeworkGeneratorCard() {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => Navigator.pushNamed(
          context,
          AppRoutes.teacherHomeworkGeneratorScreen,
        ),
        borderRadius: BorderRadius.circular(16),
        splashColor: AppTheme.primaryContainer,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppTheme.primary700.withAlpha(20),
                AppTheme.success.withAlpha(20),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppTheme.primary700.withAlpha(38),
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
                    colors: [AppTheme.primary700, AppTheme.success],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.assignment_add,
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
                          'Homework Generator',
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
                            color: AppTheme.successContainer,
                            borderRadius: BorderRadius.circular(100),
                          ),
                          child: Text(
                            'AI',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.success,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Pick topic · difficulty · marks → auto-generate',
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
