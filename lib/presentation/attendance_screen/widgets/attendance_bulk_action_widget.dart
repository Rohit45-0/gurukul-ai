
import '../../../core/app_export.dart';

class AttendanceBulkActionWidget extends StatelessWidget {
  final int totalCount;
  final int presentCount;
  final VoidCallback onMarkAllPresent;

  const AttendanceBulkActionWidget({
    super.key,
    required this.totalCount,
    required this.presentCount,
    required this.onMarkAllPresent,
  });

  @override
  Widget build(BuildContext context) {
    final allPresent = presentCount == totalCount;

    return Container(
      color: AppTheme.surfaceColor,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '$totalCount students · ${totalCount - presentCount} absent',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppTheme.mutedColor,
              ),
            ),
          ),
          if (!allPresent)
            InkWell(
              onTap: onMarkAllPresent,
              borderRadius: BorderRadius.circular(100),
              splashColor: AppTheme.successContainer,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.successContainer,
                  borderRadius: BorderRadius.circular(100),
                  border: Border.all(
                    color: AppTheme.success.withAlpha(77),
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.done_all_rounded,
                      color: AppTheme.success,
                      size: 16,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Mark All Present',
                      style: GoogleFonts.manrope(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.success,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppTheme.successContainer,
                borderRadius: BorderRadius.circular(100),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.check_circle_rounded,
                    color: AppTheme.success,
                    size: 14,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'All present',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.success,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
