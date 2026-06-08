import '../../core/app_export.dart';
import './widgets/exam_card_widget.dart';
import './widgets/exam_filter_widget.dart';
import './widgets/exam_mark_entry_widget.dart';

// ── Mock Data ──────────────────────────────────────────────
final List<Map<String, dynamic>> _examMaps = [
  {
    'id': 'e01',
    'title': 'Unit Test 1 – Mathematics',
    'subject': 'Mathematics',
    'class': 'Std 8 Div A',
    'date': '12 Apr 2026',
    'maxMarks': 25,
    'status': 'pending',
    'submittedCount': 0,
    'totalStudents': 41,
    'type': 'unit_test',
  },
  {
    'id': 'e02',
    'title': 'Unit Test 1 – Science',
    'subject': 'Science',
    'class': 'Std 8 Div A',
    'date': '10 Apr 2026',
    'maxMarks': 25,
    'status': 'in_progress',
    'submittedCount': 28,
    'totalStudents': 41,
    'type': 'unit_test',
  },
  {
    'id': 'e03',
    'title': 'Half Yearly – English',
    'subject': 'English',
    'class': 'Std 8 Div A',
    'date': '05 Mar 2026',
    'maxMarks': 80,
    'status': 'submitted',
    'submittedCount': 41,
    'totalStudents': 41,
    'type': 'half_yearly',
  },
  {
    'id': 'e04',
    'title': 'Unit Test 1 – Marathi',
    'subject': 'Marathi',
    'class': 'Std 8 Div A',
    'date': '14 Apr 2026',
    'maxMarks': 25,
    'status': 'upcoming',
    'submittedCount': 0,
    'totalStudents': 41,
    'type': 'unit_test',
  },
  {
    'id': 'e05',
    'title': 'Unit Test 1 – History',
    'subject': 'History',
    'class': 'Std 8 Div A',
    'date': '08 Apr 2026',
    'maxMarks': 25,
    'status': 'approved',
    'submittedCount': 41,
    'totalStudents': 41,
    'type': 'unit_test',
  },
  {
    'id': 'e06',
    'title': 'Half Yearly – Mathematics',
    'subject': 'Mathematics',
    'class': 'Std 7 Div B',
    'date': '20 Mar 2026',
    'maxMarks': 80,
    'status': 'submitted',
    'submittedCount': 38,
    'totalStudents': 38,
    'type': 'half_yearly',
  },
];

class ExamItem {
  final String id;
  final String title;
  final String subject;
  final String className;
  final String date;
  final int maxMarks;
  final String status;
  final int submittedCount;
  final int totalStudents;
  final String type;

  ExamItem({
    required this.id,
    required this.title,
    required this.subject,
    required this.className,
    required this.date,
    required this.maxMarks,
    required this.status,
    required this.submittedCount,
    required this.totalStudents,
    required this.type,
  });

  factory ExamItem.fromMap(Map<String, dynamic> m) => ExamItem(
    id: m['id'],
    title: m['title'],
    subject: m['subject'],
    className: m['class'],
    date: m['date'],
    maxMarks: m['maxMarks'],
    status: m['status'],
    submittedCount: m['submittedCount'],
    totalStudents: m['totalStudents'],
    type: m['type'],
  );
}

class ExamsScreen extends StatefulWidget {
  const ExamsScreen({super.key});

  @override
  State<ExamsScreen> createState() => _ExamsScreenState();
}

class _ExamsScreenState extends State<ExamsScreen>
    with SingleTickerProviderStateMixin {
  int _navIndex = 3;
  bool _isLoading = true;
  String _activeFilter = 'all';
  late List<ExamItem> _exams;
  late List<ExamItem> _filtered;
  late AnimationController _entranceController;
  ExamItem? _selectedExam;

  @override
  void initState() {
    super.initState();
    _exams = _examMaps.map(ExamItem.fromMap).toList();
    _filtered = List.from(_exams);
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        setState(() => _isLoading = false);
        _entranceController.forward();
      }
    });
  }

  @override
  void dispose() {
    _entranceController.dispose();
    super.dispose();
  }

  void _applyFilter(String filter) {
    setState(() {
      _activeFilter = filter;
      if (filter == 'all') {
        _filtered = List.from(_exams);
      } else {
        _filtered = _exams.where((e) => e.status == filter).toList();
      }
    });
  }

  void _onNavTap(int index) {
    if (index == _navIndex) return;
    setState(() => _navIndex = index);
    switch (index) {
      case 0:
        Navigator.pushNamedAndRemoveUntil(
          context,
          AppRoutes.homeScreen,
          (r) => false,
        );
        break;
      case 1:
        Navigator.pushNamed(context, AppRoutes.attendanceScreen);
        break;
      case 2:
        Navigator.pushNamed(context, AppRoutes.classesScreen);
        break;
      case 4:
        Navigator.pushNamed(context, AppRoutes.messagesScreen);
        break;
    }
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
    if (_isLoading) return _buildSkeleton();
    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        _buildSliverAppBar(),
        SliverToBoxAdapter(
          child: ExamFilterWidget(
            activeFilter: _activeFilter,
            onFilterChanged: _applyFilter,
          ),
        ),
        _filtered.isEmpty
            ? SliverFillRemaining(
                child: EmptyStateWidget(
                  icon: Icons.assignment_outlined,
                  title: 'No exams found',
                  description: 'No exams match the selected filter.',
                ),
              )
            : SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate((ctx, i) {
                    final anim = CurvedAnimation(
                      parent: _entranceController,
                      curve: Interval(
                        i * 0.06,
                        (i * 0.06) + 0.5,
                        curve: Curves.easeOutCubic,
                      ),
                    );
                    return FadeTransition(
                      opacity: anim,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0, 0.15),
                          end: Offset.zero,
                        ).animate(anim),
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: ExamCardWidget(
                            exam: _filtered[i],
                            onEnterMarks: () => _openMarkEntry(_filtered[i]),
                          ),
                        ),
                      ),
                    );
                  }, childCount: _filtered.length),
                ),
              ),
      ],
    );
  }

  Widget _buildTabletLayout() {
    if (_isLoading) return _buildSkeleton();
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
              SliverToBoxAdapter(
                child: ExamFilterWidget(
                  activeFilter: _activeFilter,
                  onFilterChanged: _applyFilter,
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 1.6,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (ctx, i) => ExamCardWidget(
                      exam: _filtered[i],
                      onEnterMarks: () => _openMarkEntry(_filtered[i]),
                    ),
                    childCount: _filtered.length,
                  ),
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
      pinned: true,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Exams',
            style: GoogleFonts.manrope(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppTheme.textColor,
            ),
          ),
          Text(
            'Std 8 Div A · 8 Apr 2026',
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
          onPressed: () =>
              Navigator.pushNamed(context, AppRoutes.profileScreen),
        ),
      ],
    );
  }

  void _openMarkEntry(ExamItem exam) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ExamMarkEntryWidget(exam: exam),
    );
  }

  Widget _buildSkeleton() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 5,
      itemBuilder: (_, i) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: LoadingSkeletonWidget(height: 100, borderRadius: 16),
      ),
    );
  }
}
