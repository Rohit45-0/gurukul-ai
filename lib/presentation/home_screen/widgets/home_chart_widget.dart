import 'package:fl_chart/fl_chart.dart';

import '../../../core/app_export.dart';

class HomeChartWidget extends StatefulWidget {
  const HomeChartWidget({super.key});

  @override
  State<HomeChartWidget> createState() => _HomeChartWidgetState();
}

class _HomeChartWidgetState extends State<HomeChartWidget> {
  // TODO: Replace with Riverpod/Bloc for production
  int _touchedIndex = -1;

  // Mock weekly attendance data per class for the current week
  // Format: [day, Std8A, Std9B, Std10C]
  final List<Map<String, dynamic>> _weekData = [
    {'day': 'Mon', 'std8a': 94.0, 'std9b': 88.0, 'std10c': 91.0},
    {'day': 'Tue', 'std8a': 97.0, 'std9b': 92.0, 'std10c': 89.0},
    {'day': 'Wed', 'std8a': 90.0, 'std9b': 85.0, 'std10c': 93.0},
    {'day': 'Thu', 'std8a': 93.0, 'std9b': 90.0, 'std10c': 87.0},
    {'day': 'Fri', 'std8a': 96.0, 'std9b': 94.0, 'std10c': 92.0},
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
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
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Weekly Attendance',
                      style: GoogleFonts.manrope(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textColor,
                      ),
                    ),
                    Text(
                      'This week · All your classes',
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
                  color: AppTheme.successContainer,
                  borderRadius: BorderRadius.circular(100),
                ),
                child: Text(
                  'Avg 92%',
                  style: GoogleFonts.manrope(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.success,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // Legend
          Row(
            children: [
              _LegendDot(color: AppTheme.primary700, label: 'Std 8A'),
              const SizedBox(width: 12),
              _LegendDot(color: AppTheme.accent500, label: 'Std 9B'),
              const SizedBox(width: 12),
              _LegendDot(color: AppTheme.warning, label: 'Std 10C'),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 180,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: 100,
                minY: 70,
                barTouchData: BarTouchData(
                  touchCallback: (event, response) {
                    // TODO: Replace with Riverpod/Bloc for production
                    setState(() {
                      if (response?.spot != null &&
                          event is! FlTapUpEvent &&
                          event is! FlPanEndEvent) {
                        _touchedIndex = response!.spot!.touchedBarGroupIndex;
                      } else {
                        _touchedIndex = -1;
                      }
                    });
                  },
                  touchTooltipData: BarTouchTooltipData(
                    tooltipBgColor: theme.colorScheme.inverseSurface,
                    tooltipRoundedRadius: 8,
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      final day = _weekData[groupIndex]['day'];
                      final keys = ['std8a', 'std9b', 'std10c'];
                      final labels = ['Std 8A', 'Std 9B', 'Std 10C'];
                      return BarTooltipItem(
                        '$day · ${labels[rodIndex]}\n${rod.toY.toStringAsFixed(0)}%',
                        GoogleFonts.plusJakartaSans(
                          color: theme.colorScheme.onInverseSurface,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      );
                    },
                  ),
                ),
                titlesData: FlTitlesData(
                  show: true,
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 36,
                      interval: 10,
                      getTitlesWidget: (value, meta) => Text(
                        '${value.toInt()}%',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 10,
                          color: AppTheme.mutedColor,
                        ),
                      ),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        final idx = value.toInt();
                        if (idx >= 0 && idx < _weekData.length) {
                          return Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              _weekData[idx]['day'] as String,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: AppTheme.mutedColor,
                              ),
                            ),
                          );
                        }
                        return const SizedBox.shrink();
                      },
                    ),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                ),
                gridData: FlGridData(
                  drawVerticalLine: false,
                  horizontalInterval: 10,
                  getDrawingHorizontalLine: (_) => FlLine(
                    color: AppTheme.outlineColor.withAlpha(128),
                    strokeWidth: 1,
                    dashArray: [4, 4],
                  ),
                ),
                borderData: FlBorderData(show: false),
                barGroups: _weekData.asMap().entries.map((entry) {
                  final i = entry.key;
                  final d = entry.value;
                  final isTouched = i == _touchedIndex;
                  return BarChartGroupData(
                    x: i,
                    barRods: [
                      BarChartRodData(
                        toY: (d['std8a'] as double),
                        color: isTouched
                            ? AppTheme.primary700
                            : AppTheme.primary700.withAlpha(217),
                        width: 6,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(4),
                        ),
                      ),
                      BarChartRodData(
                        toY: (d['std9b'] as double),
                        color: isTouched
                            ? AppTheme.accent500
                            : AppTheme.accent500.withAlpha(217),
                        width: 6,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(4),
                        ),
                      ),
                      BarChartRodData(
                        toY: (d['std10c'] as double),
                        color: isTouched
                            ? AppTheme.warning
                            : AppTheme.warning.withAlpha(217),
                        width: 6,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(4),
                        ),
                      ),
                    ],
                    barsSpace: 3,
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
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
    );
  }
}