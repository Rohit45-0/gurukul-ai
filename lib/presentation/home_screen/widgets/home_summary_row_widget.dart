
import '../../../core/app_export.dart';

class HomeSummaryRowWidget extends StatelessWidget {
  final int periodsToday;
  final int periodsCompleted;
  final int homeworkPending;
  final VoidCallback onPeriodsTap;
  final VoidCallback onHomeworkTap;
  final bool vertical;

  const HomeSummaryRowWidget({
    super.key,
    required this.periodsToday,
    required this.periodsCompleted,
    required this.homeworkPending,
    required this.onPeriodsTap,
    required this.onHomeworkTap,
    this.vertical = false,
  });

  @override
  Widget build(BuildContext context) {
    final card1 = _SummaryCard(
      icon: Icons.schedule_rounded,
      iconColor: AppTheme.primary700,
      iconBg: AppTheme.primaryContainer,
      label: "Today's Periods",
      value: '$periodsCompleted/$periodsToday',
      subLabel: '${periodsToday - periodsCompleted} remaining',
      onTap: onPeriodsTap,
    );
    final card2 = _SummaryCard(
      icon: Icons.assignment_turned_in_rounded,
      iconColor: AppTheme.accent500,
      iconBg: AppTheme.accentContainer,
      label: 'Homework to Review',
      value: '$homeworkPending',
      subLabel: 'submissions',
      onTap: onHomeworkTap,
    );

    if (vertical) {
      return Column(children: [card1, const SizedBox(height: 12), card2]);
    }

    return Row(
      children: [
        Expanded(child: card1),
        const SizedBox(width: 12),
        Expanded(child: card2),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String label;
  final String value;
  final String subLabel;
  final VoidCallback onTap;

  const _SummaryCard({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.label,
    required this.value,
    required this.subLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        splashColor: AppTheme.primaryContainer.withAlpha(128),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppTheme.surfaceColor,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(15),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: iconColor, size: 20),
              ),
              const SizedBox(height: 10),
              Text(
                value,
                style: GoogleFonts.manrope(
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textColor,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textColor,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                subLabel,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11,
                  color: AppTheme.mutedColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
