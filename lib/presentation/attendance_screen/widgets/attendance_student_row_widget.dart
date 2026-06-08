
import '../../../core/app_export.dart';
import '../attendance_screen.dart';

class AttendanceStudentRowWidget extends StatelessWidget {
  final AttendanceStudent student;
  final VoidCallback onToggle;
  final bool isCard;

  const AttendanceStudentRowWidget({
    super.key,
    required this.student,
    required this.onToggle,
    this.isCard = false,
  });

  @override
  Widget build(BuildContext context) {
    final isPresent = student.status == 'present';
    final hasAbsenceHistory = student.consecutiveAbsent > 0;

    if (isCard) {
      return _buildCardLayout(context, isPresent, hasAbsenceHistory);
    }
    return _buildRowLayout(context, isPresent, hasAbsenceHistory);
  }

  Widget _buildRowLayout(
    BuildContext context,
    bool isPresent,
    bool hasAbsenceHistory,
  ) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onToggle,
        splashColor: isPresent
            ? AppTheme.dangerContainer
            : AppTheme.successContainer,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          color: !isPresent
              ? AppTheme.dangerContainer.withAlpha(77)
              : Colors.transparent,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              // Left accent bar for absent
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 3,
                height: 48,
                decoration: BoxDecoration(
                  color: isPresent ? Colors.transparent : AppTheme.danger,
                  borderRadius: BorderRadius.circular(100),
                ),
              ),
              const SizedBox(width: 10),
              // Avatar
              Stack(
                children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: AppTheme.primaryContainer,
                    child: ClipOval(
                      child: CustomImageWidget(
                        imageUrl: student.avatarUrl,
                        width: 44,
                        height: 44,
                        fit: BoxFit.cover,
                        semanticLabel: student.semanticLabel,
                      ),
                    ),
                  ),
                  if (hasAbsenceHistory && isPresent)
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Container(
                        width: 14,
                        height: 14,
                        decoration: BoxDecoration(
                          color: AppTheme.warning,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppTheme.surfaceColor,
                            width: 1.5,
                          ),
                        ),
                        child: const Icon(
                          Icons.warning_rounded,
                          color: Colors.white,
                          size: 8,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 12),
              // Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          student.name,
                          style: GoogleFonts.manrope(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textColor,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.surfaceVariantColor,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            'Roll ${student.rollNo}',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 10,
                              color: AppTheme.mutedColor,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    if (hasAbsenceHistory)
                      Text(
                        student.consecutiveAbsent >= 3
                            ? '⚠ Absent ${student.consecutiveAbsent} days · Last: ${student.lastAbsent}'
                            : 'Absent ${student.consecutiveAbsent}d · Last: ${student.lastAbsent}',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          color: student.consecutiveAbsent >= 3
                              ? AppTheme.danger
                              : AppTheme.warning,
                          fontWeight: FontWeight.w500,
                        ),
                      )
                    else
                      Text(
                        'No recent absences',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          color: AppTheme.mutedColor,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              // Toggle
              _AttendanceToggle(isPresent: isPresent, onToggle: onToggle),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCardLayout(
    BuildContext context,
    bool isPresent,
    bool hasAbsenceHistory,
  ) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onToggle,
        borderRadius: BorderRadius.circular(12),
        splashColor: isPresent
            ? AppTheme.dangerContainer
            : AppTheme.successContainer,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: !isPresent
                ? AppTheme.dangerContainer.withAlpha(102)
                : AppTheme.surfaceColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isPresent
                  ? AppTheme.outlineColor
                  : AppTheme.danger.withAlpha(77),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(10),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: AppTheme.primaryContainer,
                child: ClipOval(
                  child: CustomImageWidget(
                    imageUrl: student.avatarUrl,
                    width: 36,
                    height: 36,
                    fit: BoxFit.cover,
                    semanticLabel: student.semanticLabel,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      student.name,
                      style: GoogleFonts.manrope(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textColor,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      'Roll ${student.rollNo}',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 10,
                        color: AppTheme.mutedColor,
                      ),
                    ),
                  ],
                ),
              ),
              _AttendanceToggle(isPresent: isPresent, onToggle: onToggle),
            ],
          ),
        ),
      ),
    );
  }
}

class _AttendanceToggle extends StatelessWidget {
  final bool isPresent;
  final VoidCallback onToggle;

  const _AttendanceToggle({required this.isPresent, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: isPresent ? 'Mark as absent' : 'Mark as present',
      button: true,
      child: GestureDetector(
        onTap: onToggle,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          width: 72,
          height: 36,
          decoration: BoxDecoration(
            color: isPresent
                ? AppTheme.successContainer
                : AppTheme.dangerContainer,
            borderRadius: BorderRadius.circular(100),
            border: Border.all(
              color: isPresent
                  ? AppTheme.success.withAlpha(102)
                  : AppTheme.danger.withAlpha(102),
              width: 1.5,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                isPresent ? Icons.check_rounded : Icons.close_rounded,
                color: isPresent ? AppTheme.success : AppTheme.danger,
                size: 16,
              ),
              const SizedBox(width: 4),
              Text(
                isPresent ? 'P' : 'A',
                style: GoogleFonts.manrope(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: isPresent ? AppTheme.success : AppTheme.danger,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
