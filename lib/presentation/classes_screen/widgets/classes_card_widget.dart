import 'package:fl_chart/fl_chart.dart';

import '../../../core/app_export.dart';
import '../classes_screen.dart';

class ClassesCardWidget extends StatelessWidget {
  final ClassItem classItem;
  final VoidCallback onAttendanceTap;
  final VoidCallback onHomeworkTap;

  const ClassesCardWidget({
    super.key,
    required this.classItem,
    required this.onAttendanceTap,
    required this.onHomeworkTap,
  });

  Color get _attendanceStatusColor {
    switch (classItem.attendanceStatus) {
      case 'marked':
        return AppTheme.success;
      case 'pending':
        return AppTheme.warning;
      case 'no_period':
        return AppTheme.mutedColor;
      default:
        return AppTheme.mutedColor;
    }
  }

  Color get _attendanceStatusBg {
    switch (classItem.attendanceStatus) {
      case 'marked':
        return AppTheme.successContainer;
      case 'pending':
        return AppTheme.warningContainer;
      case 'no_period':
        return AppTheme.surfaceVariantColor;
      default:
        return AppTheme.surfaceVariantColor;
    }
  }

  String get _attendanceStatusLabel {
    switch (classItem.attendanceStatus) {
      case 'marked':
        return 'Attendance Marked';
      case 'pending':
        return 'Attendance Pending';
      case 'no_period':
        return 'No Period Today';
      default:
        return 'Unknown';
    }
  }

  IconData get _attendanceStatusIcon {
    switch (classItem.attendanceStatus) {
      case 'marked':
        return Icons.check_circle_rounded;
      case 'pending':
        return Icons.pending_actions_rounded;
      case 'no_period':
        return Icons.event_busy_rounded;
      default:
        return Icons.help_outline_rounded;
    }
  }

