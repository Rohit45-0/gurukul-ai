
import '../../../core/app_export.dart';

class AttendanceFilterWidget extends StatelessWidget {
  final TextEditingController searchController;
  final String filterStatus;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<String> onFilterChanged;

  const AttendanceFilterWidget({
    super.key,
    required this.searchController,
    required this.filterStatus,
    required this.onSearchChanged,
    required this.onFilterChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppTheme.surfaceColor,
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      child: Column(
        children: [
          // Search field
          TextField(
            controller: searchController,
            onChanged: onSearchChanged,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 14,
              color: AppTheme.textColor,
            ),
            decoration: InputDecoration(
              hintText: 'Search by name or roll number…',
              prefixIcon: const Icon(
                Icons.search_rounded,
                color: AppTheme.mutedColor,
                size: 20,
              ),
              suffixIcon: searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(
                        Icons.clear_rounded,
                        color: AppTheme.mutedColor,
                        size: 18,
                      ),
                      onPressed: () {
                        searchController.clear();
                        onSearchChanged('');
                      },
                    )
                  : null,
              filled: true,
              fillColor: AppTheme.bgColor,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
            ),
          ),
          const SizedBox(height: 8),
          // Filter chips
          Row(
            children: [
              _FilterChip(
                label: 'All',
                isSelected: filterStatus == 'all',
                onTap: () => onFilterChanged('all'),
                color: AppTheme.primary700,
                bg: AppTheme.primaryContainer,
              ),
              const SizedBox(width: 8),
              _FilterChip(
                label: 'Present',
                isSelected: filterStatus == 'present',
                onTap: () => onFilterChanged('present'),
                color: AppTheme.success,
                bg: AppTheme.successContainer,
              ),
              const SizedBox(width: 8),
              _FilterChip(
                label: 'Absent',
                isSelected: filterStatus == 'absent',
                onTap: () => onFilterChanged('absent'),
                color: AppTheme.danger,
                bg: AppTheme.dangerContainer,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final Color color;
  final Color bg;

  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
    required this.color,
    required this.bg,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? bg : AppTheme.surfaceVariantColor,
          borderRadius: BorderRadius.circular(100),
          border: Border.all(
            color: isSelected ? color.withAlpha(102) : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? color : AppTheme.mutedColor,
          ),
        ),
      ),
    );
  }
}