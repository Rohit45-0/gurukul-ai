import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/app_export.dart';
import './widgets/broadcast_composer_widget.dart';
import './widgets/message_thread_widget.dart';

// ── Mock Data ──────────────────────────────────────────────
final List<Map<String, dynamic>> _messageMaps = [
  {
    'id': 'm01',
    'senderName': 'Principal Deshmukh',
    'senderRole': 'Principal',
    'avatarUrl':
        'https://img.rocket.new/generatedImages/rocket_gen_img_11c2d59fb-1763296549267.png',
    'avatarLabel': 'Middle-aged Indian man in formal suit, school principal',
    'preview': 'Please submit the unit test marks by Friday.',
    'time': '10:30 AM',
    'unread': true,
    'type': 'direct',
    'tag': 'admin',
  },
  {
    'id': 'm02',
    'senderName': 'Std 8 Div A Parents',
    'senderRole': 'Parent Group',
    'avatarUrl': '',
    'avatarLabel': '',
    'preview': 'Aarav\'s mother: Can we schedule a meeting this week?',
    'time': '9:15 AM',
    'unread': true,
    'type': 'group',
    'tag': 'parent',
  },
  {
    'id': 'm03',
    'senderName': 'Rajesh Sharma',
    'senderRole': 'Parent of Arjun',
    'avatarUrl':
        'https://img.rocket.new/generatedImages/rocket_gen_img_1b7d95fb4-1766215309626.png',
    'avatarLabel': 'Indian man in casual shirt, parent',
    'preview': 'Thank you for the attendance update.',
    'time': 'Yesterday',
    'unread': false,
    'type': 'direct',
    'tag': 'parent',
  },
  {
    'id': 'm04',
    'senderName': 'Staff Notices',
    'senderRole': 'School Broadcast',
    'avatarUrl': '',
    'avatarLabel': '',
    'preview': 'Annual sports day scheduled for 20 April.',
    'time': 'Yesterday',
    'unread': false,
    'type': 'broadcast',
    'tag': 'notice',
  },
  {
    'id': 'm05',
    'senderName': 'Meena Kulkarni',
    'senderRole': 'Parent of Ananya',
    'avatarUrl': 'https://images.unsplash.com/photo-1601997973195-57b4b38efb45',
    'avatarLabel': 'Indian woman in saree, parent',
    'preview': 'Ananya will be absent tomorrow due to a family function.',
    'time': '7 Apr',
    'unread': false,
    'type': 'direct',
    'tag': 'parent',
  },
  {
    'id': 'm06',
    'senderName': 'Accounts Office',
    'senderRole': 'Admin',
    'avatarUrl': '',
    'avatarLabel': '',
    'preview': 'Fee collection report for March has been shared.',
    'time': '6 Apr',
    'unread': false,
    'type': 'direct',
    'tag': 'admin',
  },
];

class MessageItem {
  final String id;
  final String senderName;
  final String senderRole;
  final String avatarUrl;
  final String avatarLabel;
  final String preview;
  final String time;
  final bool unread;
  final String type;
  final String tag;

  MessageItem({
    required this.id,
    required this.senderName,
    required this.senderRole,
    required this.avatarUrl,
    required this.avatarLabel,
    required this.preview,
    required this.time,
    required this.unread,
    required this.type,
    required this.tag,
  });

  factory MessageItem.fromMap(Map<String, dynamic> m) => MessageItem(
    id: m['id'],
    senderName: m['senderName'],
    senderRole: m['senderRole'],
    avatarUrl: m['avatarUrl'],
    avatarLabel: m['avatarLabel'],
    preview: m['preview'],
    time: m['time'],
    unread: m['unread'],
    type: m['type'],
    tag: m['tag'],
  );
}

