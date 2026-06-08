import '../../../core/app_export.dart';

class StudentAttendanceSummaryWidget extends StatelessWidget {
  final int percentage;

  const StudentAttendanceSummaryWidget({super.key, required this.percentage});

  @override
  Widget build(BuildContext context) {
    final color = percentage >= 85
        ? AppTheme.success
        : percentage >= 75
        ? AppTheme.warning
        : AppTheme.danger;
    final bg = percentage >= 85
        ? AppTheme.successContainer
        : percentage >= 75
        ? AppTheme.warningContainer
        : AppTheme.dangerContainer;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withAlpha(60)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.how_to_reg_outlined, color: color, size: 22),
          const SizedBox(height: 8),
          Text(
            '$percentage%',
            style: GoogleFonts.manrope(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          Text(
            'This month',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: color,
            ),
          ),
          Text(
            'Attendance',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 11,
              color: color.withAlpha(180),
            ),
          ),
        ],
      ),
    );
  }
}
