import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/app_export.dart';

class StudentInboxScreen extends StatefulWidget {
  const StudentInboxScreen({super.key});

  @override
  State<StudentInboxScreen> createState() => _StudentInboxScreenState();
}

class _StudentInboxScreenState extends State<StudentInboxScreen> {
  int _navIndex = 4;
  bool _isLoading = true;
  List<Map<String, dynamic>> _broadcasts = [];
  RealtimeChannel? _channel;

  @override
  void initState() {
    super.initState();
    _loadBroadcasts();
    _subscribeToRealtime();
  }

  @override
  void dispose() {
    _channel?.unsubscribe();
    super.dispose();
  }

  Future<void> _loadBroadcasts() async {
    setState(() => _isLoading = true);
    try {
      final client = Supabase.instance.client;
      final data = await client
          .from('broadcasts')
          .select()
          .order('created_at', ascending: false)
          .limit(50);
      if (mounted) {
        setState(() {
          _broadcasts = List<Map<String, dynamic>>.from(data);
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _subscribeToRealtime() {
    final client = Supabase.instance.client;
    _channel = client
        .channel('broadcasts_channel')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'broadcasts',
          callback: (payload) {
            if (mounted) {
              final newRow = payload.newRecord;
              setState(() {
                _broadcasts.insert(0, newRow);
              });
            }
          },
        )
        .subscribe();
  }

  void _onNavTap(int index) {
    if (index == _navIndex) return;
    setState(() => _navIndex = index);
    switch (index) {
      case 0:
        Navigator.pushNamedAndRemoveUntil(
          context,
          AppRoutes.studentHomeScreen,
          (r) => false,
        );
        break;
      case 1:
        Navigator.pushNamed(context, AppRoutes.studentTimetableScreen);
        break;
      case 2:
        Navigator.pushNamed(context, AppRoutes.studentHomeworkScreen);
        break;
      case 3:
        Navigator.pushNamed(context, AppRoutes.studentResultsScreen);
        break;
    }
  }

  String _formatTime(String? isoString) {
    if (isoString == null) return '';
    try {
      final dt = DateTime.parse(isoString).toLocal();
      final now = DateTime.now();
      final diff = now.difference(dt);
      if (diff.inMinutes < 1) return 'Just now';
      if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
      if (diff.inHours < 24) {
        final h = dt.hour.toString().padLeft(2, '0');
        final m = dt.minute.toString().padLeft(2, '0');
        return '$h:$m';
      }
      if (diff.inDays == 1) return 'Yesterday';
      return '${dt.day}/${dt.month}';
    } catch (_) {
      return '';
    }
  }

  Color _tagColor(String? subject) {
    if (subject == null) return AppTheme.primary700;
    switch (subject.toLowerCase()) {
      case 'mathematics':
        return AppTheme.accent500;
      case 'science':
        return AppTheme.success;
      case 'english':
        return AppTheme.warning;
      default:
        return AppTheme.primary700;
    }
  }

  Color _tagBg(String? subject) {
    if (subject == null) return AppTheme.primaryContainer;
    switch (subject.toLowerCase()) {
      case 'mathematics':
        return AppTheme.accentContainer;
      case 'science':
        return AppTheme.successContainer;
      case 'english':
        return AppTheme.warningContainer;
      default:
        return AppTheme.primaryContainer;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgColor,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _broadcasts.isEmpty
                  ? EmptyStateWidget(
                      icon: Icons.inbox_outlined,
                      title: 'No messages yet',
                      description: 'Teacher broadcasts will appear here.',
                    )
                  : RefreshIndicator(
                      onRefresh: _loadBroadcasts,
                      child: ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                        itemCount: _broadcasts.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (ctx, i) =>
                            _buildBroadcastCard(_broadcasts[i], i == 0),
                      ),
                    ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildStudentNav(),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      color: AppTheme.bgColor,
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () => Navigator.pop(context),
            color: AppTheme.textColor,
            tooltip: 'Back',
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Inbox',
                  style: GoogleFonts.manrope(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textColor,
                  ),
                ),
                Text(
                  _broadcasts.isNotEmpty
                      ? '${_broadcasts.length} messages from teachers'
                      : 'No messages yet',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    color: _broadcasts.isNotEmpty
                        ? AppTheme.accent500
                        : AppTheme.mutedColor,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _loadBroadcasts,
            color: AppTheme.mutedColor,
            tooltip: 'Refresh',
          ),
        ],
      ),
    );
  }

  Widget _buildBroadcastCard(Map<String, dynamic> broadcast, bool isLatest) {
    final subject = broadcast['subject'] as String?;
    final teacherName = broadcast['teacher_name'] as String? ?? 'Teacher';
    final teacherRole = broadcast['teacher_role'] as String? ?? 'Teacher';
    final message = broadcast['message'] as String? ?? '';
    final time = _formatTime(broadcast['created_at'] as String?);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isLatest
            ? AppTheme.accentContainer.withAlpha(60)
            : AppTheme.surfaceColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isLatest
              ? AppTheme.accent500.withAlpha(40)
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: _tagBg(subject),
                  borderRadius: BorderRadius.circular(100),
                ),
                child: Icon(
                  subject != null
                      ? Icons.person_rounded
                      : Icons.campaign_rounded,
                  color: _tagColor(subject),
                  size: 22,
                ),
              ),
              if (isLatest)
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
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        teacherName,
                        style: GoogleFonts.manrope(
                          fontSize: 14,
                          fontWeight: isLatest
                              ? FontWeight.w700
                              : FontWeight.w600,
                          color: AppTheme.textColor,
                        ),
                      ),
                    ),
                    Text(
                      time,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        color: AppTheme.mutedColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  teacherRole,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    color: AppTheme.mutedColor,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  message,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    color: AppTheme.textColor,
                    height: 1.4,
                  ),
                ),
                if (subject != null) ...[
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: _tagBg(subject),
                      borderRadius: BorderRadius.circular(100),
                    ),
                    child: Text(
                      subject,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: _tagColor(subject),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStudentNav() {
    return NavigationBar(
      selectedIndex: _navIndex,
      onDestinationSelected: _onNavTap,
      backgroundColor: AppTheme.surfaceColor,
      indicatorColor: AppTheme.accentContainer,
      elevation: 3,
      shadowColor: Colors.black.withAlpha(20),
      height: 72,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      animationDuration: const Duration(milliseconds: 200),
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home_rounded),
          label: 'Home',
        ),
        NavigationDestination(
          icon: Icon(Icons.schedule_outlined),
          selectedIcon: Icon(Icons.schedule_rounded),
          label: 'Timetable',
        ),
        NavigationDestination(
          icon: Icon(Icons.assignment_outlined),
          selectedIcon: Icon(Icons.assignment_rounded),
          label: 'Homework',
        ),
        NavigationDestination(
          icon: Icon(Icons.bar_chart_rounded),
          selectedIcon: Icon(Icons.bar_chart_rounded),
          label: 'Results',
        ),
        NavigationDestination(
          icon: Icon(Icons.inbox_outlined),
          selectedIcon: Icon(Icons.inbox_rounded),
          label: 'Inbox',
        ),
      ],
    );
  }
}
