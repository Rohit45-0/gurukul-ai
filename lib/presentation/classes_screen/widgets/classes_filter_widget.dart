
import '../../../core/app_export.dart';

class ClassesFilterWidget extends StatelessWidget {
  final String activeFilter;
  final ValueChanged<String> onFilterChanged;
  final int pendingCount;

  const ClassesFilterWidget({
    super.key,
    required this.activeFilter,
    required this.onFilterChanged,
    required this.pendingCount,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppTheme.bgColor,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (pendingCount > 0)
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppTheme.warningContainer,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AppTheme.warning.withAlpha(77),
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.pending_actions_rounded,
                    color: AppTheme.warning,
                    size: 16,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '$pendingCount class${pendingCount > 1 ? 'es' : ''} with attendance pending today',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.onWarningContainer,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => onFilterChanged('today'),
                    child: Text(
                      'View',
                      style: GoogleFonts.manrope(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.warning,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _FilterTab(
                  label: 'All Classes',
                  icon: Icons.grid_view_rounded,
                  isActive: activeFilter == 'all',
                  onTap: () => onFilterChanged('all'),
                ),
                const SizedBox(width: 8),
                _FilterTab(
                  label: "Today's Classes",
                  icon: Icons.today_rounded,
                  isActive: activeFilter == 'today',
                  onTap: () => onFilterChanged('today'),
                ),
                const SizedBox(width: 8),
                _FilterTab(
                  label: 'My Division',
                  icon: Icons.star_rounded,
                  isActive: activeFilter == 'my_division',
                  onTap: () => onFilterChanged('my_division'),
                  accentColor: AppTheme.accent500,
                  accentBg: AppTheme.accentContainer,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterTab extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isActive;
  final VoidCallback onTap;
  final Color? accentColor;
  final Color? accentBg;

  const _FilterTab({
    required this.label,
    required this.icon,
    required this.isActive,
    required this.onTap,
    this.accentColor,
    this.accentBg,
  });

  @override
  Widget build(BuildContext context) {
    final activeColor = accentColor ?? AppTheme.primary700;
    final activeBg = accentBg ?? AppTheme.primaryContainer;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: isActive ? activeBg : AppTheme.surfaceColor,
          borderRadius: BorderRadius.circular(100),
          border: Border.all(
            color: isActive ? activeColor.withAlpha(77) : AppTheme.outlineColor,
            width: 1.5,
          ),
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color: activeColor.withAlpha(26),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 15,
              color: isActive ? activeColor : AppTheme.mutedColor,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                color: isActive ? activeColor : AppTheme.mutedColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
