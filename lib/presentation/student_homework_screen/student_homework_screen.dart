import 'package:fluttertoast/fluttertoast.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/app_export.dart';

class StudentHomeworkScreen extends StatefulWidget {
  const StudentHomeworkScreen({super.key});

  @override
  State<StudentHomeworkScreen> createState() => _StudentHomeworkScreenState();
}

class _StudentHomeworkScreenState extends State<StudentHomeworkScreen> {
  int _navIndex = 2;
  String _activeFilter = 'pending';
  bool _isLoading = true;

  List<Map<String, dynamic>> _homeworkList = [];
  // Track which homework IDs have been submitted
  Set<String> _submittedIds = {};

  @override
  void initState() {
    super.initState();
    _loadHomework();
  }

  Future<void> _loadHomework() async {
    setState(() => _isLoading = true);
    try {
      final client = Supabase.instance.client;
      final data = await client
          .from('homework_assignments')
          .select()
          .order('created_at', ascending: false);

      // Also load submissions to know which are submitted
      final submissions = await client
          .from('homework_submissions')
          .select('homework_id')
          .eq('student_name', 'Aarav Joshi');

      final submittedSet = <String>{};
      for (final s in submissions) {
        submittedSet.add(s['homework_id'] as String);
      }

      if (mounted) {
        setState(() {
          _homeworkList = List<Map<String, dynamic>>.from(data);
          _submittedIds = submittedSet;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  List<Map<String, dynamic>> get _filtered {
    if (_activeFilter == 'all') return _homeworkList;
    if (_activeFilter == 'submitted') {
      return _homeworkList
          .where((h) => _submittedIds.contains(h['id'] as String))
          .toList();
    }
    // pending = not submitted
    return _homeworkList
        .where((h) => !_submittedIds.contains(h['id'] as String))
        .toList();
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
      case 3:
        Navigator.pushNamed(context, AppRoutes.studentResultsScreen);
        break;
      case 4:
        Navigator.pushNamed(context, AppRoutes.studentInboxScreen);
        break;
    }
  }

  void _openMcqSheet(Map<String, dynamic> hw) {
    final questions =
        (hw['questions'] as List?)?.cast<Map<String, dynamic>>() ?? [];
    final mcqQuestions = questions.where((q) {
      final type = (q['type'] as String? ?? '').toLowerCase();
      return type.contains('mcq') || type.contains('multiple');
    }).toList();

    if (mcqQuestions.isEmpty) {
      Fluttertoast.showToast(
        msg: 'No MCQ questions in this homework.',
        backgroundColor: AppTheme.warning,
      );
      return;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _McqSubmitSheet(
        homework: hw,
        questions: mcqQuestions,
        onSubmitted: () {
          setState(() => _submittedIds.add(hw['id'] as String));
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgColor,
      body: SafeArea(
        child: Column(
          children: [
            _buildAppBar(),
            _buildFilterBar(),
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _filtered.isEmpty
                  ? EmptyStateWidget(
                      icon: Icons.assignment_outlined,
                      title: 'No homework here',
                      description: 'All tasks in this category are done.',
                    )
                  : RefreshIndicator(
                      onRefresh: _loadHomework,
                      child: ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
                        itemCount: _filtered.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (ctx, i) =>
                            _buildHomeworkCard(_filtered[i]),
                      ),
                    ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildStudentNav(),
    );
  }

  Widget _buildAppBar() {
    final pendingCount = _homeworkList
        .where((h) => !_submittedIds.contains(h['id'] as String))
        .length;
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
                  'Homework',
                  style: GoogleFonts.manrope(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textColor,
                  ),
                ),
                Text(
                  '$pendingCount tasks pending',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    color: AppTheme.warning,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterBar() {
    final tabs = [
      ('pending', 'Pending'),
      ('submitted', 'Submitted'),
      ('all', 'All'),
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
          final isActive = _activeFilter == key;
          return FilterChip(
            label: Text(label),
            selected: isActive,
            onSelected: (_) => setState(() => _activeFilter = key),
            backgroundColor: AppTheme.surfaceVariantColor,
            selectedColor: AppTheme.accentContainer,
            labelStyle: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
              color: isActive ? AppTheme.accent500 : AppTheme.mutedColor,
            ),
            side: BorderSide.none,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(100),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHomeworkCard(Map<String, dynamic> hw) {
    final isSubmitted = _submittedIds.contains(hw['id'] as String);
    final questions =
        (hw['questions'] as List?)?.cast<Map<String, dynamic>>() ?? [];
    final hasMcq = questions.any((q) {
      final type = (q['type'] as String? ?? '').toLowerCase();
      return type.contains('mcq') || type.contains('multiple');
    });

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isSubmitted
              ? AppTheme.success.withAlpha(50)
              : AppTheme.warning.withAlpha(50),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(12),
            blurRadius: 6,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: isSubmitted
                      ? AppTheme.successContainer
                      : AppTheme.warningContainer,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  isSubmitted
                      ? Icons.assignment_turned_in_outlined
                      : Icons.assignment_outlined,
                  color: isSubmitted ? AppTheme.success : AppTheme.warning,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      hw['subject'] as String? ?? 'Subject',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: isSubmitted
                            ? AppTheme.success
                            : AppTheme.warning,
                      ),
                    ),
                    Text(
                      hw['teacher_name'] as String? ?? 'Teacher',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        color: AppTheme.mutedColor,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: isSubmitted
                      ? AppTheme.successContainer
                      : AppTheme.warningContainer,
                  borderRadius: BorderRadius.circular(100),
                ),
                child: Text(
                  isSubmitted ? 'Submitted' : 'Pending',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: isSubmitted ? AppTheme.success : AppTheme.warning,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            hw['title'] as String? ?? 'Homework',
            style: GoogleFonts.manrope(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppTheme.textColor,
            ),
          ),
          if (hw['description'] != null) ...[
            const SizedBox(height: 4),
            Text(
              hw['description'] as String,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                color: AppTheme.mutedColor,
                height: 1.4,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(
                Icons.quiz_outlined,
                size: 13,
                color: AppTheme.mutedColor,
              ),
              const SizedBox(width: 4),
              Text(
                '${questions.length} questions · ${hw['total_marks'] ?? 0} marks',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  color: AppTheme.mutedColor,
                ),
              ),
              const Spacer(),
              if (!isSubmitted && hasMcq)
                GestureDetector(
                  onTap: () => _openMcqSheet(hw),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.primary700,
                      borderRadius: BorderRadius.circular(100),
                    ),
                    child: Text(
                      'Attempt MCQ',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
            ],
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
      height: 72,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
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

// ── MCQ Submit Sheet ──────────────────────────────────────────────────────────

class _McqSubmitSheet extends StatefulWidget {
  final Map<String, dynamic> homework;
  final List<Map<String, dynamic>> questions;
  final VoidCallback onSubmitted;

  const _McqSubmitSheet({
    required this.homework,
    required this.questions,
    required this.onSubmitted,
  });

  @override
  State<_McqSubmitSheet> createState() => _McqSubmitSheetState();
}

class _McqSubmitSheetState extends State<_McqSubmitSheet> {
  final Map<int, String> _selectedAnswers = {};
  bool _isSubmitting = false;
  bool _showResult = false;
  int _score = 0;
  int _total = 0;

  List<Map<String, dynamic>> _parseOptions(dynamic raw) {
    if (raw == null) return [];
    if (raw is List) return raw.cast<Map<String, dynamic>>();
    return [];
  }

  String? _getCorrectAnswer(Map<String, dynamic> q) {
    // Support both 'answer' and 'correct_answer' keys
    return q['answer'] as String? ?? q['correct_answer'] as String?;
  }

  Future<void> _submitAnswers() async {
    if (_selectedAnswers.length < widget.questions.length) {
      Fluttertoast.showToast(
        msg: 'Please answer all questions before submitting.',
        backgroundColor: AppTheme.warning,
      );
      return;
    }

    setState(() => _isSubmitting = true);

    // Auto-evaluate
    int score = 0;
    final totalMarks =
        widget.homework['total_marks'] as int? ?? widget.questions.length;
    final marksPerQ = totalMarks ~/ widget.questions.length;

    final answersMap = <String, dynamic>{};
    for (int i = 0; i < widget.questions.length; i++) {
      final q = widget.questions[i];
      final selected = _selectedAnswers[i] ?? '';
      final correct = _getCorrectAnswer(q) ?? '';
      final isCorrect =
          selected.trim().toLowerCase() == correct.trim().toLowerCase();
      if (isCorrect) score += marksPerQ;
      answersMap['q${i + 1}'] = {
        'selected': selected,
        'correct': correct,
        'is_correct': isCorrect,
      };
    }

    final pct = totalMarks > 0 ? (score / totalMarks * 100) : 0.0;

    try {
      final client = Supabase.instance.client;
      await client.from('homework_submissions').insert({
        'homework_id': widget.homework['id'],
        'student_name': 'Aarav Joshi',
        'student_id': 'student_001',
        'answers': answersMap,
        'score': score,
        'total_marks': totalMarks,
        'percentage': pct,
        'auto_evaluated': true,
      });

      if (mounted) {
        setState(() {
          _score = score;
          _total = totalMarks;
          _showResult = true;
          _isSubmitting = false;
        });
        widget.onSubmitted();
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSubmitting = false);
        Fluttertoast.showToast(
          msg: 'Failed to submit. Please try again.',
          backgroundColor: AppTheme.danger,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Handle
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppTheme.outlineColor,
                  borderRadius: BorderRadius.circular(100),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.homework['title'] as String? ?? 'MCQ Homework',
                        style: GoogleFonts.manrope(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textColor,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        '${widget.questions.length} MCQ questions · ${widget.homework['total_marks'] ?? 0} marks',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          color: AppTheme.mutedColor,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.pop(context),
                  color: AppTheme.mutedColor,
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: _showResult ? _buildResultView() : _buildQuestionsView(),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionsView() {
    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: widget.questions.length,
            itemBuilder: (ctx, i) => _buildQuestionCard(i, widget.questions[i]),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isSubmitting ? null : _submitAnswers,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary700,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: _isSubmitting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text(
                      'Submit Answers (${_selectedAnswers.length}/${widget.questions.length})',
                      style: GoogleFonts.manrope(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildQuestionCard(int index, Map<String, dynamic> q) {
    final options = _parseOptions(q['options']);
    final selected = _selectedAnswers[index];

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: selected != null
              ? AppTheme.accent500.withAlpha(60)
              : AppTheme.outlineColor,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: AppTheme.primaryContainer,
                  borderRadius: BorderRadius.circular(100),
                ),
                child: Center(
                  child: Text(
                    '${index + 1}',
                    style: GoogleFonts.manrope(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primary700,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  q['question'] as String? ?? '',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textColor,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (options.isNotEmpty)
            ...options.map((opt) {
              final optText = opt['text'] as String? ?? opt.toString();
              final isSelected = selected == optText;
              return GestureDetector(
                onTap: () => setState(() => _selectedAnswers[index] = optText),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 6),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppTheme.accentContainer
                        : AppTheme.surfaceColor,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isSelected
                          ? AppTheme.accent500
                          : AppTheme.outlineColor,
                      width: isSelected ? 1.5 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        isSelected
                            ? Icons.radio_button_checked_rounded
                            : Icons.radio_button_unchecked_rounded,
                        size: 16,
                        color: isSelected
                            ? AppTheme.accent500
                            : AppTheme.mutedColor,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          optText,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13,
                            color: isSelected
                                ? AppTheme.accent500
                                : AppTheme.textColor,
                            fontWeight: isSelected
                                ? FontWeight.w600
                                : FontWeight.w400,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            })
          else
            // Fallback: text options from 'a', 'b', 'c', 'd' keys
            ...['a', 'b', 'c', 'd'].where((k) => q[k] != null).map((k) {
              final optText = q[k] as String;
              final isSelected = selected == optText;
              return GestureDetector(
                onTap: () => setState(() => _selectedAnswers[index] = optText),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 6),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppTheme.accentContainer
                        : AppTheme.surfaceColor,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isSelected
                          ? AppTheme.accent500
                          : AppTheme.outlineColor,
                      width: isSelected ? 1.5 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        isSelected
                            ? Icons.radio_button_checked_rounded
                            : Icons.radio_button_unchecked_rounded,
                        size: 16,
                        color: isSelected
                            ? AppTheme.accent500
                            : AppTheme.mutedColor,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${k.toUpperCase()}. $optText',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13,
                            color: isSelected
                                ? AppTheme.accent500
                                : AppTheme.textColor,
                            fontWeight: isSelected
                                ? FontWeight.w600
                                : FontWeight.w400,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _buildResultView() {
    final pct = _total > 0 ? (_score / _total * 100) : 0.0;
    final isPassing = pct >= 50;

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: isPassing
                  ? AppTheme.successContainer
                  : AppTheme.warningContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(
              isPassing ? Icons.check_circle_rounded : Icons.info_rounded,
              color: isPassing ? AppTheme.success : AppTheme.warning,
              size: 40,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            isPassing ? 'Great job!' : 'Keep practicing!',
            style: GoogleFonts.manrope(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppTheme.textColor,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Your score has been submitted to the teacher.',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              color: AppTheme.mutedColor,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: isPassing
                  ? AppTheme.successContainer
                  : AppTheme.warningContainer,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                Text(
                  '$_score / $_total',
                  style: GoogleFonts.manrope(
                    fontSize: 36,
                    fontWeight: FontWeight.w800,
                    color: isPassing ? AppTheme.success : AppTheme.warning,
                  ),
                ),
                Text(
                  '${pct.toStringAsFixed(0)}% · Auto-evaluated',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    color: isPassing ? AppTheme.success : AppTheme.warning,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary700,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                'Done',
                style: GoogleFonts.manrope(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
