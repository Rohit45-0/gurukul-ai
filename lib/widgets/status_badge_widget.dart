
import '../core/app_export.dart';

class StatusBadgeWidget extends StatelessWidget {
  final String label;
  final Color? color;
  final Color? backgroundColor;
  final double fontSize;
  final EdgeInsets? padding;

  const StatusBadgeWidget({
    super.key,
    required this.label,
    this.color,
    this.backgroundColor,
    this.fontSize = 11,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final resolvedBg = backgroundColor ?? AppTheme.statusContainerColor(label);
    final resolvedColor = color ?? AppTheme.statusColor(label);

    return Semantics(
      label: 'Status: $label',
      child: Container(
        padding:
            padding ?? const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: resolvedBg,
          borderRadius: BorderRadius.circular(100),
        ),
        child: Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: fontSize,
            fontWeight: FontWeight.w600,
            color: resolvedColor,
            letterSpacing: 0.2,
          ),
        ),
      ),
    );
  }
}