  double get _avgAttendance {
    if (classItem.weeklyAttendance.isEmpty) return 0;
    return classItem.weeklyAttendance.reduce((a, b) => a + b) /
        classItem.weeklyAttendance.length;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isPending = classItem.attendanceStatus == 'pending';

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isPending
              ? AppTheme.warning.withAlpha(64)
              : AppTheme.outlineColor.withAlpha(128),
          width: isPending ? 1.5 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: isPending
                ? AppTheme.warning.withAlpha(20)
                : Colors.black.withAlpha(13),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          _buildCardHeader(context),
          // Divider
          const Divider(height: 1),
          // Period info + attendance status
          _buildPeriodAndStatus(context),
          // Mini attendance chart
          _buildMiniChart(context),
          // Divider
          const Divider(height: 1),
          // Action buttons
          _buildActionRow(context),
        ],
      ),
    );
  }

  Widget _buildCardHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Class icon container
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppTheme.primary700, AppTheme.primary500],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                classItem.standard.replaceAll('Std ', ''),
                style: GoogleFonts.manrope(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      '${classItem.standard} ${classItem.division}',
                      style: GoogleFonts.manrope(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textColor,
                      ),
                    ),
                    const SizedBox(width: 6),
                    if (classItem.isMyDivision)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.accentContainer,
                          borderRadius: BorderRadius.circular(100),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.star_rounded,
                              color: AppTheme.accent500,
                              size: 10,
                            ),
                            const SizedBox(width: 2),
                            Text(
                              'My Division',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 9,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.accent500,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  classItem.subject,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.mutedColor,
                  ),
                ),
              ],
            ),
          ),
          // Role badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: classItem.role == 'Class Teacher'
                  ? AppTheme.primaryContainer
                  : AppTheme.surfaceVariantColor,
              borderRadius: BorderRadius.circular(100),
            ),
            child: Text(
              classItem.role == 'Class Teacher' ? 'Class T.' : 'Subject T.',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: classItem.role == 'Class Teacher'
                    ? AppTheme.primary700
                    : AppTheme.mutedColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPeriodAndStatus(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          // Period time
          Expanded(
            child: Row(
              children: [
                const Icon(
                  Icons.schedule_rounded,
                  size: 14,
                  color: AppTheme.mutedColor,
                ),
                const SizedBox(width: 4),
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        classItem.periodNumber,
                        style: GoogleFonts.manrope(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textColor,
                        ),
                      ),
                      Text(
                        classItem.periodTime,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          color: AppTheme.mutedColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Attendance status
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: _attendanceStatusBg,
              borderRadius: BorderRadius.circular(100),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  _attendanceStatusIcon,
                  color: _attendanceStatusColor,
                  size: 12,
                ),
                const SizedBox(width: 4),
                Text(
                  _attendanceStatusLabel,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: _attendanceStatusColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMiniChart(BuildContext context) {
    final days = ['M', 'T', 'W', 'T', 'F'];
    final data = classItem.weeklyAttendance;
    final avg = _avgAttendance;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                '5-day attendance',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11,
                  color: AppTheme.mutedColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Spacer(),
              Text(
                'Avg ${avg.toStringAsFixed(0)}%',
                style: GoogleFonts.manrope(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: avg >= 90
                      ? AppTheme.success
                      : avg >= 80
                      ? AppTheme.warning
                      : AppTheme.danger,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: 56,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: 100,
                minY: 70,
                barTouchData: BarTouchData(enabled: false),
                titlesData: FlTitlesData(
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, _) {
                        final idx = value.toInt();
                        if (idx >= 0 && idx < days.length) {
                          return Text(
                            days[idx],
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 9,
                              color: AppTheme.mutedColor,
                            ),
                          );
                        }
                        return const SizedBox.shrink();
                      },
                    ),
                  ),
                  leftTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                ),
                gridData: const FlGridData(show: false),
                borderData: FlBorderData(show: false),
                barGroups: data.asMap().entries.map((entry) {
                  final val = entry.value;
                  final barColor = val >= 90
                      ? AppTheme.success
                      : val >= 80
                      ? AppTheme.warning
                      : AppTheme.danger;
                  return BarChartGroupData(
                    x: entry.key,
                    barRods: [
                      BarChartRodData(
                        toY: val,
                        color: barColor.withAlpha(191),
                        width: 10,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(3),
                        ),
                        backDrawRodData: BackgroundBarChartRodData(
                          show: true,
                          toY: 100,
                          color: AppTheme.surfaceVariantColor,
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ),
          // Student count
          const SizedBox(height: 4),
          Row(
            children: [
              const Icon(
                Icons.people_outline_rounded,
                size: 12,
                color: AppTheme.mutedColor,
              ),
              const SizedBox(width: 4),
              Text(
                '${classItem.totalStudents} students',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11,
                  color: AppTheme.mutedColor,
                ),
              ),
              if (classItem.homeworkPending > 0) ...[
                const SizedBox(width: 12),
                const Icon(
                  Icons.assignment_outlined,
                  size: 12,
                  color: AppTheme.accent500,
                ),
                const SizedBox(width: 4),
                Text(
                  '${classItem.homeworkPending} homework pending',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    color: AppTheme.accent500,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionRow(BuildContext context) {
    final isPending = classItem.attendanceStatus == 'pending';

    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Expanded(
            child: _ActionButton(
              label: isPending ? 'Mark Attendance' : 'View Attendance',
              icon: isPending
                  ? Icons.how_to_reg_rounded
                  : Icons.check_circle_outline_rounded,
              color: isPending ? AppTheme.warning : AppTheme.primary700,
              bg: isPending
                  ? AppTheme.warningContainer
                  : AppTheme.primaryContainer,
              onTap: onAttendanceTap,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _ActionButton(
              label: classItem.homeworkPending > 0
                  ? 'Review (${classItem.homeworkPending})'
                  : 'Homework',
              icon: classItem.homeworkPending > 0
                  ? Icons.assignment_late_rounded
                  : Icons.assignment_outlined,
              color: classItem.homeworkPending > 0
                  ? AppTheme.accent500
                  : AppTheme.mutedColor,
              bg: classItem.homeworkPending > 0
                  ? AppTheme.accentContainer
                  : AppTheme.surfaceVariantColor,
              onTap: onHomeworkTap,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final Color bg;
  final VoidCallback onTap;

  const _ActionButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.bg,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        splashColor: bg,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: color.withAlpha(64), width: 1),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 15),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  style: GoogleFonts.manrope(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
