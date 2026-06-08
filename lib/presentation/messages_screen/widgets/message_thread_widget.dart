import '../../../core/app_export.dart';
import '../messages_screen.dart';

class MessageThreadWidget extends StatelessWidget {
  final MessageItem message;
  final VoidCallback onTap;

  const MessageThreadWidget({
    super.key,
    required this.message,
    required this.onTap,
  });

  Color _tagColor(String tag) {
    switch (tag) {
      case 'admin':
        return AppTheme.primary700;
      case 'parent':
        return AppTheme.accent500;
      case 'notice':
        return AppTheme.warning;
      default:
        return AppTheme.mutedColor;
    }
  }

  Color _tagBg(String tag) {
    switch (tag) {
      case 'admin':
        return AppTheme.primaryContainer;
      case 'parent':
        return AppTheme.accentContainer;
      case 'notice':
        return AppTheme.warningContainer;
      default:
        return AppTheme.surfaceVariantColor;
    }
  }

  IconData _typeIcon(String type) {
    switch (type) {
      case 'group':
        return Icons.group_rounded;
      case 'broadcast':
        return Icons.campaign_rounded;
      default:
        return Icons.person_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: message.unread
              ? AppTheme.primaryContainer.withAlpha(60)
              : AppTheme.surfaceColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: message.unread
                ? AppTheme.primary700.withAlpha(40)
                : Colors.transparent,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(12),
              blurRadius: 6,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Row(
          children: [
            // Avatar
            Stack(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryContainer,
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: message.avatarUrl.isNotEmpty
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(100),
                          child: CachedNetworkImage(
                            imageUrl: message.avatarUrl,
                            fit: BoxFit.cover,
                            placeholder: (_, __) => const SizedBox(),
                            errorWidget: (_, __, ___) => Icon(
                              _typeIcon(message.type),
                              color: AppTheme.primary700,
                              size: 22,
                            ),
                          ),
                        )
                      : Icon(
                          _typeIcon(message.type),
                          color: AppTheme.primary700,
                          size: 22,
                        ),
                ),
                if (message.unread)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: AppTheme.accent500,
                        borderRadius: BorderRadius.circular(100),
                        border: Border.all(
                          color: AppTheme.surfaceColor,
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 12),
            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          message.senderName,
                          style: GoogleFonts.manrope(
                            fontSize: 14,
                            fontWeight: message.unread
                                ? FontWeight.w700
                                : FontWeight.w600,
                            color: AppTheme.textColor,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        message.time,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          color: AppTheme.mutedColor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: _tagBg(message.tag),
                          borderRadius: BorderRadius.circular(100),
                        ),
                        child: Text(
                          message.senderRole,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: _tagColor(message.tag),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    message.preview,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      color: message.unread
                          ? AppTheme.textColor
                          : AppTheme.mutedColor,
                      fontWeight: message.unread
                          ? FontWeight.w500
                          : FontWeight.w400,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
