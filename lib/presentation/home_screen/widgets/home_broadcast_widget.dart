
import '../../../core/app_export.dart';

class HomeBroadcastWidget extends StatelessWidget {
  final VoidCallback onSendNotice;

  const HomeBroadcastWidget({super.key, required this.onSendNotice});

  @override
  Widget build(BuildContext context) {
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
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppTheme.accentContainer,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.campaign_rounded,
                  color: AppTheme.accent500,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'Broadcast Shortcut',
                style: GoogleFonts.manrope(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _BroadcastChip(
                  label: 'Class Notice',
                  icon: Icons.class_rounded,
                  color: AppTheme.primary700,
                  bg: AppTheme.primaryContainer,
                  onTap: onSendNotice,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _BroadcastChip(
                  label: 'Homework Alert',
                  icon: Icons.assignment_rounded,
                  color: AppTheme.accent500,
                  bg: AppTheme.accentContainer,
                  onTap: onSendNotice,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _BroadcastChip(
                  label: 'Parent SMS',
                  icon: Icons.sms_rounded,
                  color: AppTheme.warning,
                  bg: AppTheme.warningContainer,
                  onTap: onSendNotice,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BroadcastChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final Color bg;
  final VoidCallback onTap;

  const _BroadcastChip({
    required this.label,
    required this.icon,
    required this.color,
    required this.bg,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      splashColor: bg,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: bg.withAlpha(153),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withAlpha(51), width: 1),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 4),
            Text(
              label,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: color,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
            ),
          ],
        ),
      ),
    );
  }
}
