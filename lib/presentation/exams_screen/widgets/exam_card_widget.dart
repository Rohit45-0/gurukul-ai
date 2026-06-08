import '../../../core/app_export.dart';
import '../exams_screen.dart';

class ExamCardWidget extends StatelessWidget {
  final ExamItem exam;
  final VoidCallback onEnterMarks;

  const ExamCardWidget({
    super.key,
    required this.exam,
    required this.onEnterMarks,
  });

  Color _statusColor(String status) {
    switch (status) {
      case 'pending':
        return AppTheme.warning;
      case 'in_progress':
        return AppTheme.accent500;
      case 'submitted':
        return AppTheme.success;
      case 'approved':
        return AppTheme.primary700;
      case 'upcoming':
        return AppTheme.mutedColor;
      default:
        return AppTheme.mutedColor;
    }
  }

  Color _statusBg(String status) {
    switch (status) {
      case 'pending':
        return AppTheme.warningContainer;
      case 'in_progress':
        return AppTheme.accentContainer;
      case 'submitted':
        return AppTheme.successContainer;
      case 'approved':
        return AppTheme.primaryContainer;
      case 'upcoming':
        return AppTheme.surfaceVariantColor;
      default:
        return AppTheme.surfaceVariantColor;
    }
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'pending':
        return 'Marks Pending';
      case 'in_progress':
        return 'In Progress';
      case 'submitted':
        return 'Submitted';
      case 'approved':
        return 'Approved';
      case 'upcoming':
        return 'Upcoming';
      default:
        return status;
    }
  }

  IconData _subjectIcon(String subject) {
    switch (subject.toLowerCase()) {
      case 'mathematics':
        return Icons.calculate_outlined;
      case 'science':
        return Icons.science_outlined;
      case 'english':
        return Icons.menu_book_outlined;
      case 'marathi':
        return Icons.translate_outlined;
      case 'history':
        return Icons.history_edu_outlined;
      default:
        return Icons.assignment_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final progress = exam.totalStudents > 0
        ? exam.submittedCount / exam.totalStudents
        : 0.0;
    final canEnter = exam.status == 'pending' || exam.status == 'in_progress';

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(18),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryContainer,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    _subjectIcon(exam.subject),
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
                        exam.title,
                        style: GoogleFonts.manrope(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textColor,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${exam.className} · ${exam.date}',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          color: AppTheme.mutedColor,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: _statusBg(exam.status),
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: Text(
                    _statusLabel(exam.status),
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: _statusColor(exam.status),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                _infoChip(Icons.star_outline_rounded, 'Max: ${exam.maxMarks}'),
                const SizedBox(width: 8),
                _infoChip(
                  Icons.people_outline_rounded,
                  '${exam.submittedCount}/${exam.totalStudents} entered',
                ),
              ],
            ),
            if (exam.status == 'in_progress' ||
                exam.status == 'submitted' ||
                exam.status == 'approved') ...[
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(100),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 6,
                  backgroundColor: AppTheme.surfaceVariantColor,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    exam.status == 'approved'
                        ? AppTheme.primary700
                        : AppTheme.accent500,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${(progress * 100).toInt()}% marks entered',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11,
                  color: AppTheme.mutedColor,
                ),
              ),
            ],
            if (canEnter) ...[
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: onEnterMarks,
                  icon: const Icon(Icons.edit_rounded, size: 16),
                  label: Text(
                    exam.status == 'pending' ? 'Enter Marks' : 'Continue Entry',
                    style: GoogleFonts.manrope(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppTheme.primary700,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _infoChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppTheme.surfaceVariantColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: AppTheme.mutedColor),
          const SizedBox(width: 4),
          Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 11,
              color: AppTheme.mutedColor,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
