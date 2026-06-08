import '../../core/app_export.dart';
import '../../services/auth_service.dart';
import '../../services/profile_service.dart';
import '../../services/student_learning_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {
  final StudentLearningService _learningService = StudentLearningService();

  bool _isLoading = true;
  late AnimationController _entranceController;
  String _selectedLanguage = 'English';
  bool _notificationsEnabled = true;
  bool _largeTextEnabled = false;
  AppUserProfile? _profile;
  StudentLearningProgress _learningProgress =
      const StudentLearningProgress.empty();

  final _teacher = {
    'name': 'Sunita Patil',
    'role': 'Class Teacher',
    'division': 'Std 8 Div A',
    'subject': 'Mathematics',
    'school': 'Shivaji Vidyalaya, Pune',
    'employeeId': 'EMP-2019-047',
    'email': 'sunita.patil@shivajividyalaya.edu',
    'phone': '+91 98765 43210',
    'joiningYear': '2019',
    'avatarUrl':
        'https://img.rocket.new/generatedImages/rocket_gen_img_11c0c561f-1763297347886.png',
    'avatarLabel':
        'Professional headshot of Indian woman teacher with black hair in formal attire',
  };

  @override
  void initState() {
    super.initState();
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _loadProfile();
  }

  @override
  void dispose() {
    _entranceController.dispose();
    super.dispose();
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

  Future<void> _loadProfile() async {
    final profile = await ProfileService.profileForCurrentUser();
    final progress = await _learningService.loadProgress(profile);
    if (!mounted) return;
    setState(() {
      _profile = profile;
      _learningProgress = progress;
      _isLoading = false;
    });
    _entranceController.forward();
  }

  String get _displayName => _profile?.fullName ?? _teacher['name']!;

  String get _roleLabel {
    final role = _profile?.role;
    if (role == AppUserRole.student) return 'Student';
    if (role == AppUserRole.admin) return 'Admin';
    return _teacher['role']!;
  }

  String get _division => _profile?.className ?? _teacher['division']!;

  String get _subject => _profile?.subject ?? _teacher['subject']!;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgColor,
      body: SafeArea(
        child: _isLoading
            ? const LoadingSkeletonWidget(height: 200)
            : CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  _buildSliverAppBar(),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 40),
                    sliver: SliverList(
                      delegate: SliverChildListDelegate([
                        _buildProfileCard(),
                        const SizedBox(height: 16),
                        if (_profile?.role == AppUserRole.student) ...[
                          _buildAchievementSection(),
                          const SizedBox(height: 16),
                        ],
                        _buildInfoSection(),
                        const SizedBox(height: 16),
                        _buildPreferencesSection(),
                        const SizedBox(height: 16),
                        _buildActionsSection(),
                      ]),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildSliverAppBar() {
    return SliverAppBar(
      backgroundColor: AppTheme.bgColor,
      elevation: 0,
      scrolledUnderElevation: 3,
      surfaceTintColor: AppTheme.primary700,
      pinned: true,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_rounded),
        onPressed: () => Navigator.pop(context),
        color: AppTheme.textColor,
        tooltip: 'Back',
      ),
      title: Text(
        'Profile',
        style: GoogleFonts.manrope(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: AppTheme.textColor,
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.edit_outlined),
          tooltip: 'Edit profile',
          color: AppTheme.textColor,
          onPressed: () {},
        ),
      ],
    );
  }

  Widget _buildProfileCard() {
    return FadeTransition(
      opacity: _entranceController,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppTheme.primary700, AppTheme.primary500],
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: AppTheme.primary700.withAlpha(60),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(100),
                border: Border.all(color: Colors.white.withAlpha(80), width: 2),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(100),
                child: CachedNetworkImage(
                  imageUrl: _teacher['avatarUrl']!,
                  fit: BoxFit.cover,
                  placeholder: (_, __) => Container(
                    color: AppTheme.primaryContainer,
                    child: const Icon(
                      Icons.person_rounded,
                      color: AppTheme.primary700,
                      size: 36,
                    ),
                  ),
                  errorWidget: (_, __, ___) => Container(
                    color: AppTheme.primaryContainer,
                    child: const Icon(
                      Icons.person_rounded,
                      color: AppTheme.primary700,
                      size: 36,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _displayName,
                    style: GoogleFonts.manrope(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withAlpha(30),
                      borderRadius: BorderRadius.circular(100),
                    ),
                    child: Text(
                      '$_roleLabel - $_division',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        color: Colors.white.withAlpha(220),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _profile?.role == AppUserRole.student
                        ? 'Learning achievements profile'
                        : _teacher['school']!,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      color: Colors.white.withAlpha(180),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoSection() {
    final isStudent = _profile?.role == AppUserRole.student;
    return _buildSection(
      title: isStudent ? 'Student Information' : 'Teacher Information',
      icon: Icons.badge_outlined,
      children: [
        if (isStudent) ...[
          _infoRow(Icons.email_outlined, 'Email', _profile?.email ?? '-'),
          _infoRow(Icons.class_outlined, 'Classroom', _division),
          _infoRow(
            Icons.format_list_numbered_rounded,
            'Roll No',
            _profile?.rollNo ?? '-',
          ),
          _infoRow(
            Icons.workspace_premium_outlined,
            'Learning Best',
            '${_learningProgress.bestScore.toStringAsFixed(1)} / 10',
          ),
        ] else ...[
          _infoRow(Icons.badge_outlined, 'Employee ID', _teacher['employeeId']!),
          _infoRow(
            Icons.email_outlined,
            'Email',
            _profile?.email ?? _teacher['email']!,
          ),
          _infoRow(Icons.phone_outlined, 'Phone', _teacher['phone']!),
          _infoRow(Icons.subject_rounded, 'Subject', _subject),
          _infoRow(
            Icons.calendar_today_outlined,
            'Joined',
            'Since ${_teacher['joiningYear']}',
          ),
        ],
      ],
    );
  }

  Widget _buildAchievementSection() {
    final progress = _learningProgress;
    return _buildSection(
      title: 'Learning Achievements',
      icon: Icons.emoji_events_outlined,
      children: [
        Row(
          children: [
            _achievementMetric(
              Icons.local_fire_department_rounded,
              '${progress.streakCount}',
              'Streak',
              AppTheme.warning,
            ),
            const SizedBox(width: 8),
            _achievementMetric(
              Icons.bolt_rounded,
              '${progress.xpPoints}',
              'XP',
              AppTheme.accent500,
            ),
            const SizedBox(width: 8),
            _achievementMetric(
              Icons.record_voice_over_rounded,
              '${progress.totalAttempts}',
              'Attempts',
              AppTheme.primary700,
            ),
          ],
        ),
        if (progress.badges.isNotEmpty) ...[
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: progress.badges
                .map(
                  (badge) => Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.warningContainer,
                      borderRadius: BorderRadius.circular(100),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _badgeIcon(badge.iconName),
                          size: 15,
                          color: AppTheme.onWarningContainer,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          badge.label,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.onWarningContainer,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
                .toList(),
          ),
        ] else ...[
          const SizedBox(height: 12),
          Text(
            'Complete one Read & Repeat practice to unlock your first badge.',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              color: AppTheme.mutedColor,
            ),
          ),
        ],
      ],
    );
  }

  Widget _achievementMetric(
    IconData icon,
    String value,
    String label,
    Color color,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: color.withAlpha(22),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 4),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.manrope(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppTheme.textColor,
              ),
            ),
            Text(
              label,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 10,
                color: AppTheme.mutedColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _badgeIcon(String iconName) {
    switch (iconName) {
      case 'record_voice_over':
        return Icons.record_voice_over_rounded;
      case 'workspace_premium':
        return Icons.workspace_premium_rounded;
      case 'local_fire_department':
        return Icons.local_fire_department_rounded;
      case 'military_tech':
        return Icons.military_tech_rounded;
      case 'public':
        return Icons.public_rounded;
      default:
        return Icons.emoji_events_rounded;
    }
  }

  Widget _buildPreferencesSection() {
    return _buildSection(
      title: 'Preferences',
      icon: Icons.tune_rounded,
      children: [
        _switchRow(
          Icons.notifications_outlined,
          'Notifications',
          'Receive alerts for attendance, exams, messages',
          _notificationsEnabled,
          (val) => setState(() => _notificationsEnabled = val),
        ),
        const Divider(height: 1),
        _switchRow(
          Icons.text_fields_rounded,
          'Large Text',
          'Increase text size for better readability',
          _largeTextEnabled,
          (val) => setState(() => _largeTextEnabled = val),
        ),
        const Divider(height: 1),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppTheme.primaryContainer,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.language_rounded,
                  color: AppTheme.primary700,
                  size: 18,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Language',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: AppTheme.textColor,
                      ),
                    ),
                    Text(
                      'App display language',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        color: AppTheme.mutedColor,
                      ),
                    ),
                  ],
                ),
              ),
              DropdownButton<String>(
                value: _selectedLanguage,
                underline: const SizedBox(),
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.primary700,
                ),
                items: ['English', 'मराठी'].map((lang) {
                  return DropdownMenuItem(value: lang, child: Text(lang));
                }).toList(),
                onChanged: (val) => setState(() => _selectedLanguage = val!),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActionsSection() {
    return _buildSection(
      title: 'Account',
      icon: Icons.manage_accounts_outlined,
      children: [
        _actionRow(Icons.lock_outline_rounded, 'Change Password', () {}),
        const Divider(height: 1),
        _actionRow(Icons.help_outline_rounded, 'Help & Support', () {}),
        const Divider(height: 1),
        _actionRow(Icons.info_outline_rounded, 'About TeacherDesk', () {}),
        if (_profile?.role != AppUserRole.student) ...[
          const Divider(height: 1),
          _actionRow(
            Icons.switch_account_rounded,
            'Switch to Student View',
            () async {
              await AuthService.setPreferredRole(AppUserRole.student);
              if (!mounted) return;
              Navigator.pushNamedAndRemoveUntil(
                context,
                AppRoutes.studentHomeScreen,
                (route) => false,
              );
            },
            color: AppTheme.primary700,
          ),
        ],
        const Divider(height: 1),
        _actionRow(Icons.logout_rounded, 'Sign Out', () {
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
        }, color: AppTheme.danger),
      ],
    );
  }

  Widget _buildSection({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(15),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
            child: Row(
              children: [
                Icon(icon, size: 16, color: AppTheme.primary700),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: GoogleFonts.manrope(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.primary700,
                    letterSpacing: 0.3,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Column(children: children),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppTheme.primaryContainer,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: AppTheme.primary700, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    color: AppTheme.mutedColor,
                  ),
                ),
                Text(
                  value,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.textColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _switchRow(
    IconData icon,
    String label,
    String subtitle,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppTheme.primaryContainer,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: AppTheme.primary700, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.textColor,
                  ),
                ),
                Text(
                  subtitle,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    color: AppTheme.mutedColor,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: AppTheme.primary700,
          ),
        ],
      ),
    );
  }

  Widget _actionRow(
    IconData icon,
    String label,
    VoidCallback onTap, {
    Color? color,
  }) {
    final c = color ?? AppTheme.textColor;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: color != null
                    ? (color == AppTheme.danger
                          ? AppTheme.dangerContainer
                          : AppTheme.primaryContainer)
                    : AppTheme.surfaceVariantColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: c, size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: c,
                ),
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: AppTheme.mutedColor,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}
