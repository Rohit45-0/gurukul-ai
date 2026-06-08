import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';
import 'package:video_player/video_player.dart';

import '../../core/app_export.dart';
import '../../services/audio_file_service.dart';
import '../../services/browser_speech_listener.dart';
import '../../services/learning_video_service.dart';
import '../../services/profile_service.dart';
import '../../services/student_learning_service.dart';

class LearningChatMessage {
  final String role;
  final String text;
  final String language;
  final PracticeRating? rating;
  final DateTime sentAt;

  const LearningChatMessage({
    required this.role,
    required this.text,
    required this.language,
    this.rating,
    required this.sentAt,
  });

  bool get isStudent => role == 'student';
}

class StudentLearningScreen extends StatefulWidget {
  const StudentLearningScreen({super.key});

  @override
  State<StudentLearningScreen> createState() => _StudentLearningScreenState();
}

class _StudentLearningScreenState extends State<StudentLearningScreen> {
  final LearningVideoService _videoService = LearningVideoService();
  final StudentLearningService _learningService = StudentLearningService();
  final BrowserSpeechListener _browserSpeech = BrowserSpeechListener();
  final AudioRecorder _recorder = AudioRecorder();
  final ScrollController _chatScrollController = ScrollController();

  AppUserProfile? _profile;
  StudentLearningProgress _progress = const StudentLearningProgress.empty();
  List<DailyLearningPrompt> _prompts = [];
  DailyLearningPrompt? _selectedPrompt;
  PracticeRating? _lastRating;
  String _lastTranscript = '';
  final List<LearningChatMessage> _chatMessages = [];
  String _sessionLanguage = 'Mixed';
  String _preferredLanguage = 'Mixed';

  List<LearningVideo> _videos = [];
  int _selectedTab = 0;
  String _selectedSubject = 'All';
  LearningVideo? _selectedVideo;
  VideoPlayerController? _controller;

  bool _isVideosLoading = true;
  bool _isPracticeLoading = true;
  bool _isPlayerLoading = false;
  bool _isRating = false;
  bool _isRecording = false;
  bool _isTutorThinking = false;
  bool _isMuted = false;
  String? _recordingPath;
  String? _listError;
  String? _playerError;
  Timer? _autoStopTimer;

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  @override
  void dispose() {
    _controller?.removeListener(_onPlayerTick);
    _controller?.dispose();
    _autoStopTimer?.cancel();
    _recorder.dispose();
    _chatScrollController.dispose();
    super.dispose();
  }

  List<String> get _subjects {
    final subjects = _videos.map((video) => video.subject).toSet().toList()
      ..sort();
    return ['All', ...subjects];
  }

  List<LearningVideo> get _filteredVideos {
    if (_selectedSubject == 'All') return _videos;
    return _videos
        .where((video) => video.subject == _selectedSubject)
        .toList(growable: false);
  }

  List<DailyLearningPrompt> get _newsPrompts =>
      _prompts.where((prompt) => prompt.isNews).toList(growable: false);

  Future<void> _loadAll() async {
    await Future.wait([_loadPractice(), _loadVideos()]);
  }

  Future<void> _loadPractice() async {
    setState(() => _isPracticeLoading = true);
    final profile = await ProfileService.profileForCurrentUser();
    final prompts = await _learningService.dailyPrompts(
      className: profile?.className ?? 'Student',
    );
    final progress = await _learningService.loadProgress(profile);
    if (!mounted) return;

    setState(() {
      _profile = profile;
      _prompts = prompts;
      _progress = progress;
      _selectedPrompt = prompts.isEmpty
          ? null
          : prompts.firstWhere(
              (prompt) => prompt.id == _selectedPrompt?.id,
              orElse: () => prompts.first,
            );
      _isPracticeLoading = false;
    });
  }

