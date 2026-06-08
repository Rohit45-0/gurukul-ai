import '../../../core/app_export.dart';

class StudentHomeworkCardWidget extends StatelessWidget {
  final int dueCount;
  final VoidCallback onTap;

  const StudentHomeworkCardWidget({
    super.key,
    required this.dueCount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: dueCount > 0
              ? AppTheme.warningContainer
              : AppTheme.successContainer,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: dueCount > 0
                ? AppTheme.warning.withAlpha(60)
                : AppTheme.success.withAlpha(60),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.assignment_outlined,
              color: dueCount > 0 ? AppTheme.warning : AppTheme.success,
              size: 22,
            ),
            const SizedBox(height: 8),
            Text(
              '$dueCount',
              style: GoogleFonts.manrope(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: dueCount > 0
                    ? AppTheme.onWarningContainer
                    : AppTheme.onSuccessContainer,
              ),
            ),
            Text(
              dueCount > 0 ? 'Due today' : 'All done!',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: dueCount > 0
                    ? AppTheme.onWarningContainer
                    : AppTheme.onSuccessContainer,
              ),
            ),
            Text(
              'Homework',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11,
                color: dueCount > 0 ? AppTheme.warning : AppTheme.success,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
