import '../../core/app_export.dart';
import '../../services/profile_service.dart';
import '../../services/school_admin_service.dart';

class StudentTimetableScreen extends StatefulWidget {
  const StudentTimetableScreen({super.key});

  @override
  State<StudentTimetableScreen> createState() => _StudentTimetableScreenState();
}

class _StudentTimetableScreenState extends State<StudentTimetableScreen> {
  int _navIndex = 1;
  int _selectedDay = DateTime.now().weekday > 6
      ? 5
      : DateTime.now().weekday - 1; // 0=Mon
  String _className = 'Std 8 Div A';

  final _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];

  final Map<int, List<Map<String, dynamic>>> _timetable = {
    0: [
      // Monday
      {
        'subject': 'Mathematics',
        'teacher': 'Ms. Patil',
        'time': '8:00–8:45',
        'room': 'Room 12',
        'icon': Icons.calculate_outlined,
      },
      {
        'subject': 'Science',
        'teacher': 'Mr. Kulkarni',
        'time': '9:00–9:45',
        'room': 'Lab 2',
        'icon': Icons.science_outlined,
      },
      {
        'subject': 'English',
        'teacher': 'Ms. Sharma',
        'time': '10:00–10:45',
        'room': 'Room 12',
        'icon': Icons.menu_book_outlined,
      },
      {
        'subject': 'Lunch Break',
        'teacher': '',
        'time': '11:00–11:30',
        'room': '',
        'icon': Icons.restaurant_outlined,
      },
      {
        'subject': 'Marathi',
        'teacher': 'Mr. Desai',
        'time': '11:30–12:15',
        'room': 'Room 12',
        'icon': Icons.translate_outlined,
      },
      {
        'subject': 'History',
        'teacher': 'Ms. Joshi',
        'time': '12:15–1:00',
        'room': 'Room 12',
        'icon': Icons.history_edu_outlined,
      },
    ],
    1: [
      {
        'subject': 'Science',
        'teacher': 'Mr. Kulkarni',
        'time': '8:00–8:45',
        'room': 'Lab 2',
        'icon': Icons.science_outlined,
      },
      {
        'subject': 'Mathematics',
        'teacher': 'Ms. Patil',
        'time': '9:00–9:45',
        'room': 'Room 12',
        'icon': Icons.calculate_outlined,
      },
      {
        'subject': 'Geography',
        'teacher': 'Mr. Nair',
        'time': '10:00–10:45',
        'room': 'Room 12',
        'icon': Icons.public_outlined,
      },
      {
        'subject': 'Lunch Break',
        'teacher': '',
        'time': '11:00–11:30',
        'room': '',
        'icon': Icons.restaurant_outlined,
      },
      {
        'subject': 'English',
        'teacher': 'Ms. Sharma',
        'time': '11:30–12:15',
        'room': 'Room 12',
        'icon': Icons.menu_book_outlined,
      },
      {
        'subject': 'Art',
        'teacher': 'Ms. Wagh',
        'time': '12:15–1:00',
        'room': 'Art Room',
        'icon': Icons.palette_outlined,
      },
    ],
    2: [
      {
        'subject': 'Marathi',
        'teacher': 'Mr. Desai',
        'time': '8:00–8:45',
        'room': 'Room 12',
        'icon': Icons.translate_outlined,
      },
      {
        'subject': 'History',
        'teacher': 'Ms. Joshi',
        'time': '9:00–9:45',
        'room': 'Room 12',
        'icon': Icons.history_edu_outlined,
      },
      {
        'subject': 'Mathematics',
        'teacher': 'Ms. Patil',
        'time': '10:00–10:45',
        'room': 'Room 12',
        'icon': Icons.calculate_outlined,
      },
      {
        'subject': 'Lunch Break',
        'teacher': '',
        'time': '11:00–11:30',
        'room': '',
        'icon': Icons.restaurant_outlined,
      },
      {
        'subject': 'Science',
        'teacher': 'Mr. Kulkarni',
        'time': '11:30–12:15',
        'room': 'Lab 2',
        'icon': Icons.science_outlined,
      },
      {
        'subject': 'Physical Education',
        'teacher': 'Mr. Bhosale',
        'time': '12:15–1:00',
        'room': 'Ground',
        'icon': Icons.sports_outlined,
      },
    ],
    3: [
      {
        'subject': 'English',
        'teacher': 'Ms. Sharma',
        'time': '8:00–8:45',
        'room': 'Room 12',
        'icon': Icons.menu_book_outlined,
      },
      {
        'subject': 'Geography',
        'teacher': 'Mr. Nair',
        'time': '9:00–9:45',
        'room': 'Room 12',
        'icon': Icons.public_outlined,
      },
      {
        'subject': 'Marathi',
        'teacher': 'Mr. Desai',
        'time': '10:00–10:45',
        'room': 'Room 12',
        'icon': Icons.translate_outlined,
      },
      {
        'subject': 'Lunch Break',
        'teacher': '',
        'time': '11:00–11:30',
        'room': '',
        'icon': Icons.restaurant_outlined,
      },
      {
        'subject': 'Mathematics',
        'teacher': 'Ms. Patil',
        'time': '11:30–12:15',
        'room': 'Room 12',
        'icon': Icons.calculate_outlined,
      },
      {
        'subject': 'History',
        'teacher': 'Ms. Joshi',
        'time': '12:15–1:00',
        'room': 'Room 12',
        'icon': Icons.history_edu_outlined,
      },
    ],
    4: [
      {
        'subject': 'Science',
        'teacher': 'Mr. Kulkarni',
        'time': '8:00–8:45',
        'room': 'Lab 2',
        'icon': Icons.science_outlined,
      },
      {
        'subject': 'Art',
        'teacher': 'Ms. Wagh',
        'time': '9:00–9:45',
        'room': 'Art Room',
        'icon': Icons.palette_outlined,
      },
      {
        'subject': 'English',
        'teacher': 'Ms. Sharma',
        'time': '10:00–10:45',
        'room': 'Room 12',
        'icon': Icons.menu_book_outlined,
      },
      {
        'subject': 'Lunch Break',
        'teacher': '',
        'time': '11:00–11:30',
        'room': '',
        'icon': Icons.restaurant_outlined,
      },
      {
        'subject': 'Physical Education',
        'teacher': 'Mr. Bhosale',
        'time': '11:30–12:15',
        'room': 'Ground',
        'icon': Icons.sports_outlined,
      },
      {
        'subject': 'Mathematics',
        'teacher': 'Ms. Patil',
        'time': '12:15–1:00',
        'room': 'Room 12',
        'icon': Icons.calculate_outlined,
      },
    ],
    5: [
      {
        'subject': 'Mathematics',
        'teacher': 'Ms. Patil',
        'time': '8:00–8:45',
        'room': 'Room 12',
        'icon': Icons.calculate_outlined,
      },
      {
        'subject': 'Marathi',
        'teacher': 'Mr. Desai',
        'time': '9:00–9:45',
        'room': 'Room 12',
        'icon': Icons.translate_outlined,
      },
      {
        'subject': 'Science',
        'teacher': 'Mr. Kulkarni',
        'time': '10:00–10:45',
        'room': 'Lab 2',
        'icon': Icons.science_outlined,
      },
    ],
  };

  @override
  void initState() {
    super.initState();
    _loadAdminTimetable();
  }

  Future<void> _loadAdminTimetable() async {
    final profile = await ProfileService.profileForCurrentUser();
    final className = profile?.className ?? _className;
    final periods = await SchoolAdminService.timetableForClass(className);
    if (!mounted) return;

    setState(() {
      _className = className;
      if (periods.isNotEmpty) {
        _timetable
          ..clear()
          ..addAll(_groupPeriods(periods));
      }
    });
  }

  Map<int, List<Map<String, dynamic>>> _groupPeriods(
    List<TimetablePeriod> periods,
  ) {
    final grouped = <int, List<Map<String, dynamic>>>{};
    for (final period in periods) {
      grouped.putIfAbsent(period.dayIndex, () => []).add({
        'subject': period.subject,
        'teacher': period.teacherName,
        'time': period.timeLabel,
        'room': period.room,
        'icon': _iconForSubject(period.subject),
      });
    }
    return grouped;
  }

  IconData _iconForSubject(String subject) {
    final normalized = subject.toLowerCase();
    if (normalized.contains('math')) return Icons.calculate_outlined;
    if (normalized.contains('science')) return Icons.science_outlined;
    if (normalized.contains('history')) return Icons.history_edu_outlined;
    if (normalized.contains('geo')) return Icons.public_outlined;
    if (normalized.contains('physical')) return Icons.sports_outlined;
    if (normalized.contains('marathi')) return Icons.translate_outlined;
    return Icons.menu_book_outlined;
  }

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

  @override
  Widget build(BuildContext context) {
    final periods = _timetable[_selectedDay] ?? [];
    return Scaffold(
      backgroundColor: AppTheme.bgColor,
      body: SafeArea(
        child: Column(
          children: [
            _buildAppBar(),
            _buildDaySelector(),
            Expanded(
              child: periods.isEmpty
                  ? EmptyStateWidget(
                      icon: Icons.schedule_outlined,
                      title: 'No classes today',
                      description: 'Enjoy your free day!',
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
                      itemCount: periods.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (ctx, i) => _buildPeriodCard(periods[i], i),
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
                  'Timetable',
                  style: GoogleFonts.manrope(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textColor,
                  ),
                ),
                Text(
                  '$_className - Week Schedule',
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

  Widget _buildDaySelector() {
    return SizedBox(
      height: 52,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _days.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (ctx, i) {
          final isSelected = _selectedDay == i;
          final isToday = i == DateTime.now().weekday - 1;
          return GestureDetector(
            onTap: () => setState(() => _selectedDay = i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppTheme.accent500
                    : AppTheme.surfaceVariantColor,
                borderRadius: BorderRadius.circular(100),
                border: isToday && !isSelected
                    ? Border.all(color: AppTheme.accent500, width: 1.5)
                    : null,
              ),
              child: Text(
                _days[i],
                style: GoogleFonts.manrope(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: isSelected ? Colors.white : AppTheme.textColor,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildPeriodCard(Map<String, dynamic> period, int index) {
    final isBreak = period['subject'] == 'Lunch Break';
    if (isBreak) {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            const Expanded(child: Divider()),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  const Icon(
                    Icons.restaurant_outlined,
                    size: 14,
                    color: AppTheme.mutedColor,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Lunch Break · ${period['time']}',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      color: AppTheme.mutedColor,
                    ),
                  ),
                ],
              ),
            ),
            const Expanded(child: Divider()),
          ],
        ),
      );
    }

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
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppTheme.accentContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              period['icon'] as IconData,
              color: AppTheme.accent500,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  period['subject'] as String,
                  style: GoogleFonts.manrope(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textColor,
                  ),
                ),
                if ((period['teacher'] as String).isNotEmpty)
                  Text(
                    period['teacher'] as String,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      color: AppTheme.mutedColor,
                    ),
                  ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                period['time'] as String,
                style: GoogleFonts.manrope(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.accent500,
                ),
              ),
              if ((period['room'] as String).isNotEmpty)
                Text(
                  period['room'] as String,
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
