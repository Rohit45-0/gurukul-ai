
import '../../../core/app_export.dart';

class HomeAttendanceCardWidget extends StatelessWidget {
  final int pendingCount;
  final int totalStudents;
  final VoidCallback onMarkNow;

  const HomeAttendanceCardWidget({
    super.key,
    required this.pendingCount,
    required this.totalStudents,
    required this.onMarkNow,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bool isPending = pendingCount > 0;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onMarkNow,
        borderRadius: BorderRadius.circular(16),
        splashColor: AppTheme.warningContainer,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isPending
                ? AppTheme.warningContainer
                : AppTheme.successContainer,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isPending
                  ? AppTheme.warning.withAlpha(77)
                  : AppTheme.success.withAlpha(77),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: (isPending ? AppTheme.warning : AppTheme.success)
                    .withAlpha(26),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: isPending ? AppTheme.warning : AppTheme.success,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  isPending
                      ? Icons.pending_actions_rounded
                      : Icons.check_circle_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isPending ? 'Attendance Pending' : 'Attendance Complete',
                      style: GoogleFonts.manrope(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: isPending
                            ? AppTheme.onWarningContainer
                            : AppTheme.onSuccessContainer,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isPending
                          ? '$pendingCount students · Std 8 Div A'
                          : 'All $totalStudents students marked',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        color: isPending ? AppTheme.warning : AppTheme.success,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              if (isPending)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.warning,
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: Text(
                    'Mark Now',
                    style: GoogleFonts.manrope(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                )
              else
                const Icon(
                  Icons.check_circle_rounded,
                  color: AppTheme.success,
                  size: 24,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
