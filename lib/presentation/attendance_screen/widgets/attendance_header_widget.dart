
import '../../../core/app_export.dart';

class AttendanceHeaderWidget extends StatelessWidget {
  final String className;
  final String subject;
  final String period;
  final String date;
  final int presentCount;
  final int absentCount;
  final int totalCount;
  final bool isDraft;
  final VoidCallback onSaveDraft;
  final VoidCallback onBack;

  const AttendanceHeaderWidget({
    super.key,
    required this.className,
    required this.subject,
    required this.period,
    required this.date,
    required this.presentCount,
    required this.absentCount,
    required this.totalCount,
    required this.isDraft,
    required this.onSaveDraft,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppTheme.surfaceColor,
      child: Column(
        children: [
          // Top bar
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 16, 0),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(
                    Icons.arrow_back_rounded,
                    color: AppTheme.textColor,
                  ),
                  onPressed: onBack,
                  tooltip: 'Back',
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Mark Attendance',
                        style: GoogleFonts.manrope(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textColor,
                        ),
                      ),
                      Text(
                        '$className · $subject · $period',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          color: AppTheme.mutedColor,
                        ),
                      ),
                    ],
                  ),
                ),
                if (isDraft)
                  TextButton.icon(
                    onPressed: onSaveDraft,
                    icon: const Icon(Icons.save_outlined, size: 16),
                    label: const Text('Save Draft'),
                    style: TextButton.styleFrom(
                      foregroundColor: AppTheme.warning,
                      textStyle: GoogleFonts.manrope(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          // Context strip
          Container(
            margin: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: AppTheme.bgColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.outlineColor, width: 1),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.calendar_today_rounded,
                  size: 14,
                  color: AppTheme.mutedColor,
                ),
                const SizedBox(width: 4),
                Text(
                  date,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.mutedColor,
                  ),
                ),
                const Spacer(),
                _CountPill(
                  count: presentCount,
                  label: 'Present',
                  color: AppTheme.success,
                  bg: AppTheme.successContainer,
                ),
                const SizedBox(width: 8),
                _CountPill(
                  count: absentCount,
                  label: 'Absent',
                  color: AppTheme.danger,
                  bg: AppTheme.dangerContainer,
                ),
                const SizedBox(width: 8),
                _CountPill(
                  count: totalCount,
                  label: 'Total',
                  color: AppTheme.primary700,
                  bg: AppTheme.primaryContainer,
                ),
              ],
            ),
          ),
          const Divider(height: 1),
        ],
      ),
    );
  }
}

class _CountPill extends StatelessWidget {
  final int count;
  final String label;
  final Color color;
  final Color bg;

  const _CountPill({
    required this.count,
    required this.label,
    required this.color,
    required this.bg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(100),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$count',
            style: GoogleFonts.manrope(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: color,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(width: 3),
          Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 10,
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
