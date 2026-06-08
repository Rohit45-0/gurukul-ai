import '../../../core/app_export.dart';
import '../../../services/profile_service.dart';
import '../../../services/school_admin_service.dart';

class StudentTimetableStripWidget extends StatefulWidget {
  const StudentTimetableStripWidget({super.key});

  @override
  State<StudentTimetableStripWidget> createState() =>
      _StudentTimetableStripWidgetState();
}

class _StudentTimetableStripWidgetState
    extends State<StudentTimetableStripWidget> {
  List<Map<String, dynamic>>? _adminPeriods;

  @override
  void initState() {
    super.initState();
    _loadTodayPeriods();
  }

  Future<void> _loadTodayPeriods() async {
    final profile = await ProfileService.profileForCurrentUser();
    final className = profile?.className;
    if (className == null || className.trim().isEmpty) return;

    final periods = await SchoolAdminService.timetableForClass(className);
    if (!mounted || periods.isEmpty) return;

    final today = DateTime.now().weekday - 1;
    setState(() {
      _adminPeriods = periods
          .where((period) => period.dayIndex == today)
          .take(4)
          .map(
            (period) => {
              'subject': period.subject,
              'time': period.startsAt,
              'icon': _iconForSubject(period.subject),
              'current': period.periodNumber == 1,
            },
          )
          .toList(growable: false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final periods = _adminPeriods ?? [
      {
        'subject': 'Maths',
        'time': '8:00',
        'icon': Icons.calculate_outlined,
        'current': true,
      },
      {
        'subject': 'Science',
        'time': '9:00',
        'icon': Icons.science_outlined,
        'current': false,
      },
      {
        'subject': 'Marathi',
        'time': '10:00',
        'icon': Icons.translate_outlined,
        'current': false,
      },
      {
        'subject': 'History',
        'time': '11:00',
        'icon': Icons.history_edu_outlined,
        'current': false,
      },
    ];

    return Container(
      padding: const EdgeInsets.all(16),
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
          Row(
            children: [
              const Icon(
                Icons.schedule_rounded,
                color: AppTheme.accent500,
                size: 18,
              ),
              const SizedBox(width: 8),
              Text(
                'Today\'s Timetable',
                style: GoogleFonts.manrope(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textColor,
                ),
              ),
              const Spacer(),
              Text(
                '${periods.length} periods',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  color: AppTheme.mutedColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 80,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: periods.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (ctx, i) {
                final p = periods[i];
                final isCurrent = p['current'] as bool;
                return Container(
                  width: 80,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: isCurrent
                        ? AppTheme.accent500
                        : AppTheme.surfaceVariantColor,
                    borderRadius: BorderRadius.circular(12),
                    border: isCurrent
                        ? null
                        : Border.all(color: AppTheme.outlineColor),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        p['icon'] as IconData,
                        size: 20,
                        color: isCurrent ? Colors.white : AppTheme.mutedColor,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        p['subject'] as String,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: isCurrent ? Colors.white : AppTheme.textColor,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        p['time'] as String,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 10,
                          color: isCurrent
                              ? Colors.white.withAlpha(200)
                              : AppTheme.mutedColor,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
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
}
