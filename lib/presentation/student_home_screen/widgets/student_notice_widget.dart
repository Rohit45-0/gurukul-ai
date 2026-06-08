import '../../../core/app_export.dart';
import '../../../services/profile_service.dart';
import '../../../services/school_admin_service.dart';

class StudentNoticeWidget extends StatefulWidget {
  const StudentNoticeWidget({super.key});

  @override
  State<StudentNoticeWidget> createState() => _StudentNoticeWidgetState();
}

class _StudentNoticeWidgetState extends State<StudentNoticeWidget> {
  List<Map<String, dynamic>>? _adminNotices;

  @override
  void initState() {
    super.initState();
    _loadNotices();
  }

  Future<void> _loadNotices() async {
    final profile = await ProfileService.profileForCurrentUser();
    final notices = await SchoolAdminService.recentBroadcasts(
      className: profile?.className,
      limit: 3,
    );
    if (!mounted || notices.isEmpty) return;

    setState(() {
      _adminNotices = notices
          .map(
            (notice) => {
              'title': notice.message,
              'time': _formatTime(notice.createdAt),
              'isNew': true,
            },
          )
          .toList(growable: false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final notices = _adminNotices ?? [
      {
        'title': 'Unit test timetable uploaded',
        'time': 'Today, 9:00 AM',
        'isNew': true,
      },
      {
        'title': 'Annual sports day on 20 April',
        'time': 'Yesterday',
        'isNew': false,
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
                Icons.campaign_rounded,
                color: AppTheme.primary700,
                size: 18,
              ),
              const SizedBox(width: 8),
              Text(
                'Notices',
                style: GoogleFonts.manrope(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...notices.map(
            (n) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: n['isNew'] as bool
                          ? AppTheme.accent500
                          : AppTheme.outlineColor,
                      borderRadius: BorderRadius.circular(100),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          n['title'] as String,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13,
                            fontWeight: n['isNew'] as bool
                                ? FontWeight.w600
                                : FontWeight.w400,
                            color: AppTheme.textColor,
                          ),
                        ),
                        Text(
                          n['time'] as String,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11,
                            color: AppTheme.mutedColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (n['isNew'] as bool)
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
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.accent500,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(DateTime? value) {
    if (value == null) return 'Recently';
    final local = value.toLocal();
    final now = DateTime.now();
    if (local.year == now.year &&
        local.month == now.month &&
        local.day == now.day) {
      return 'Today';
    }
    return '${local.day}/${local.month}/${local.year}';
  }
}
