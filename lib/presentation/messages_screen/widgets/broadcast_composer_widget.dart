import 'package:fluttertoast/fluttertoast.dart';

import '../../../core/app_export.dart';
import '../../../services/profile_service.dart';
import '../../../services/school_admin_service.dart';

class BroadcastComposerWidget extends StatefulWidget {
  const BroadcastComposerWidget({super.key});

  @override
  State<BroadcastComposerWidget> createState() =>
      _BroadcastComposerWidgetState();
}

class _BroadcastComposerWidgetState extends State<BroadcastComposerWidget> {
  final _messageController = TextEditingController();
  AppUserProfile? _profile;
  List<String> _targets = [];
  String? _selectedTarget;
  String _selectedSubject = 'General';
  bool _isLoadingTargets = true;
  bool _isSending = false;

  final _subjects = SchoolAdminService.subjects;

  @override
  void initState() {
    super.initState();
    _loadTargets();
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _loadTargets() async {
    final profile = await ProfileService.profileForCurrentUser();
    final targets = profile == null
        ? <String>[]
        : await SchoolAdminService.teacherClassrooms(profile);
    if (!mounted) return;
    setState(() {
      _profile = profile;
      _targets = targets;
      _selectedTarget = targets.isEmpty ? null : targets.first;
      _isLoadingTargets = false;
    });
  }

  Future<void> _sendBroadcast() async {
    final msg = _messageController.text.trim();
    if (msg.isEmpty) {
      Fluttertoast.showToast(
        msg: 'Please enter a message',
        backgroundColor: AppTheme.warning,
      );
      return;
    }

    final profile = _profile;
    final target = _selectedTarget;
    if (profile == null || target == null) {
      Fluttertoast.showToast(
        msg: 'No classroom assigned for broadcasts yet',
        backgroundColor: AppTheme.warning,
      );
      return;
    }

    setState(() => _isSending = true);
    try {
      await SchoolAdminService.postTeacherBroadcast(
        teacher: profile,
        message: msg,
        targetClass: target,
        subject: _selectedSubject,
      );

      if (mounted) {
        Navigator.pop(context);
        Fluttertoast.showToast(
          msg: 'Broadcast sent to students!',
          backgroundColor: AppTheme.success,
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSending = false);
        Fluttertoast.showToast(
          msg: 'Failed to send broadcast. Please try again.',
          backgroundColor: AppTheme.danger,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppTheme.outlineColor,
                    borderRadius: BorderRadius.circular(100),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryContainer,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.campaign_rounded,
                      color: AppTheme.primary700,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'Send Broadcast',
                    style: GoogleFonts.manrope(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textColor,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // Target class
              Text(
                'Send to',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.mutedColor,
                ),
              ),
              const SizedBox(height: 6),
              if (_isLoadingTargets)
                const SizedBox(
                  height: 36,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                )
              else if (_targets.isEmpty)
                Text(
                  'No classroom assigned yet.',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    color: AppTheme.mutedColor,
                  ),
                )
              else
                SizedBox(
                  height: 36,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _targets.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 6),
                    itemBuilder: (ctx, i) {
                      final t = _targets[i];
                      final sel = t == _selectedTarget;
                      return GestureDetector(
                        onTap: () => setState(() => _selectedTarget = t),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: sel
                                ? AppTheme.primary700
                                : AppTheme.surfaceVariantColor,
                            borderRadius: BorderRadius.circular(100),
                          ),
                          child: Text(
                            t,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: sel ? Colors.white : AppTheme.textColor,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              const SizedBox(height: 12),
              // Subject
              Text(
                'Subject',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.mutedColor,
                ),
              ),
              const SizedBox(height: 6),
              SizedBox(
                height: 36,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _subjects.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 6),
                  itemBuilder: (ctx, i) {
                    final s = _subjects[i];
                    final sel = s == _selectedSubject;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedSubject = s),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: sel
                              ? AppTheme.accent500
                              : AppTheme.surfaceVariantColor,
                          borderRadius: BorderRadius.circular(100),
                        ),
                        child: Text(
                          s,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: sel ? Colors.white : AppTheme.textColor,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              // Message
              Text(
                'Message',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.mutedColor,
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _messageController,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: 'Type your message to students...',
                  hintStyle: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    color: AppTheme.mutedColor,
                  ),
                  filled: true,
                  fillColor: AppTheme.surfaceVariantColor,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.all(12),
                ),
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  color: AppTheme.textColor,
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _isSending ? null : _sendBroadcast,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primary700,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: _isSending
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.send_rounded, size: 18),
                  label: Text(
                    _isSending ? 'Sending...' : 'Send to Students',
                    style: GoogleFonts.manrope(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
