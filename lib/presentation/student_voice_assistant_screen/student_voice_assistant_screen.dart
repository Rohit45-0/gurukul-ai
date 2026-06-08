import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';

import '../../core/app_export.dart';
import '../../providers/chat_notifier.dart';
import '../../providers/speech_to_text_notifier.dart';
import '../../services/audio_file_service.dart';
import '../../services/browser_speech_listener.dart';

class StudentVoiceAssistantScreen extends ConsumerStatefulWidget {
  const StudentVoiceAssistantScreen({super.key});

  @override
  ConsumerState<StudentVoiceAssistantScreen> createState() =>
      _StudentVoiceAssistantScreenState();
}

class _StudentVoiceAssistantScreenState
    extends ConsumerState<StudentVoiceAssistantScreen>
    with SingleTickerProviderStateMixin {
  final BrowserSpeechListener _browserSpeech = BrowserSpeechListener();
  final AudioRecorder _recorder = AudioRecorder();
  final TextEditingController _topicController = TextEditingController();

  String? _recordingPath;
  bool _isRecording = false;
  bool _hasRecording = false;
  String _currentQuestion = '';
  String _transcribedAnswer = '';
  Map<String, dynamic>? _ratingResult;
  String _selectedSubject = 'Science';
  String _selectedDifficulty = 'Medium';
  int _currentStep = 0; // 0=topic, 1=question, 2=answer, 3=results

  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  static const _chatConfig = ChatConfig(
    provider: 'OPEN_AI',
    model: 'gpt-4o',
    streaming: false,
  );

  static const _sttConfig = SpeechToTextConfig(
    provider: 'OPEN_AI',
    model: 'gpt-4o-transcribe',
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

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.15).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _recorder.dispose();
    _topicController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  Future<bool> _requestMicPermission() async {
    if (kIsWeb) return true;
    final status = await Permission.microphone.request();
    return status.isGranted;
  }

  Future<void> _generateQuestion() async {
    if (_topicController.text.trim().isEmpty) {
      Fluttertoast.showToast(
        msg: 'Please enter a topic first',
        backgroundColor: AppTheme.warning,
      );
      return;
    }

    final topic = _topicController.text.trim();
    final messages = [
      {
        'role': 'system',
        'content':
            '''You are an AI tutor for Class X students using NCERT curriculum. 
Generate a single clear, concise question based on the given topic and difficulty level.
The question should test conceptual understanding, not just memorization.
For Science topics, reference NCERT Class X concepts (Chemical Reactions, Acids Bases and Salts, etc.).
Return ONLY the question text, nothing else.''',
      },
      {
        'role': 'user',
        'content':
            'Generate a $_selectedDifficulty difficulty question on the topic: "$topic" for subject: $_selectedSubject',
      },
    ];

    await ref
        .read(chatNotifierProvider(_chatConfig).notifier)
        .sendMessage(messages, parameters: {'max_completion_tokens': 200});
  }

  Future<void> _startRecording() async {
    final hasPermission = await _requestMicPermission();
    if (!hasPermission) {
      Fluttertoast.showToast(
        msg: 'Microphone permission required',
        backgroundColor: AppTheme.danger,
      );
      return;
    }

    try {
      if (kIsWeb) {
        if (!_browserSpeech.isSupported) {
          Fluttertoast.showToast(
            msg: 'Browser voice listening needs Chrome or Edge',
            backgroundColor: AppTheme.warning,
          );
          return;
        }

        setState(() {
          _isRecording = true;
          _recordingPath = null;
          _hasRecording = false;
          _transcribedAnswer = '';
          _ratingResult = null;
        });
        final result = await _browserSpeech.listen(
          languageCodes: const ['en-IN', 'hi-IN', 'mr-IN'],
        );
        if (!mounted) return;
        final transcript = result?.transcript.trim() ?? '';
        setState(() {
          _isRecording = false;
          _transcribedAnswer = transcript;
        });
        if (transcript.isEmpty) {
          Fluttertoast.showToast(
            msg: 'Could not hear that clearly',
            backgroundColor: AppTheme.warning,
          );
          return;
        }
        await _rateAnswer(transcript);
        return;
      }

      final path = await createRecordingPath('student_answer');
      await _recorder.start(const RecordConfig(), path: path);
      setState(() {
        _isRecording = true;
        _recordingPath = path;
        _hasRecording = false;
        _transcribedAnswer = '';
        _ratingResult = null;
      });
    } catch (e) {
      Fluttertoast.showToast(
        msg: 'Could not start recording',
        backgroundColor: AppTheme.danger,
      );
    }
  }

  Future<void> _stopRecording() async {
    if (kIsWeb) return;
    try {
      final path = await _recorder.stop();
      setState(() {
        _isRecording = false;
        _hasRecording = path != null;
        _recordingPath = path;
      });
    } catch (e) {
      setState(() => _isRecording = false);
    }
  }

  Future<void> _transcribeAndRate() async {
    if (_recordingPath == null && !kIsWeb) return;

    try {
      Uint8List bytes;
      String filename;

      if (kIsWeb) {
        if (_transcribedAnswer.trim().isNotEmpty) {
          await _rateAnswer(_transcribedAnswer.trim());
        }
        return;
      } else {
        bytes = await readRecordingBytes(_recordingPath!);
        filename = recordingFileName(_recordingPath!);
      }

      if (bytes.isEmpty && !kIsWeb) {
        Fluttertoast.showToast(
          msg: 'Recording file is empty',
          backgroundColor: AppTheme.danger,
        );
        return;
      }

      // Transcribe audio
      final result = await ref
          .read(speechToTextNotifierProvider(_sttConfig).notifier)
          .transcribe(bytes, filename, parameters: {'language': 'en'});

      final transcribed =
          result?['text'] as String? ?? 'Could not transcribe audio';
      setState(() => _transcribedAnswer = transcribed);

      // Now rate the answer
      await _rateAnswer(transcribed);
    } catch (e) {
      Fluttertoast.showToast(
        msg: 'Error processing answer',
        backgroundColor: AppTheme.danger,
      );
    }
  }

  Future<void> _rateAnswer(String answer) async {
    final messages = [
      {
        'role': 'system',
        'content': '''You are an AI evaluator for student spoken answers. 
Evaluate the student's spoken answer to the given question.
Rate on three parameters (each out of 10):
1. Confidence: How confident and assertive the answer sounds
2. Speaking Clarity: How clear, structured and articulate the response is
3. Accuracy: How factually correct and complete the answer is based on NCERT Class X curriculum

Return a JSON object with this exact structure:
{
  "confidence": <number 1-10>,
  "clarity": <number 1-10>,
  "accuracy": <number 1-10>,
  "overall": <average of three>,
  "feedback": "<2-3 sentence constructive feedback>",
  "correct_answer": "<brief correct answer for reference>"
}''',
      },
      {
        'role': 'user',
        'content':
            'Question: $_currentQuestion\n\nStudent\'s Answer: $answer\n\nSubject: $_selectedSubject, Topic: ${_topicController.text}',
      },
    ];

    await ref
        .read(chatNotifierProvider(_chatConfig).notifier)
        .sendMessage(
          messages,
          parameters: {
            'max_completion_tokens': 400,
            'response_format': {'type': 'json_object'},
          },
        );
  }

  void _resetSession() {
    setState(() {
      _currentStep = 0;
      _currentQuestion = '';
      _transcribedAnswer = '';
      _ratingResult = null;
      _hasRecording = false;
      _recordingPath = null;
      _isRecording = false;
    });
    ref.invalidate(chatNotifierProvider(_chatConfig));
    ref.invalidate(speechToTextNotifierProvider(_sttConfig));
  }

  @override
  Widget build(BuildContext context) {
    final chatState = ref.watch(chatNotifierProvider(_chatConfig));
    final sttState = ref.watch(speechToTextNotifierProvider(_sttConfig));

    // Handle question generation response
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
        if (_currentStep == 0 && _currentQuestion.isEmpty) {
          // Question was generated
          setState(() {
            _currentQuestion = next.response;
            _currentStep = 1;
          });
        } else if (_currentStep == 2) {
          // Rating was generated
          try {
            final jsonStr = next.response;
            final decoded = _parseRatingJson(jsonStr);
            setState(() {
              _ratingResult = decoded;
              _currentStep = 3;
            });
          } catch (_) {
            setState(() => _currentStep = 3);
          }
        }
      }
    });

    ref.listen<SpeechToTextState>(speechToTextNotifierProvider(_sttConfig), (
      prev,
      next,
    ) {
      if (next.error != null) {
        Fluttertoast.showToast(
          msg: next.error.toString(),
          backgroundColor: Colors.red,
        );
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
              'AI Voice Assistant',
              style: GoogleFonts.manrope(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppTheme.textColor,
              ),
            ),
            Text(
              'Practice & Get Rated',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11,
                color: AppTheme.mutedColor,
              ),
            ),
          ],
        ),
        actions: [
          if (_currentStep > 0)
            TextButton.icon(
              onPressed: _resetSession,
              icon: const Icon(Icons.refresh_rounded, size: 16),
              label: Text(
                'Reset',
                style: GoogleFonts.plusJakartaSans(fontSize: 12),
              ),
              style: TextButton.styleFrom(foregroundColor: AppTheme.accent500),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildStepIndicator(),
            const SizedBox(height: 20),
            if (_currentStep == 0) _buildTopicStep(chatState),
            if (_currentStep == 1) _buildQuestionStep(chatState, sttState),
            if (_currentStep == 2) _buildAnswerStep(chatState, sttState),
            if (_currentStep == 3) _buildResultsStep(chatState),
          ],
        ),
      ),
    );
  }

  Map<String, dynamic> _parseRatingJson(String jsonStr) {
    // Extract JSON from response
    final start = jsonStr.indexOf('{');
    final end = jsonStr.lastIndexOf('}');
    if (start == -1 || end == -1) return {};
    final clean = jsonStr.substring(start, end + 1);
    // Simple manual parse for safety
    return {
      'confidence': _extractNum(clean, 'confidence'),
      'clarity': _extractNum(clean, 'clarity'),
      'accuracy': _extractNum(clean, 'accuracy'),
      'overall': _extractNum(clean, 'overall'),
      'feedback': _extractStr(clean, 'feedback'),
      'correct_answer': _extractStr(clean, 'correct_answer'),
    };
  }

  double _extractNum(String json, String key) {
    final regex = RegExp('"$key"\\s*:\\s*([\\d.]+)');
    final match = regex.firstMatch(json);
    return double.tryParse(match?.group(1) ?? '0') ?? 0;
  }

  String _extractStr(String json, String key) {
    final regex = RegExp('"$key"\\s*:\\s*"([^"]*)"');
    final match = regex.firstMatch(json);
    return match?.group(1) ?? '';
  }

  Widget _buildStepIndicator() {
    final steps = ['Topic', 'Question', 'Answer', 'Results'];
    return Row(
      children: List.generate(steps.length, (i) {
        final isActive = i == _currentStep;
        final isDone = i < _currentStep;
        return Expanded(
          child: Row(
            children: [
              Expanded(
                child: Column(
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: isDone
                            ? AppTheme.success
                            : isActive
                            ? AppTheme.accent500
                            : AppTheme.surfaceVariantColor,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: isDone
                            ? const Icon(
                                Icons.check_rounded,
                                color: Colors.white,
                                size: 14,
                              )
                            : Text(
                                '${i + 1}',
                                style: GoogleFonts.manrope(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: isActive
                                      ? Colors.white
                                      : AppTheme.mutedColor,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      steps[i],
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 10,
                        fontWeight: isActive
                            ? FontWeight.w600
                            : FontWeight.w400,
                        color: isActive
                            ? AppTheme.accent500
                            : AppTheme.mutedColor,
                      ),
                    ),
                  ],
                ),
              ),
              if (i < steps.length - 1)
                Container(
                  height: 2,
                  width: 20,
                  color: i < _currentStep
                      ? AppTheme.success
                      : AppTheme.outlineColor,
                  margin: const EdgeInsets.only(bottom: 18),
                ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildTopicStep(ChatState chatState) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionCard(
          icon: Icons.school_rounded,
          title: 'Choose Your Topic',
          subtitle: 'AI will generate a question for you to answer',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              Text(
                'Subject',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textColor,
                ),
              ),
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
              Text(
                'Difficulty',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textColor,
                ),
              ),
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
              Text(
                'Topic',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textColor,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _topicController,
                decoration: InputDecoration(
                  hintText:
                      'e.g. Chemical Reactions, Acids and Bases, Photosynthesis...',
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
                maxLines: 1,
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: chatState.isLoading ? null : _generateQuestion,
                  icon: chatState.isLoading
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.auto_awesome_rounded, size: 18),
                  label: Text(
                    chatState.isLoading
                        ? 'Generating Question...'
                        : 'Generate Question',
                    style: GoogleFonts.manrope(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.accent500,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _buildNcertBadge(),
      ],
    );
  }

  Widget _buildQuestionStep(ChatState chatState, SpeechToTextState sttState) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionCard(
          icon: Icons.quiz_rounded,
          title: 'Your Question',
          subtitle: '$_selectedSubject / $_selectedDifficulty',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.primary700.withAlpha(60)),
                ),
                child: Text(
                  _currentQuestion,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.primary700,
                    height: 1.5,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => setState(() => _currentStep = 2),
                  icon: const Icon(Icons.mic_rounded, size: 18),
                  label: Text(
                    'Record My Answer',
                    style: GoogleFonts.manrope(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.accent500,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAnswerStep(ChatState chatState, SpeechToTextState sttState) {
    final isProcessing = sttState.isLoading || chatState.isLoading;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionCard(
          icon: Icons.quiz_rounded,
          title: 'Question',
          subtitle: _selectedSubject,
          child: Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(
              _currentQuestion,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                color: AppTheme.textColor,
                height: 1.5,
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        _buildSectionCard(
          icon: Icons.mic_rounded,
          title: 'Record Your Answer',
          subtitle: 'Speak clearly and confidently',
          child: Column(
            children: [
              const SizedBox(height: 24),
              Center(
                child: _isRecording
                    ? ScaleTransition(
                        scale: _pulseAnimation,
                        child: GestureDetector(
                          onTap: _stopRecording,
                          child: Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              color: AppTheme.danger,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: AppTheme.danger.withAlpha(80),
                                  blurRadius: 20,
                                  spreadRadius: 4,
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.stop_rounded,
                              color: Colors.white,
                              size: 36,
                            ),
                          ),
                        ),
                      )
                    : GestureDetector(
                        onTap: isProcessing ? null : _startRecording,
                        child: Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            color: isProcessing
                                ? AppTheme.mutedColor
                                : AppTheme.accent500,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: AppTheme.accent500.withAlpha(60),
                                blurRadius: 16,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.mic_rounded,
                            color: Colors.white,
                            size: 36,
                          ),
                        ),
                      ),
              ),
              const SizedBox(height: 16),
              Text(
                _isRecording
                    ? 'Recording... Tap to stop'
                    : _hasRecording
                    ? 'Recording ready!'
                    : 'Tap to start recording',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  color: _isRecording ? AppTheme.danger : AppTheme.mutedColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
              if (_hasRecording && !_isRecording) ...[
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: isProcessing ? null : _transcribeAndRate,
                    icon: isProcessing
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.analytics_rounded, size: 18),
                    label: Text(
                      isProcessing
                          ? 'Analysing Answer...'
                          : 'Submit & Get Rating',
                      style: GoogleFonts.manrope(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primary700,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 8),
            ],
          ),
        ),
        if (_transcribedAnswer.isNotEmpty) ...[
          const SizedBox(height: 16),
          _buildSectionCard(
            icon: Icons.text_snippet_rounded,
            title: 'Your Transcribed Answer',
            subtitle: 'What AI heard',
            child: Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                _transcribedAnswer,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  color: AppTheme.textColor,
                  height: 1.5,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildResultsStep(ChatState chatState) {
    final rating = _ratingResult;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (rating != null) ...[
          _buildScoreCard(rating),
          const SizedBox(height: 16),
          _buildFeedbackCard(rating),
          const SizedBox(height: 16),
          _buildCorrectAnswerCard(rating),
          const SizedBox(height: 16),
          _buildSendToTeacherCard(rating),
        ] else ...[
          _buildSectionCard(
            icon: Icons.analytics_rounded,
            title: 'Results',
            subtitle: 'Processing...',
            child: const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(child: CircularProgressIndicator()),
            ),
          ),
        ],
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: _resetSession,
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: Text(
              'Practice Another Question',
              style: GoogleFonts.manrope(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppTheme.accent500,
              side: const BorderSide(color: AppTheme.accent500),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildScoreCard(Map<String, dynamic> rating) {
    final overall = (rating['overall'] as num?)?.toDouble() ?? 0;
    final confidence = (rating['confidence'] as num?)?.toDouble() ?? 0;
    final clarity = (rating['clarity'] as num?)?.toDouble() ?? 0;
    final accuracy = (rating['accuracy'] as num?)?.toDouble() ?? 0;

    Color overallColor = overall >= 7
        ? AppTheme.success
        : overall >= 5
        ? AppTheme.warning
        : AppTheme.danger;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.primary700.withAlpha(15),
            AppTheme.accent500.withAlpha(15),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.primary700.withAlpha(40)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: overallColor.withAlpha(30),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.star_rounded, color: overallColor, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Overall Score',
                      style: GoogleFonts.manrope(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textColor,
                      ),
                    ),
                    Text(
                      '${overall.toStringAsFixed(1)} / 10',
                      style: GoogleFonts.manrope(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: overallColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _buildScoreBar('Confidence', confidence, AppTheme.primary700),
          const SizedBox(height: 12),
          _buildScoreBar('Speaking Clarity', clarity, AppTheme.accent500),
          const SizedBox(height: 12),
          _buildScoreBar('Accuracy', accuracy, AppTheme.success),
        ],
      ),
    );
  }

  Widget _buildScoreBar(String label, double score, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppTheme.textColor,
              ),
            ),
            Text(
              '${score.toStringAsFixed(1)}/10',
              style: GoogleFonts.manrope(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(100),
          child: LinearProgressIndicator(
            value: score / 10,
            backgroundColor: color.withAlpha(30),
            valueColor: AlwaysStoppedAnimation<Color>(color),
            minHeight: 8,
          ),
        ),
      ],
    );
  }

  Widget _buildFeedbackCard(Map<String, dynamic> rating) {
    final feedback = rating['feedback'] as String? ?? '';
    return _buildSectionCard(
      icon: Icons.lightbulb_rounded,
      title: 'AI Feedback',
      subtitle: 'Personalised for you',
      child: Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Text(
          feedback.isNotEmpty ? feedback : 'Good attempt! Keep practising.',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 13,
            color: AppTheme.textColor,
            height: 1.6,
          ),
        ),
      ),
    );
  }

  Widget _buildCorrectAnswerCard(Map<String, dynamic> rating) {
    final correctAnswer = rating['correct_answer'] as String? ?? '';
    if (correctAnswer.isEmpty) return const SizedBox.shrink();
    return _buildSectionCard(
      icon: Icons.check_circle_rounded,
      title: 'Reference Answer',
      subtitle: 'NCERT-based',
      child: Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Text(
          correctAnswer,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 13,
            color: AppTheme.textColor,
            height: 1.6,
          ),
        ),
      ),
    );
  }

  Widget _buildSendToTeacherCard(Map<String, dynamic> rating) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.successContainer,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.success.withAlpha(60)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppTheme.success.withAlpha(30),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.send_rounded,
              color: AppTheme.success,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Results Sent to Teacher',
                  style: GoogleFonts.manrope(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.onSuccessContainer,
                  ),
                ),
                Text(
                  'Your teacher can review your performance',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    color: AppTheme.onSuccessContainer,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNcertBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppTheme.accentContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.menu_book_rounded,
            color: AppTheme.accent500,
            size: 16,
          ),
          const SizedBox(width: 6),
          Text(
            'Questions based on NCERT Class X curriculum',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 11,
              color: AppTheme.onAccentContainer,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.outlineColor),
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
                child: Icon(icon, color: AppTheme.accent500, size: 18),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.manrope(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textColor,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      color: AppTheme.mutedColor,
                    ),
                  ),
                ],
              ),
            ],
          ),
          child,
        ],
      ),
    );
  }
}