  Future<void> _loadVideos() async {
    setState(() {
      _isVideosLoading = true;
      _listError = null;
    });

    try {
      final videos = await _videoService.fetchVideos();
      if (!mounted) return;

      setState(() {
        _videos = videos;
        _selectedSubject = 'All';
        _isVideosLoading = false;
      });

      if (videos.isNotEmpty && _selectedVideo == null) {
        await _selectVideo(videos.first, autoplay: false);
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _videos = [];
          _selectedVideo = null;
          _isVideosLoading = false;
          _listError = error.toString();
        });
      }
    }
  }

  Future<void> _selectVideo(
    LearningVideo video, {
    bool autoplay = true,
  }) async {
    setState(() {
      _selectedVideo = video;
      _isPlayerLoading = true;
      _playerError = null;
    });

    final previousController = _controller;
    previousController?.removeListener(_onPlayerTick);
    _controller = null;
    await previousController?.dispose();

    try {
      final controller = VideoPlayerController.networkUrl(
        Uri.parse(video.videoUrl),
      );
      controller.addListener(_onPlayerTick);
      await controller.initialize();
      await controller.setVolume(_isMuted ? 0 : 1);

      if (!mounted) {
        await controller.dispose();
        return;
      }

      setState(() {
        _controller = controller;
        _isPlayerLoading = false;
      });

      if (autoplay) {
        await controller.play();
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _isPlayerLoading = false;
          _playerError =
              'This video could not be loaded. Check the bucket object URL and CORS settings.';
        });
      }
    }
  }

  void _onPlayerTick() {
    if (mounted) setState(() {});
  }

  Future<void> _togglePlay() async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;

    if (controller.value.isPlaying) {
      await controller.pause();
    } else {
      await controller.play();
    }
  }

  Future<void> _toggleMute() async {
    final controller = _controller;
    final nextMuted = !_isMuted;
    setState(() => _isMuted = nextMuted);
    await controller?.setVolume(nextMuted ? 0 : 1);
  }

  Future<bool> _requestMicPermission() async {
    if (kIsWeb) return true;
    final status = await Permission.microphone.request();
    return status.isGranted;
  }

  Future<void> _startTutorSession({bool refresh = false}) async {
    if (!refresh && _chatMessages.isNotEmpty) return;
    final language = _preferredLanguage;
    setState(() {
      _sessionLanguage = language;
      _chatMessages.clear();
      _lastRating = null;
      _lastTranscript = '';
      _isTutorThinking = true;
    });

    final fallback = _localWelcome(language);
    try {
      final welcome = await _learningService.tutorWelcome(
        focusPrompt: _selectedPrompt,
        preferredLanguage: language,
        className: _profile?.className ?? 'Student',
      );
      if (!mounted) return;
      setState(() {
        _chatMessages.add(
          LearningChatMessage(
            role: 'tutor',
            text: welcome.isEmpty ? fallback : welcome,
            language: language,
            sentAt: DateTime.now(),
          ),
        );
        _isTutorThinking = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _chatMessages.add(
          LearningChatMessage(
            role: 'tutor',
            text: fallback,
            language: language,
            sentAt: DateTime.now(),
          ),
        );
        _isTutorThinking = false;
      });
    }
    _scrollChatToBottom();
  }

  Future<void> _handleMicTap() async {
    if (_isRecording && kIsWeb) return;
    if (_isTutorThinking || _isRating) return;
    if (_isRecording && !kIsWeb) {
      await _finishMobileRecordingAndSend();
      return;
    }

    await _startTutorSession();
    if (kIsWeb) {
      await _listenInBrowser();
    } else {
      await _startMobileRecording();
    }
  }

  Future<void> _listenInBrowser() async {
    if (!_browserSpeech.isSupported) {
      _showToast(
        'Browser voice listening needs Chrome or Edge with mic permission.',
        AppTheme.warning,
      );
      return;
    }

    setState(() {
      _isRecording = true;
      _lastRating = null;
      _lastTranscript = '';
    });

    try {
      final result = await _browserSpeech.listen(
        languageCodes: _speechLanguageCodes(),
      );
      if (!mounted) return;
      setState(() => _isRecording = false);

      final transcript = result?.transcript.trim() ?? '';
      if (transcript.isEmpty) {
        _showToast('I could not hear that clearly. Please try again.', AppTheme.warning);
        return;
      }
      await _sendStudentTurn(
        transcript,
        language: _languageNameFromCode(result?.languageCode ?? ''),
      );
    } catch (_) {
      if (mounted) {
        setState(() => _isRecording = false);
        _showToast('Could not listen to the microphone.', AppTheme.danger);
      }
    }
  }

  Future<void> _startMobileRecording() async {
    final hasPermission = await _requestMicPermission();
    if (!hasPermission) {
      _showToast('Microphone permission is required.', AppTheme.danger);
      return;
    }

    try {
      final path = await createRecordingPath('learning_answer');
      await _recorder.start(const RecordConfig(), path: path);
      setState(() {
        _recordingPath = path;
        _isRecording = true;
        _lastRating = null;
        _lastTranscript = '';
      });
      _autoStopTimer?.cancel();
      _autoStopTimer = Timer(const Duration(seconds: 10), () {
        if (mounted && _isRecording) _finishMobileRecordingAndSend();
      });
    } catch (_) {
      _showToast('Could not start recording.', AppTheme.danger);
    }
  }

  Future<void> _finishMobileRecordingAndSend() async {
    _autoStopTimer?.cancel();
    try {
      final path = await _recorder.stop();
      setState(() {
        _isRecording = false;
        _recordingPath = path ?? _recordingPath;
      });

      final recordingPath = _recordingPath;
      if (recordingPath == null) return;

      setState(() => _isRating = true);
      final bytes = await readRecordingBytes(recordingPath);
      if (bytes.isEmpty) {
        _showToast('Recording was empty. Please try again.', AppTheme.warning);
        return;
      }

      final transcript = await _learningService.transcribeLearningAudio(
        bytes,
        recordingFileName(recordingPath),
      );
      if (transcript.trim().isEmpty) {
        _showToast('AI could not understand the audio.', AppTheme.warning);
        return;
      }

      await _sendStudentTurn(transcript, language: 'Spoken');
    } catch (_) {
      setState(() => _isRecording = false);
      _showToast('Could not process the recording.', AppTheme.danger);
    } finally {
      if (mounted) {
        setState(() {
          _isRating = false;
          _recordingPath = null;
        });
      }
    }
  }

  Future<void> _sendStudentTurn(
    String transcript, {
    required String language,
  }) async {
    final cleanTranscript = transcript.trim();
    if (cleanTranscript.isEmpty) return;

    final history = [
      ..._chatMessages.map(
        (message) => {
          'role': message.isStudent ? 'student' : 'tutor',
          'content': message.text,
        },
      ),
      {'role': 'student', 'content': cleanTranscript},
    ];

    setState(() {
      _chatMessages.add(
        LearningChatMessage(
          role: 'student',
          text: cleanTranscript,
          language: language,
          sentAt: DateTime.now(),
        ),
      );
      _lastTranscript = cleanTranscript;
      _isTutorThinking = true;
    });
    _scrollChatToBottom();

    try {
      final tutorResponse = await _learningService.continueTutorConversation(
        studentText: cleanTranscript,
        conversation: history.length > 8
            ? history.sublist(history.length - 8)
            : history,
        focusPrompt: _selectedPrompt,
        preferredLanguage: _sessionLanguage,
        className: _profile?.className ?? 'Student',
      );
      final progress = await _learningService.recordAttempt(
        profile: _profile,
        prompt: _selectedPrompt ?? _conversationPrompt(),
        transcript: cleanTranscript,
        rating: tutorResponse.rating,
        current: _progress,
      );

      if (!mounted) return;
      setState(() {
        _chatMessages.add(
          LearningChatMessage(
            role: 'tutor',
            text: tutorResponse.reply,
            language: tutorResponse.language,
            rating: tutorResponse.rating,
            sentAt: DateTime.now(),
          ),
        );
        _lastRating = tutorResponse.rating;
        _progress = progress;
        _isTutorThinking = false;
      });
      _scrollChatToBottom();
    } catch (_) {
      if (mounted) {
        setState(() => _isTutorThinking = false);
        _showToast('AI tutor could not reply right now.', AppTheme.danger);
      }
    }
  }

  void _selectPrompt(DailyLearningPrompt prompt) {
    setState(() {
      _selectedPrompt = prompt;
      _lastRating = null;
      _lastTranscript = '';
      _recordingPath = null;
      _chatMessages.clear();
      _isTutorThinking = false;
    });
  }

  String _localWelcome(String language) {
    if (language == 'Marathi') {
      return 'Namaskar! Aaj apan bolun shiknar aahot. Mic tap kara ani mala kontahi prashna vichara.';
    }
    if (language == 'Hindi') {
      return 'Namaste! Aaj hum bolkar practice karenge. Mic tap kijiye aur mujhse koi bhi question poochiye.';
    }
    if (language == 'Mixed') {
      return 'Hi! Aaj hum English, Hindi aur Marathi mix karke practice karenge. Tap the mic and ask me anything.';
    }
    return 'Hi! I am your learning buddy. Tap the mic and ask me any question.';
  }

  List<String> _speechLanguageCodes() {
    final codes = switch (_preferredLanguage) {
      'Hindi' => ['hi-IN'],
      'Marathi' => ['mr-IN'],
      'English' => ['en-IN'],
      _ => ['en-IN', 'hi-IN', 'mr-IN'],
    };
    return codes;
  }

  String _languageNameFromCode(String code) {
    if (code.startsWith('hi')) return 'Hindi';
    if (code.startsWith('mr')) return 'Marathi';
    if (code.startsWith('en')) return 'English';
    return _preferredLanguage;
  }

  void _selectPreferredLanguage(String language) {
    if (_isRecording || _isTutorThinking || _isRating) return;
    setState(() {
      _preferredLanguage = language;
      _sessionLanguage = language;
      _chatMessages.clear();
      _lastRating = null;
      _lastTranscript = '';
      _recordingPath = null;
    });
  }

  DailyLearningPrompt _conversationPrompt() {
    return DailyLearningPrompt(
      id: 'conversation-${DateTime.now().toIso8601String()}',
      title: 'AI Tutor Session',
      statement: 'Student practised a spoken AI tutor conversation.',
      category: 'Conversation',
      difficulty: 'Mixed',
    );
  }

  void _scrollChatToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_chatScrollController.hasClients) return;
      _chatScrollController.animateTo(
        _chatScrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOut,
      );
    });
  }

  void _showToast(String message, Color color) {
    Fluttertoast.showToast(msg: message, backgroundColor: color);
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    final hours = duration.inHours;
    if (hours > 0) return '$hours:$minutes:$seconds';
    return '$minutes:$seconds';
  }

  String _formatMeta(LearningVideo video) {
    final parts = <String>[video.subject];
    if (video.durationLabel != null && video.durationLabel!.isNotEmpty) {
      parts.add(video.durationLabel!);
    }
    if (video.sizeBytes != null && video.sizeBytes! > 0) {
      final sizeMb = video.sizeBytes! / (1024 * 1024);
      parts.add('${sizeMb.toStringAsFixed(1)} MB');
    }
    return parts.join(' - ');
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = _isPracticeLoading && _isVideosLoading;
    return Scaffold(
      backgroundColor: AppTheme.bgColor,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _buildBody(),
            ),
          ],
        ),
      ),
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
                  'Learning Videos',
                  style: GoogleFonts.manrope(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textColor,
                  ),
                ),
                Text(
                  'Video lessons plus a Learn & Repeat tab',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    color: AppTheme.mutedColor,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _loadAll,
            color: AppTheme.mutedColor,
            tooltip: 'Refresh learning',
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    return RefreshIndicator(
      onRefresh: _loadAll,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          _buildTabs(),
          const SizedBox(height: 14),
          if (_selectedTab == 0) _buildVideosTab() else _buildRepeatTab(),
        ],
      ),
    );
  }

  Widget _buildTabs() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppTheme.surfaceVariantColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.outlineColor),
      ),
      child: Row(
        children: [
          _tabButton(
            index: 0,
            icon: Icons.ondemand_video_rounded,
            label: 'Learning Videos',
          ),
          _tabButton(
            index: 1,
            icon: Icons.record_voice_over_rounded,
            label: 'Learn & Repeat',
          ),
        ],
      ),
    );
  }

  Widget _tabButton({
    required int index,
    required IconData icon,
    required String label,
  }) {
    final isActive = _selectedTab == index;
    return Expanded(
      child: InkWell(
        onTap: () {
          setState(() => _selectedTab = index);
        },
        borderRadius: BorderRadius.circular(9),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 11),
          decoration: BoxDecoration(
            color: isActive ? AppTheme.surfaceColor : Colors.transparent,
            borderRadius: BorderRadius.circular(9),
            boxShadow: isActive
                ? [
                    BoxShadow(
                      color: Colors.black.withAlpha(12),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 17,
                color: isActive ? AppTheme.primary700 : AppTheme.mutedColor,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.manrope(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: isActive ? AppTheme.primary700 : AppTheme.mutedColor,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildVideosTab() {
    if (_isVideosLoading) {
      return LoadingSkeletonWidget(height: 240, borderRadius: 16);
    }
    if (_listError != null) return _buildVideoErrorPanel();
    if (_videos.isEmpty) return _buildNoVideosPanel();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('AWS Video Library', Icons.ondemand_video_rounded),
        const SizedBox(height: 10),
        _buildPlayer(),
        const SizedBox(height: 14),
        _buildSubjectFilter(),
        const SizedBox(height: 12),
        ..._filteredVideos.map(_buildVideoTile),
      ],
    );
  }

  Widget _buildRepeatTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildProgressPanel(),
        const SizedBox(height: 12),
        if (_isPracticeLoading)
          LoadingSkeletonWidget(height: 260, borderRadius: 16)
        else
          _buildReadRepeatPanel(),
        const SizedBox(height: 12),
        _buildDailyNewsPanel(),
      ],
    );
  }

  Widget _buildProgressPanel() {
    final badges = _progress.badges.take(3).toList(growable: false);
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
          Row(
            children: [
              _statPill(
                icon: Icons.local_fire_department_rounded,
                value: '${_progress.streakCount}',
                label: 'Streak',
                color: AppTheme.warning,
              ),
              const SizedBox(width: 8),
              _statPill(
                icon: Icons.star_rounded,
                value: _progress.bestScore.toStringAsFixed(1),
                label: 'Best',
                color: AppTheme.success,
              ),
              const SizedBox(width: 8),
              _statPill(
                icon: Icons.bolt_rounded,
                value: '${_progress.xpPoints}',
                label: 'XP',
                color: AppTheme.accent500,
              ),
            ],
          ),
          if (badges.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: badges
                  .map(
                    (badge) => _badgeChip(
                      icon: _iconForBadge(badge.iconName),
                      label: badge.label,
                    ),
                  )
                  .toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _statPill({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: color.withAlpha(22),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 19),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.manrope(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.textColor,
                    ),
                  ),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 10,
                      color: AppTheme.mutedColor,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReadRepeatPanel() {
    final prompt = _selectedPrompt;
    final chatHeight = min(
      380.0,
      max(280.0, MediaQuery.of(context).size.height * 0.42),
    );

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.accent500.withAlpha(55)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(12),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: AppTheme.accentContainer,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: const Icon(
                  Icons.psychology_alt_rounded,
                  color: AppTheme.accent500,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            'AI Learning Buddy',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.manrope(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.textColor,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        _smallTag(_sessionLanguage, AppTheme.danger),
                      ],
                    ),
                    Text(
                      'Question-answer practice with voice',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        color: AppTheme.mutedColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _buildLanguageSelector(),
          const SizedBox(height: 12),
          if (_prompts.isNotEmpty) _buildPromptChips(),
          if (prompt != null) ...[
            const SizedBox(height: 12),
            _buildFocusPrompt(prompt),
          ],
          const SizedBox(height: 14),
          _buildChatWindow(chatHeight),
          const SizedBox(height: 16),
          _buildMicControl(),
          if (_lastRating != null) ...[
            const SizedBox(height: 14),
            _buildRatingPanel(_lastRating!),
          ],
        ],
      ),
    );
  }

  Widget _buildFocusPrompt(DailyLearningPrompt prompt) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.primaryContainer.withAlpha(80),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.primary700.withAlpha(40)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.lightbulb_outline_rounded,
            color: AppTheme.primary700,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  prompt.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.manrope(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.primary700,
                  ),
                ),
                Text(
                  prompt.statement,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    color: AppTheme.textColor,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLanguageSelector() {
    const languages = [
      ('Mixed', Icons.translate_rounded),
      ('English', Icons.language_rounded),
      ('Hindi', Icons.record_voice_over_rounded),
      ('Marathi', Icons.forum_rounded),
    ];
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.surfaceVariantColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.outlineColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.language_rounded,
                color: AppTheme.primary700,
                size: 18,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Preferred language',
                  style: GoogleFonts.manrope(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textColor,
                  ),
                ),
              ),
              if (_chatMessages.isNotEmpty)
                TextButton.icon(
                  onPressed: (_isRecording || _isTutorThinking || _isRating)
                      ? null
                      : () => _selectPreferredLanguage(_preferredLanguage),
                  icon: const Icon(Icons.refresh_rounded, size: 16),
                  label: const Text('New'),
                  style: TextButton.styleFrom(
                    foregroundColor: AppTheme.primary700,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    visualDensity: VisualDensity.compact,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: languages.map((item) {
              final isActive = item.$1 == _preferredLanguage;
              return ChoiceChip(
                selected: isActive,
                onSelected: (_) => _selectPreferredLanguage(item.$1),
                avatar: Icon(
                  item.$2,
                  size: 16,
                  color: isActive ? Colors.white : AppTheme.primary700,
                ),
                label: Text(item.$1),
                selectedColor: AppTheme.primary700,
                backgroundColor: AppTheme.surfaceColor,
                side: BorderSide(
                  color: isActive
                      ? AppTheme.primary700
                      : AppTheme.outlineColor,
                ),
                labelStyle: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: isActive ? Colors.white : AppTheme.textColor,
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildChatWindow(double height) {
    final itemCount = _chatMessages.length + (_isTutorThinking ? 1 : 0);
    return Container(
      height: height,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.surfaceVariantColor.withAlpha(155),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.outlineColor),
      ),
      child: itemCount == 0
          ? _buildConversationStartState()
          : ListView.builder(
              controller: _chatScrollController,
              physics: const BouncingScrollPhysics(),
              itemCount: itemCount,
              itemBuilder: (context, index) {
                if (index >= _chatMessages.length) {
                  return _buildTutorThinkingBubble();
                }
                return _buildChatBubble(_chatMessages[index]);
              },
            ),
    );
  }

  Widget _buildConversationStartState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: AppTheme.accentContainer,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.mic_rounded,
              color: AppTheme.accent500,
              size: 24,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            '$_preferredLanguage session ready',
            textAlign: TextAlign.center,
            style: GoogleFonts.manrope(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: AppTheme.textColor,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Tap the mic to begin',
            textAlign: TextAlign.center,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              color: AppTheme.mutedColor,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChatBubble(LearningChatMessage message) {
    final isStudent = message.isStudent;
    final bubbleColor = isStudent ? AppTheme.primary700 : AppTheme.surfaceColor;
    final textColor = isStudent ? Colors.white : AppTheme.textColor;
    final width = MediaQuery.of(context).size.width;

    return Align(
      alignment: isStudent ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: width * 0.72),
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.fromLTRB(13, 10, 13, 11),
          decoration: BoxDecoration(
            color: bubbleColor,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(14),
              topRight: const Radius.circular(14),
              bottomLeft: Radius.circular(isStudent ? 14 : 4),
              bottomRight: Radius.circular(isStudent ? 4 : 14),
            ),
            border: isStudent
                ? null
                : Border.all(color: AppTheme.outlineColor.withAlpha(160)),
          ),
          child: Column(
            crossAxisAlignment:
                isStudent ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            children: [
              Text(
                message.text,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  color: textColor,
                  height: 1.42,
                  fontWeight: isStudent ? FontWeight.w700 : FontWeight.w600,
                ),
              ),
              if (message.rating != null) ...[
                const SizedBox(height: 7),
                _miniScoreChip(message.rating!.overall),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTutorThinkingBubble() {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
        decoration: BoxDecoration(
          color: AppTheme.surfaceColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppTheme.outlineColor.withAlpha(160)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            const SizedBox(width: 8),
            Text(
              'AI is thinking...',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppTheme.mutedColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMicControl() {
    final listening = _isRecording;
    final busy = _isTutorThinking || _isRating;
    final canTap = !busy && !(kIsWeb && listening);
    final color = listening
        ? AppTheme.danger
        : busy
        ? AppTheme.mutedColor
        : AppTheme.accent500;
    final label = _isRating
        ? 'Transcribing...'
        : _isTutorThinking
        ? 'AI is replying...'
        : listening
        ? (kIsWeb ? 'Listening...' : 'Listening... tap to finish')
        : 'Tap mic and speak';

    return Column(
      children: [
        Center(
          child: GestureDetector(
            onTap: canTap ? _handleMicTap : null,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: listening ? 112 : 104,
              height: listening ? 112 : 104,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: color.withAlpha(listening ? 90 : 58),
                    blurRadius: listening ? 24 : 18,
                    spreadRadius: listening ? 5 : 2,
                  ),
                ],
              ),
              child: Icon(
                listening && !kIsWeb ? Icons.stop_rounded : Icons.mic_rounded,
                color: Colors.white,
                size: 46,
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          label,
          textAlign: TextAlign.center,
          style: GoogleFonts.manrope(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: listening ? AppTheme.danger : AppTheme.textColor,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'English / Hindi / Marathi',
          textAlign: TextAlign.center,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 11,
            color: AppTheme.mutedColor,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _miniScoreChip(double score) {
    final color = score >= 8
        ? AppTheme.success
        : score >= 6
        ? AppTheme.warning
        : AppTheme.danger;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlpha(28),
        borderRadius: BorderRadius.circular(100),
      ),
      child: Text(
        'Score ${score.toStringAsFixed(1)}',
        style: GoogleFonts.plusJakartaSans(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          color: color,
        ),
      ),
    );
  }

  Widget _buildPromptChips() {
    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _prompts.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final prompt = _prompts[index];
          final isActive = prompt.id == _selectedPrompt?.id;
          return ChoiceChip(
            selected: isActive,
            label: Text(prompt.isNews ? 'News' : prompt.category),
            avatar: Icon(
              prompt.isNews ? Icons.public_rounded : Icons.school_outlined,
              size: 16,
              color: isActive ? Colors.white : AppTheme.mutedColor,
            ),
            onSelected: (_) => _selectPrompt(prompt),
            selectedColor: AppTheme.primary700,
            backgroundColor: AppTheme.surfaceVariantColor,
            side: BorderSide.none,
            labelStyle: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: isActive ? Colors.white : AppTheme.textColor,
            ),
          );
        },
      ),
    );
  }

  Widget _buildRatingPanel(PracticeRating rating) {
    final color = rating.overall >= 8
        ? AppTheme.success
        : rating.overall >= 6
        ? AppTheme.warning
        : AppTheme.danger;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withAlpha(18),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withAlpha(75)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.workspace_premium_rounded, color: color, size: 24),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Score ${rating.overall.toStringAsFixed(1)} / 10',
                  style: GoogleFonts.manrope(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _scoreBar('Confidence', rating.confidence, AppTheme.primary700),
          const SizedBox(height: 8),
          _scoreBar('Clarity', rating.clarity, AppTheme.accent500),
          const SizedBox(height: 8),
          _scoreBar('Accuracy', rating.accuracy, AppTheme.success),
          const SizedBox(height: 12),
          Text(
            rating.feedback,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              color: AppTheme.textColor,
              height: 1.45,
            ),
          ),
          if (_lastTranscript.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              'AI heard: $_lastTranscript',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11,
                color: AppTheme.mutedColor,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _scoreBar(String label, double score, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textColor,
                ),
              ),
            ),
            Text(
              score.toStringAsFixed(1),
              style: GoogleFonts.manrope(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        ClipRRect(
          borderRadius: BorderRadius.circular(100),
          child: LinearProgressIndicator(
            value: (score / 10).clamp(0.0, 1.0).toDouble(),
            minHeight: 7,
            backgroundColor: color.withAlpha(30),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }

  Widget _buildDailyNewsPanel() {
    final news = _newsPrompts;
    if (news.isEmpty) return const SizedBox.shrink();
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
          _sectionTitle('Daily Knowledge', Icons.public_rounded),
          const SizedBox(height: 10),
          ...news.take(3).map(
                (prompt) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: InkWell(
                    onTap: () => _selectPrompt(prompt),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceVariantColor,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.newspaper_rounded,
                            color: AppTheme.primary700,
                            size: 19,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  prompt.statement,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.textColor,
                                  ),
                                ),
                                if (prompt.sourceName != null)
                                  Text(
                                    prompt.sourceName!,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 10,
                                      color: AppTheme.mutedColor,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppTheme.primary700),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            style: GoogleFonts.manrope(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: AppTheme.textColor,
            ),
          ),
        ),
      ],
    );
  }

  Widget _smallTag(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withAlpha(24),
        borderRadius: BorderRadius.circular(100),
      ),
      child: Text(
        label,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 9,
          fontWeight: FontWeight.w800,
          color: color,
        ),
      ),
    );
  }

  Widget _badgeChip({required IconData icon, required String label}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: AppTheme.warningContainer,
        borderRadius: BorderRadius.circular(100),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppTheme.onWarningContainer),
          const SizedBox(width: 5),
          Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: AppTheme.onWarningContainer,
            ),
          ),
        ],
      ),
    );
  }

  IconData _iconForBadge(String iconName) {
    switch (iconName) {
      case 'record_voice_over':
        return Icons.record_voice_over_rounded;
      case 'workspace_premium':
        return Icons.workspace_premium_rounded;
      case 'local_fire_department':
        return Icons.local_fire_department_rounded;
      case 'military_tech':
        return Icons.military_tech_rounded;
      case 'public':
        return Icons.public_rounded;
      default:
        return Icons.emoji_events_rounded;
    }
  }

  Widget _buildVideoErrorPanel() {
    return _emptyPanel(
      icon: Icons.video_library_outlined,
      title: 'Videos are not available',
      description: _listError!,
      ctaLabel: 'Retry',
      onCta: _loadVideos,
    );
  }

  Widget _buildNoVideosPanel() {
    return _emptyPanel(
      icon: Icons.ondemand_video_outlined,
      title: 'No learning videos found',
      description: 'Upload videos to the configured AWS bucket and refresh.',
      ctaLabel: 'Refresh',
      onCta: _loadVideos,
    );
  }

  Widget _emptyPanel({
    required IconData icon,
    required String title,
    required String description,
    String? ctaLabel,
    VoidCallback? onCta,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.outlineColor),
      ),
      child: Column(
        children: [
          Icon(icon, color: AppTheme.mutedColor, size: 32),
          const SizedBox(height: 8),
          Text(
            title,
            textAlign: TextAlign.center,
            style: GoogleFonts.manrope(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: AppTheme.textColor,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            description,
            textAlign: TextAlign.center,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              color: AppTheme.mutedColor,
              height: 1.4,
            ),
          ),
          if (ctaLabel != null && onCta != null) ...[
            const SizedBox(height: 12),
            ElevatedButton(onPressed: onCta, child: Text(ctaLabel)),
          ],
        ],
      ),
    );
  }

  Widget _buildPlayer() {
    final controller = _controller;
    final selectedVideo = _selectedVideo;
    final isReady = controller != null && controller.value.isInitialized;

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.outlineColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(12),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ColoredBox(
                    color: Colors.black,
                    child: isReady
                        ? FittedBox(
                            fit: BoxFit.contain,
                            child: SizedBox(
                              width: controller.value.size.width,
                              height: controller.value.size.height,
                              child: VideoPlayer(controller),
                            ),
                          )
                        : _buildPlayerPlaceholder(),
                  ),
                  if (_isPlayerLoading)
                    const Center(
                      child: CircularProgressIndicator(color: Colors.white),
                    ),
                  if (_playerError != null) _buildPlayerError(),
                  if (isReady) _buildControls(controller),
                ],
              ),
            ),
          ),
          if (selectedVideo != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    selectedVideo.title,
                    style: GoogleFonts.manrope(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.textColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _formatMeta(selectedVideo),
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      color: AppTheme.accent500,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    selectedVideo.description,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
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

  Widget _buildPlayerPlaceholder() {
    final selectedVideo = _selectedVideo;
    if (selectedVideo?.thumbnailUrl != null) {
      return CustomImageWidget(
        imageUrl: selectedVideo!.thumbnailUrl!,
        width: double.infinity,
        height: double.infinity,
        fit: BoxFit.cover,
      );
    }

    return Center(
      child: Icon(
        Icons.ondemand_video_rounded,
        color: Colors.white.withAlpha(180),
        size: 52,
      ),
    );
  }

  Widget _buildPlayerError() {
    return Container(
      color: Colors.black.withAlpha(210),
      padding: const EdgeInsets.all(18),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline_rounded, color: Colors.white, size: 30),
          const SizedBox(height: 10),
          Text(
            _playerError!,
            textAlign: TextAlign.center,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              color: Colors.white,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildControls(VideoPlayerController controller) {
    final position = controller.value.position;
    final duration = controller.value.duration;

    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      child: Container(
        padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.transparent, Colors.black.withAlpha(210)],
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            VideoProgressIndicator(
              controller,
              allowScrubbing: true,
              colors: const VideoProgressColors(
                playedColor: AppTheme.accent500,
                bufferedColor: Colors.white54,
                backgroundColor: Colors.white24,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                IconButton(
                  onPressed: _togglePlay,
                  icon: Icon(
                    controller.value.isPlaying
                        ? Icons.pause_rounded
                        : Icons.play_arrow_rounded,
                    color: Colors.white,
                  ),
                  tooltip: controller.value.isPlaying ? 'Pause' : 'Play',
                ),
                Text(
                  '${_formatDuration(position)} / ${_formatDuration(duration)}',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: _toggleMute,
                  icon: Icon(
                    _isMuted
                        ? Icons.volume_off_rounded
                        : Icons.volume_up_rounded,
                    color: Colors.white,
                  ),
                  tooltip: _isMuted ? 'Unmute' : 'Mute',
                ),
                IconButton(
                  onPressed: _selectedVideo == null
                      ? null
                      : () => _selectVideo(_selectedVideo!),
                  icon: const Icon(Icons.replay_rounded, color: Colors.white),
                  tooltip: 'Replay',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubjectFilter() {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _subjects.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final subject = _subjects[index];
          final isActive = subject == _selectedSubject;
          return FilterChip(
            label: Text(subject),
            selected: isActive,
            onSelected: (_) => setState(() => _selectedSubject = subject),
            backgroundColor: AppTheme.surfaceVariantColor,
            selectedColor: AppTheme.accentContainer,
            side: BorderSide.none,
            labelStyle: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
              color: isActive ? AppTheme.accent500 : AppTheme.mutedColor,
            ),
          );
        },
      ),
    );
  }

  Widget _buildVideoTile(LearningVideo video) {
    final isSelected = _selectedVideo?.id == video.id;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _selectVideo(video),
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isSelected
                  ? AppTheme.accentContainer.withAlpha(90)
                  : AppTheme.surfaceColor,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isSelected
                    ? AppTheme.accent500.withAlpha(90)
                    : AppTheme.outlineColor,
              ),
            ),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: SizedBox(
                    width: 92,
                    height: 58,
                    child: video.thumbnailUrl != null
                        ? CustomImageWidget(
                            imageUrl: video.thumbnailUrl!,
                            width: 92,
                            height: 58,
                            fit: BoxFit.cover,
                          )
                        : ColoredBox(
                            color: AppTheme.primaryContainer,
                            child: Icon(
                              Icons.play_circle_outline_rounded,
                              color: AppTheme.primary700,
                              size: 30,
                            ),
                          ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        video.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.manrope(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.textColor,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _formatMeta(video),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          color: AppTheme.mutedColor,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  isSelected
                      ? Icons.check_circle_rounded
                      : Icons.chevron_right_rounded,
                  color: isSelected ? AppTheme.accent500 : AppTheme.mutedColor,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