class MessagesScreen extends StatefulWidget {
  const MessagesScreen({super.key});

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen>
    with SingleTickerProviderStateMixin {
  int _navIndex = 4;
  bool _isLoading = true;
  String _activeTab = 'all';
  late List<MessageItem> _messages;
  late List<MessageItem> _filtered;
  late AnimationController _entranceController;

  // Submissions from students
  List<Map<String, dynamic>> _submissions = [];
  bool _loadingSubmissions = false;

  @override
  void initState() {
    super.initState();
    _messages = _messageMaps.map(MessageItem.fromMap).toList();
    _filtered = List.from(_messages);
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        setState(() => _isLoading = false);
        _entranceController.forward();
      }
    });
    _loadSubmissions();
  }

  Future<void> _loadSubmissions() async {
    setState(() => _loadingSubmissions = true);
    try {
      final client = Supabase.instance.client;
      final data = await client
          .from('homework_submissions')
          .select('*, homework_assignments(title, subject)')
          .order('submitted_at', ascending: false)
          .limit(20);
      if (mounted) {
        setState(() {
          _submissions = List<Map<String, dynamic>>.from(data);
          _loadingSubmissions = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loadingSubmissions = false);
    }
  }

  @override
  void dispose() {
    _entranceController.dispose();
    super.dispose();
  }

  void _applyTab(String tab) {
    setState(() {
      _activeTab = tab;
      if (tab == 'all') {
        _filtered = List.from(_messages);
      } else if (tab == 'unread') {
        _filtered = _messages.where((m) => m.unread).toList();
      } else {
        _filtered = _messages.where((m) => m.tag == tab).toList();
      }
    });
  }

  void _onNavTap(int index) {
    if (index == _navIndex) return;
    setState(() => _navIndex = index);
    switch (index) {
      case 0:
        Navigator.pushNamedAndRemoveUntil(
          context,
          AppRoutes.homeScreen,
          (r) => false,
        );
        break;
      case 1:
        Navigator.pushNamed(context, AppRoutes.attendanceScreen);
        break;
      case 2:
        Navigator.pushNamed(context, AppRoutes.classesScreen);
        break;
      case 3:
        Navigator.pushNamed(context, AppRoutes.examsScreen);
        break;
    }
  }

  int get _unreadCount => _messages.where((m) => m.unread).length;

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.of(context).size.width >= 600;
    return Scaffold(
      backgroundColor: AppTheme.bgColor,
      body: SafeArea(
        child: isTablet ? _buildTabletLayout() : _buildPhoneLayout(),
      ),
      bottomNavigationBar: isTablet
          ? null
          : AppNavigation(
              currentIndex: _navIndex,
              onDestinationSelected: _onNavTap,
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openBroadcastComposer,
        backgroundColor: AppTheme.primary700,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.campaign_rounded, size: 20),
        label: Text(
          'Broadcast',
          style: GoogleFonts.manrope(fontSize: 13, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  Widget _buildPhoneLayout() {
    if (_isLoading) {
      return const LoadingSkeletonWidget(height: 600);
    }
    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        _buildSliverAppBar(),
        SliverToBoxAdapter(child: _buildTabBar()),
        if (_submissions.isNotEmpty)
          SliverToBoxAdapter(child: _buildSubmissionsSection()),
        _filtered.isEmpty
            ? SliverFillRemaining(
                child: EmptyStateWidget(
                  icon: Icons.chat_bubble_outline_rounded,
                  title: 'No messages',
                  description: 'No messages in this category yet.',
                ),
              )
            : SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate((ctx, i) {
                    final anim = CurvedAnimation(
                      parent: _entranceController,
                      curve: Interval(
                        i * 0.06,
                        (i * 0.06) + 0.5,
                        curve: Curves.easeOutCubic,
                      ),
                    );
                    return FadeTransition(
                      opacity: anim,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0, 0.1),
                          end: Offset.zero,
                        ).animate(anim),
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: MessageThreadWidget(
                            message: _filtered[i],
                            onTap: () {},
                          ),
                        ),
                      ),
                    );
                  }, childCount: _filtered.length),
                ),
              ),
      ],
    );
  }

  Widget _buildSubmissionsSection() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.assignment_turned_in_rounded,
                size: 16,
                color: AppTheme.success,
              ),
              const SizedBox(width: 6),
              Text(
                'Student Submissions (${_submissions.length})',
                style: GoogleFonts.manrope(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textColor,
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: _loadSubmissions,
                child: const Icon(
                  Icons.refresh_rounded,
                  size: 16,
                  color: AppTheme.mutedColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ..._submissions.take(5).map((sub) => _buildSubmissionCard(sub)),
          const SizedBox(height: 8),
          const Divider(),
        ],
      ),
    );
  }

  Widget _buildSubmissionCard(Map<String, dynamic> sub) {
    final hw = sub['homework_assignments'] as Map<String, dynamic>?;
    final score = sub['score'] as int? ?? 0;
    final total = sub['total_marks'] as int? ?? 0;
    final pct = sub['percentage'] as num? ?? 0;
    final isPassing = pct >= 50;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isPassing
              ? AppTheme.success.withAlpha(50)
              : AppTheme.warning.withAlpha(50),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: isPassing
                  ? AppTheme.successContainer
                  : AppTheme.warningContainer,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              Icons.assignment_turned_in_rounded,
              color: isPassing ? AppTheme.success : AppTheme.warning,
              size: 20,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  sub['student_name'] as String? ?? 'Student',
                  style: GoogleFonts.manrope(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textColor,
                  ),
                ),
                Text(
                  hw?['title'] as String? ?? 'Homework',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    color: AppTheme.mutedColor,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '$score/$total',
                style: GoogleFonts.manrope(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: isPassing ? AppTheme.success : AppTheme.warning,
                ),
              ),
              Text(
                '${pct.toStringAsFixed(0)}%',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11,
                  color: AppTheme.mutedColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTabletLayout() {
    if (_isLoading) {
      return const LoadingSkeletonWidget(height: 600);
    }
    return Row(
      children: [
        AppNavigation(
          currentIndex: _navIndex,
          onDestinationSelected: _onNavTap,
        ),
        Expanded(
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              _buildSliverAppBar(),
              SliverToBoxAdapter(child: _buildTabBar()),
              if (_submissions.isNotEmpty)
                SliverToBoxAdapter(child: _buildSubmissionsSection()),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (ctx, i) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: MessageThreadWidget(
                        message: _filtered[i],
                        onTap: () {},
                      ),
                    ),
                    childCount: _filtered.length,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSliverAppBar() {
    return SliverAppBar(
      backgroundColor: AppTheme.bgColor,
      elevation: 0,
      scrolledUnderElevation: 3,
      surfaceTintColor: AppTheme.primary700,
      pinned: true,
      title: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Messages',
                style: GoogleFonts.manrope(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textColor,
                ),
              ),
              Text(
                _unreadCount > 0 ? '$_unreadCount unread' : 'All caught up',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  color: _unreadCount > 0
                      ? AppTheme.warning
                      : AppTheme.mutedColor,
                ),
              ),
            ],
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.search_rounded),
          tooltip: 'Search messages',
          color: AppTheme.textColor,
          onPressed: () {},
        ),
        IconButton(
          icon: const Icon(Icons.person_outline_rounded),
          tooltip: 'Profile',
          color: AppTheme.textColor,
          onPressed: () =>
              Navigator.pushNamed(context, AppRoutes.profileScreen),
        ),
      ],
    );
  }

  Widget _buildTabBar() {
    final tabs = [
      ('all', 'All'),
      ('unread', 'Unread'),
      ('parent', 'Parents'),
      ('admin', 'Admin'),
      ('notice', 'Notices'),
    ];
    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: tabs.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (ctx, i) {
          final (key, label) = tabs[i];
          final isActive = _activeTab == key;
          return FilterChip(
            label: Text(label),
            selected: isActive,
            onSelected: (_) => _applyTab(key),
            backgroundColor: AppTheme.surfaceVariantColor,
            selectedColor: AppTheme.primaryContainer,
            labelStyle: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
              color: isActive ? AppTheme.primary700 : AppTheme.mutedColor,
            ),
            side: BorderSide.none,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(100),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 4),
          );
        },
      ),
    );
  }

  void _openBroadcastComposer() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const BroadcastComposerWidget(),
    ).then((_) {
      // Refresh submissions after composer closes
      _loadSubmissions();
    });
  }
}
