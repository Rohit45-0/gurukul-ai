import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/app_export.dart';
import '../../providers/chat_notifier.dart';

class TeacherHomeworkGeneratorScreen extends ConsumerStatefulWidget {
  const TeacherHomeworkGeneratorScreen({super.key});

  @override
  ConsumerState<TeacherHomeworkGeneratorScreen> createState() =>
      _TeacherHomeworkGeneratorScreenState();
}

class _TeacherHomeworkGeneratorScreenState
    extends ConsumerState<TeacherHomeworkGeneratorScreen> {
  final TextEditingController _topicController = TextEditingController();
  final TextEditingController _marksController = TextEditingController();

  String _selectedSubject = 'Science';
  String _selectedDifficulty = 'Medium';
  String _selectedClass = 'Class X';
  int _questionCount = 5;
  List<Map<String, dynamic>> _generatedHomework = [];
  Map<String, dynamic> _parsedHomeworkData = {};
  bool _isGenerated = false;
  bool _isPublishing = false;

  static const _chatConfig = ChatConfig(
    provider: 'OPEN_AI',
    model: 'gpt-4o',
    streaming: false,
  );

  final List<String> _subjects = [
    'Science',
    'Mathematics',
    'English',
    'History',
    'Geography',
    'Hindi',
  ];

  final List<String> _difficulties = ['Easy', 'Medium', 'Hard'];
  final List<String> _classes = [
    'Class VI',
    'Class VII',
    'Class VIII',
    'Class IX',
    'Class X',
  ];

  @override
  void dispose() {
    _topicController.dispose();
    _marksController.dispose();
    super.dispose();
  }

  Future<void> _generateHomework() async {
    if (_topicController.text.trim().isEmpty) {
      Fluttertoast.showToast(
        msg: 'Please enter a topic',
        backgroundColor: AppTheme.warning,
      );
      return;
    }

    final totalMarks = int.tryParse(_marksController.text.trim()) ?? 20;
    final topic = _topicController.text.trim();

    final messages = [
      {
        'role': 'system',
        'content':
            '''You are an expert teacher creating homework assignments based on NCERT curriculum.
Generate a homework assignment with exactly $_questionCount questions.
Reference NCERT textbook content for $_selectedClass, especially for Science topics like Chemical Reactions, Acids Bases and Salts.

Return a JSON object with this exact structure:
{
  "title": "<homework title>",
  "instructions": "<brief instructions for students>",
  "questions": [
    {
      "number": 1,
      "type": "MCQ",
      "question": "<question text>",
      "options": [{"text": "A. option1"}, {"text": "B. option2"}, {"text": "C. option3"}, {"text": "D. option4"}],
      "answer": "<correct option text exactly as in options>",
      "marks": <marks for this question>,
      "hint": "<optional hint>"
    }
  ],
  "total_marks": $totalMarks,
  "estimated_time": "<estimated completion time>"
}

Make ALL questions MCQ type with 4 options each. Include the correct answer exactly matching one of the option texts.
Distribute marks across questions to total exactly $totalMarks marks.''',
      },
      {
        'role': 'user',
        'content':
            'Create a $_selectedDifficulty difficulty MCQ homework assignment for $_selectedClass $_selectedSubject on the topic: "$topic". Total marks: $totalMarks. Number of questions: $_questionCount.',
      },
    ];

    await ref
        .read(chatNotifierProvider(_chatConfig).notifier)
        .sendMessage(
          messages,
          parameters: {
            'max_completion_tokens': 1500,
            'response_format': {'type': 'json_object'},
          },
        );
  }

  Map<String, dynamic> _parseHomework(String jsonStr) {
    try {
      final start = jsonStr.indexOf('{');
      final end = jsonStr.lastIndexOf('}');
      if (start == -1 || end == -1) return {};
      return jsonDecode(jsonStr.substring(start, end + 1))
          as Map<String, dynamic>;
    } catch (_) {
      return {};
    }
  }

  Future<void> _publishHomework() async {
    if (_parsedHomeworkData.isEmpty || _generatedHomework.isEmpty) return;
    setState(() => _isPublishing = true);
    try {
      final client = Supabase.instance.client;
      await client.from('homework_assignments').insert({
        'teacher_name': 'Ms. Patil',
        'subject': _selectedSubject,
        'title': _parsedHomeworkData['title'] as String? ?? 'Homework',
        'description': _parsedHomeworkData['instructions'] as String?,
        'class_name': _selectedClass,
        'difficulty': _selectedDifficulty,
        'total_marks': _parsedHomeworkData['total_marks'] as int? ?? 20,
        'questions': _generatedHomework,
      });

      if (mounted) {
        setState(() => _isPublishing = false);
        Fluttertoast.showToast(
          msg: 'Homework published to students!',
          backgroundColor: AppTheme.success,
        );
        _resetForm();
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isPublishing = false);
        Fluttertoast.showToast(
          msg: 'Failed to publish. Please try again.',
          backgroundColor: AppTheme.danger,
        );
      }
    }
  }

  void _resetForm() {
    setState(() {
      _isGenerated = false;
      _generatedHomework = [];
      _parsedHomeworkData = {};
    });
    ref.invalidate(chatNotifierProvider(_chatConfig));
  }

  @override
  Widget build(BuildContext context) {
    final chatState = ref.watch(chatNotifierProvider(_chatConfig));

    ref.listen<ChatState>(chatNotifierProvider(_chatConfig), (prev, next) {
      if (next.error != null) {
        Fluttertoast.showToast(
          msg: next.error.toString(),
          backgroundColor: Colors.red,
        );
      }
      if (prev?.isLoading == true &&
          !next.isLoading &&
          next.response.isNotEmpty) {
        final parsed = _parseHomework(next.response);
        if (parsed.isNotEmpty) {
          final questions =
              (parsed['questions'] as List?)?.cast<Map<String, dynamic>>() ??
              [];
          setState(() {
            _generatedHomework = questions;
            _parsedHomeworkData = parsed;
            _isGenerated = true;
          });
        }
      }
    });

    return Scaffold(
      backgroundColor: AppTheme.bgColor,
      appBar: AppBar(
        backgroundColor: AppTheme.surfaceColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          color: AppTheme.textColor,
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Homework Generator',
              style: GoogleFonts.manrope(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppTheme.textColor,
              ),
            ),
            Text(
              'AI-powered · NCERT aligned',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11,
                color: AppTheme.mutedColor,
              ),
            ),
          ],
        ),
        actions: [
          if (_isGenerated)
            TextButton.icon(
              onPressed: _resetForm,
              icon: const Icon(Icons.edit_rounded, size: 16),
              label: Text(
                'Edit',
                style: GoogleFonts.plusJakartaSans(fontSize: 12),
              ),
              style: TextButton.styleFrom(foregroundColor: AppTheme.accent500),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: _isGenerated
            ? _buildGeneratedView(chatState)
            : _buildFormView(chatState),
      ),
    );
  }

  Widget _buildFormView(ChatState chatState) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildInfoBanner(),
        const SizedBox(height: 16),
        _buildFormCard(chatState),
      ],
    );
  }

  Widget _buildInfoBanner() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.primary700.withAlpha(15),
            AppTheme.accent500.withAlpha(15),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.primary700.withAlpha(40)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppTheme.primary700, AppTheme.accent500],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.auto_awesome_rounded,
              color: Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'AI MCQ Homework Generator',
                  style: GoogleFonts.manrope(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textColor,
                  ),
                ),
                Text(
                  'Generates MCQ questions · Publish to students · Auto-evaluated',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    color: AppTheme.mutedColor,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormCard(ChatState chatState) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.outlineColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildLabel('Class'),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _classes.map((c) {
                final selected = c == _selectedClass;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedClass = c),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: selected
                            ? AppTheme.primary700
                            : AppTheme.surfaceVariantColor,
                        borderRadius: BorderRadius.circular(100),
                        border: Border.all(
                          color: selected
                              ? AppTheme.primary700
                              : AppTheme.outlineColor,
                        ),
                      ),
                      child: Text(
                        c,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: selected ? Colors.white : AppTheme.textColor,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 16),
          _buildLabel('Subject'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _subjects.map((s) {
              final selected = s == _selectedSubject;
              return GestureDetector(
                onTap: () => setState(() => _selectedSubject = s),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: selected
                        ? AppTheme.accent500
                        : AppTheme.surfaceVariantColor,
                    borderRadius: BorderRadius.circular(100),
                    border: Border.all(
                      color: selected
                          ? AppTheme.accent500
                          : AppTheme.outlineColor,
                    ),
                  ),
                  child: Text(
                    s,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: selected ? Colors.white : AppTheme.textColor,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          _buildLabel('Topic'),
          const SizedBox(height: 8),
          TextField(
            controller: _topicController,
            decoration: InputDecoration(
              hintText: 'e.g. Chemical Reactions, Acids and Bases, Metals...',
              hintStyle: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                color: AppTheme.mutedColor,
              ),
              prefixIcon: const Icon(
                Icons.topic_rounded,
                color: AppTheme.mutedColor,
                size: 18,
              ),
            ),
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              color: AppTheme.textColor,
            ),
          ),
          const SizedBox(height: 16),
          _buildLabel('Difficulty Level'),
          const SizedBox(height: 8),
          Row(
            children: _difficulties.map((d) {
              final selected = d == _selectedDifficulty;
              final color = d == 'Easy'
                  ? AppTheme.success
                  : d == 'Medium'
                  ? AppTheme.warning
                  : AppTheme.danger;
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedDifficulty = d),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: selected
                            ? color.withAlpha(30)
                            : AppTheme.surfaceVariantColor,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: selected ? color : AppTheme.outlineColor,
                          width: selected ? 2 : 1,
                        ),
                      ),
                      child: Text(
                        d,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: selected ? color : AppTheme.mutedColor,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildLabel('Total Marks'),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _marksController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        hintText: '20',
                        hintStyle: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          color: AppTheme.mutedColor,
                        ),
                        prefixIcon: const Icon(
                          Icons.grade_rounded,
                          color: AppTheme.mutedColor,
                          size: 18,
                        ),
                      ),
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        color: AppTheme.textColor,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildLabel('No. of Questions'),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceVariantColor,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          IconButton(
                            onPressed: _questionCount > 1
                                ? () => setState(() => _questionCount--)
                                : null,
                            icon: const Icon(Icons.remove_rounded, size: 18),
                            color: AppTheme.primary700,
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          ),
                          Text(
                            '$_questionCount',
                            style: GoogleFonts.manrope(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.textColor,
                            ),
                          ),
                          IconButton(
                            onPressed: _questionCount < 15
                                ? () => setState(() => _questionCount++)
                                : null,
                            icon: const Icon(Icons.add_rounded, size: 18),
                            color: AppTheme.primary700,
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: chatState.isLoading ? null : _generateHomework,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary700,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: chatState.isLoading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.auto_awesome_rounded, size: 18),
              label: Text(
                chatState.isLoading ? 'Generating...' : 'Generate MCQ Homework',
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

  Widget _buildGeneratedView(ChatState chatState) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Summary card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppTheme.success.withAlpha(20),
                AppTheme.primary700.withAlpha(20),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppTheme.success.withAlpha(60)),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.check_circle_rounded,
                color: AppTheme.success,
                size: 24,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _parsedHomeworkData['title'] as String? ??
                          'Generated Homework',
                      style: GoogleFonts.manrope(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textColor,
                      ),
                    ),
                    Text(
                      '${_generatedHomework.length} MCQ questions · $_selectedSubject · $_selectedClass',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        color: AppTheme.mutedColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        // Questions list
        ..._generatedHomework.asMap().entries.map((entry) {
          final i = entry.key;
          final q = entry.value;
          return _buildQuestionPreview(i, q);
        }),
        const SizedBox(height: 16),
        // Publish button
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _isPublishing ? null : _publishHomework,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.success,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: _isPublishing
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.publish_rounded, size: 18),
            label: Text(
              _isPublishing ? 'Publishing...' : 'Publish to Students',
              style: GoogleFonts.manrope(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _buildQuestionPreview(int index, Map<String, dynamic> q) {
    final options = (q['options'] as List?)?.cast<Map<String, dynamic>>() ?? [];
    final answer =
        q['answer'] as String? ?? q['correct_answer'] as String? ?? '';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.outlineColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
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
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppTheme.accentContainer,
                  borderRadius: BorderRadius.circular(100),
                ),
                child: Text(
                  'MCQ',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.accent500,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                '${q['marks'] ?? 1} mark${(q['marks'] ?? 1) > 1 ? 's' : ''}',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11,
                  color: AppTheme.mutedColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            q['question'] as String? ?? '',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppTheme.textColor,
              height: 1.4,
            ),
          ),
          if (options.isNotEmpty) ...[
            const SizedBox(height: 8),
            ...options.map((opt) {
              final optText = opt['text'] as String? ?? '';
              final isCorrect =
                  optText.trim().toLowerCase() == answer.trim().toLowerCase();
              return Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  children: [
                    Icon(
                      isCorrect
                          ? Icons.check_circle_rounded
                          : Icons.circle_outlined,
                      size: 14,
                      color: isCorrect ? AppTheme.success : AppTheme.mutedColor,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        optText,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          color: isCorrect
                              ? AppTheme.success
                              : AppTheme.textColor,
                          fontWeight: isCorrect
                              ? FontWeight.w600
                              : FontWeight.w400,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ],
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: GoogleFonts.manrope(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: AppTheme.textColor,
      ),
    );
  }
}
