import '../../core/app_export.dart';

class StudentResultsScreen extends StatefulWidget {
  const StudentResultsScreen({super.key});

  @override
  State<StudentResultsScreen> createState() => _StudentResultsScreenState();
}

class _StudentResultsScreenState extends State<StudentResultsScreen> {
  int _navIndex = 3;
  String _selectedExamType = 'Unit Test 1';

  final _examTypes = ['Unit Test 1', 'Half Yearly', 'Annual'];

  final _results = {
    'Unit Test 1': [
      {
        'subject': 'Mathematics',
        'marks': 22,
        'maxMarks': 25,
        'grade': 'A+',
        'icon': Icons.calculate_outlined,
      },
      {
        'subject': 'Science',
        'marks': 20,
        'maxMarks': 25,
        'grade': 'A',
        'icon': Icons.science_outlined,
      },
      {
        'subject': 'English',
        'marks': 18,
        'maxMarks': 25,
        'grade': 'B+',
        'icon': Icons.menu_book_outlined,
      },
      {
        'subject': 'Marathi',
        'marks': 23,
        'maxMarks': 25,
        'grade': 'A+',
        'icon': Icons.translate_outlined,
      },
      {
        'subject': 'History',
        'marks': 19,
        'maxMarks': 25,
        'grade': 'A',
        'icon': Icons.history_edu_outlined,
      },
    ],
    'Half Yearly': [
      {
        'subject': 'Mathematics',
        'marks': 68,
        'maxMarks': 80,
        'grade': 'A',
        'icon': Icons.calculate_outlined,
      },
      {
        'subject': 'Science',
        'marks': 72,
        'maxMarks': 80,
        'grade': 'A+',
        'icon': Icons.science_outlined,
      },
      {
        'subject': 'English',
        'marks': 61,
        'maxMarks': 80,
        'grade': 'B+',
        'icon': Icons.menu_book_outlined,
      },
      {
        'subject': 'Marathi',
        'marks': 74,
        'maxMarks': 80,
        'grade': 'A+',
        'icon': Icons.translate_outlined,
      },
      {
        'subject': 'History',
        'marks': 65,
        'maxMarks': 80,
        'grade': 'A',
        'icon': Icons.history_edu_outlined,
      },
    ],
    'Annual': [],
  };

  void _onNavTap(int index) {
    if (index == _navIndex) return;
    setState(() => _navIndex = index);
    switch (index) {
      case 0:
        Navigator.pushNamedAndRemoveUntil(
          context,
          AppRoutes.studentHomeScreen,
          (r) => false,
        );
        break;
      case 1:
        Navigator.pushNamed(context, AppRoutes.studentTimetableScreen);
        break;
      case 2:
        Navigator.pushNamed(context, AppRoutes.studentHomeworkScreen);
        break;
      case 4:
        Navigator.pushNamed(context, AppRoutes.studentInboxScreen);
        break;
    }
  }

  List<Map<String, dynamic>> get _currentResults =>
      (_results[_selectedExamType] ?? []).cast<Map<String, dynamic>>();

  double get _totalPercentage {
    if (_currentResults.isEmpty) return 0;
    final total = _currentResults.fold<int>(
      0,
      (s, r) => s + (r['marks'] as int),
    );
    final max = _currentResults.fold<int>(
      0,
      (s, r) => s + (r['maxMarks'] as int),
    );
    return max > 0 ? (total / max) * 100 : 0;
  }

  Color _gradeColor(String grade) {
    if (grade.startsWith('A')) return AppTheme.success;
    if (grade.startsWith('B')) return AppTheme.accent500;
    if (grade.startsWith('C')) return AppTheme.warning;
    return AppTheme.danger;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgColor,
      body: SafeArea(
        child: Column(
          children: [
            _buildAppBar(),
            _buildExamTypeSelector(),
            if (_currentResults.isNotEmpty) _buildSummaryCard(),
            Expanded(
              child: _currentResults.isEmpty
                  ? EmptyStateWidget(
                      icon: Icons.bar_chart_rounded,
                      title: 'Results not yet published',
                      description:
                          'Check back after the exam results are released.',
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
                      itemCount: _currentResults.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (ctx, i) =>
                          _buildResultCard(_currentResults[i]),
                    ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildStudentNav(),
    );
  }

  Widget _buildAppBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      color: AppTheme.bgColor,
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () => Navigator.pop(context),
            color: AppTheme.textColor,
            tooltip: 'Back',
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Results',
                  style: GoogleFonts.manrope(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textColor,
                  ),
                ),
                Text(
                  'Std 8 Div A · Aarav Joshi',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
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

  Widget _buildExamTypeSelector() {
    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _examTypes.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (ctx, i) {
          final isActive = _selectedExamType == _examTypes[i];
          return FilterChip(
            label: Text(_examTypes[i]),
            selected: isActive,
            onSelected: (_) =>
                setState(() => _selectedExamType = _examTypes[i]),
            backgroundColor: AppTheme.surfaceVariantColor,
            selectedColor: AppTheme.primaryContainer,
            labelStyle: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
              color: isActive ? AppTheme.primary700 : AppTheme.mutedColor,
            ),
            side: BorderSide.none,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(100),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSummaryCard() {
    final pct = _totalPercentage;
    final color = pct >= 80
        ? AppTheme.success
        : pct >= 60
        ? AppTheme.accent500
        : AppTheme.warning;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [color.withAlpha(30), color.withAlpha(10)],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withAlpha(60)),
        ),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: color.withAlpha(30),
                borderRadius: BorderRadius.circular(100),
              ),
              alignment: Alignment.center,
              child: Text(
                '${pct.toInt()}%',
                style: GoogleFonts.manrope(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$_selectedExamType Overall',
                    style: GoogleFonts.manrope(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textColor,
                    ),
                  ),
                  Text(
                    '${_currentResults.fold<int>(0, (s, r) => s + (r['marks'] as int))} / ${_currentResults.fold<int>(0, (s, r) => s + (r['maxMarks'] as int))} marks',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      color: AppTheme.mutedColor,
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

  Widget _buildResultCard(Map<String, dynamic> result) {
    final pct = (result['marks'] as int) / (result['maxMarks'] as int);
    final grade = result['grade'] as String;
    final gradeColor = _gradeColor(grade);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(12),
            blurRadius: 6,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppTheme.primaryContainer,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              result['icon'] as IconData,
              color: AppTheme.primary700,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  result['subject'] as String,
                  style: GoogleFonts.manrope(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textColor,
                  ),
                ),
                const SizedBox(height: 4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(100),
                  child: LinearProgressIndicator(
                    value: pct,
                    minHeight: 5,
                    backgroundColor: AppTheme.surfaceVariantColor,
                    valueColor: AlwaysStoppedAnimation<Color>(gradeColor),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: gradeColor.withAlpha(25),
                  borderRadius: BorderRadius.circular(100),
                ),
                alignment: Alignment.center,
                child: Text(
                  grade,
                  style: GoogleFonts.manrope(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: gradeColor,
                  ),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${result['marks']}/${result['maxMarks']}',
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

  Widget _buildStudentNav() {
    return NavigationBar(
      selectedIndex: _navIndex,
      onDestinationSelected: _onNavTap,
      backgroundColor: AppTheme.surfaceColor,
      indicatorColor: AppTheme.accentContainer,
      elevation: 3,
      height: 72,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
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
}