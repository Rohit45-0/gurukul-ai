import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/services/aiIntegrations/chat_completion_service.dart';
import '../core/services/aiIntegrations/speech_to_text_service.dart';
import 'profile_service.dart';
import 'supabase_service.dart';

class DailyLearningPrompt {
  final String id;
  final String title;
  final String statement;
  final String category;
  final String difficulty;
  final String? sourceName;
  final String? sourceUrl;
  final bool isNews;

  const DailyLearningPrompt({
    required this.id,
    required this.title,
    required this.statement,
    required this.category,
    required this.difficulty,
    this.sourceName,
    this.sourceUrl,
    this.isNews = false,
  });
}

class PracticeRating {
  final double confidence;
  final double clarity;
  final double accuracy;
  final double overall;
  final String feedback;
  final String nextTip;

  const PracticeRating({
    required this.confidence,
    required this.clarity,
    required this.accuracy,
    required this.overall,
    required this.feedback,
    required this.nextTip,
  });

  Map<String, dynamic> toJson() => {
    'confidence': confidence,
    'clarity': clarity,
    'accuracy': accuracy,
    'overall': overall,
    'feedback': feedback,
    'nextTip': nextTip,
  };
}

class LearningTutorResponse {
  final String reply;
  final String language;
  final PracticeRating rating;

  const LearningTutorResponse({
    required this.reply,
    required this.language,
    required this.rating,
  });
}

class LearningBadge {
  final String id;
  final String label;
  final String description;
  final String iconName;

  const LearningBadge({
    required this.id,
    required this.label,
    required this.description,
    required this.iconName,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'label': label,
    'description': description,
    'iconName': iconName,
  };

  static LearningBadge fromJson(Map<String, dynamic> json) {
    return LearningBadge(
      id: json['id']?.toString() ?? '',
      label: json['label']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      iconName: json['iconName']?.toString() ?? 'emoji_events',
    );
  }
}

class StudentLearningProgress {
  final int streakCount;
  final double bestScore;
  final int totalAttempts;
  final int xpPoints;
  final DateTime? lastPracticedOn;
  final List<LearningBadge> badges;

  const StudentLearningProgress({
    required this.streakCount,
    required this.bestScore,
    required this.totalAttempts,
    required this.xpPoints,
    required this.lastPracticedOn,
    required this.badges,
  });

  const StudentLearningProgress.empty()
    : streakCount = 0,
      bestScore = 0,
      totalAttempts = 0,
      xpPoints = 0,
      lastPracticedOn = null,
      badges = const <LearningBadge>[];

  StudentLearningProgress copyWith({
    int? streakCount,
    double? bestScore,
    int? totalAttempts,
    int? xpPoints,
    DateTime? lastPracticedOn,
    List<LearningBadge>? badges,
  }) {
    return StudentLearningProgress(
      streakCount: streakCount ?? this.streakCount,
      bestScore: bestScore ?? this.bestScore,
      totalAttempts: totalAttempts ?? this.totalAttempts,
      xpPoints: xpPoints ?? this.xpPoints,
      lastPracticedOn: lastPracticedOn ?? this.lastPracticedOn,
      badges: badges ?? this.badges,
    );
  }

  Map<String, dynamic> toJson() => {
    'streakCount': streakCount,
    'bestScore': bestScore,
    'totalAttempts': totalAttempts,
    'xpPoints': xpPoints,
    'lastPracticedOn': _dateKey(lastPracticedOn),
    'badges': badges.map((badge) => badge.toJson()).toList(),
  };

  static StudentLearningProgress fromJson(Map<String, dynamic>? json) {
    if (json == null) return const StudentLearningProgress.empty();
    final rawBadges = json['badges'];
    return StudentLearningProgress(
      streakCount: (json['streakCount'] as num?)?.toInt() ?? 0,
      bestScore: (json['bestScore'] as num?)?.toDouble() ?? 0,
      totalAttempts: (json['totalAttempts'] as num?)?.toInt() ?? 0,
      xpPoints: (json['xpPoints'] as num?)?.toInt() ?? 0,
      lastPracticedOn: DateTime.tryParse(
        json['lastPracticedOn']?.toString() ?? '',
      ),
      badges: rawBadges is List
          ? rawBadges
                .whereType<Map>()
                .map(
                  (item) =>
                      LearningBadge.fromJson(Map<String, dynamic>.from(item)),
                )
                .where((badge) => badge.id.isNotEmpty)
                .toList(growable: false)
          : const [],
    );
  }

  static StudentLearningProgress fromSupabaseRow(Map<String, dynamic>? row) {
    if (row == null) return const StudentLearningProgress.empty();
    return StudentLearningProgress(
      streakCount: (row['streak_count'] as num?)?.toInt() ?? 0,
      bestScore: (row['best_score'] as num?)?.toDouble() ?? 0,
      totalAttempts: (row['total_attempts'] as num?)?.toInt() ?? 0,
      xpPoints: (row['xp_points'] as num?)?.toInt() ?? 0,
      lastPracticedOn: DateTime.tryParse(
        row['last_practiced_on']?.toString() ?? '',
      ),
      badges: _decodeBadges(row['badges']),
    );
  }

  Map<String, dynamic> toSupabaseRow(String email) => {
    'email': email,
    'streak_count': streakCount,
    'best_score': bestScore,
    'total_attempts': totalAttempts,
    'xp_points': xpPoints,
    'last_practiced_on': _dateKey(lastPracticedOn),
    'badges': badges.map((badge) => badge.toJson()).toList(),
    'updated_at': DateTime.now().toUtc().toIso8601String(),
  };

  static List<LearningBadge> _decodeBadges(Object? value) {
    final decoded = value is String ? jsonDecode(value) : value;
    if (decoded is! List) return const [];
    return decoded
        .whereType<Map>()
        .map((item) => LearningBadge.fromJson(Map<String, dynamic>.from(item)))
        .where((badge) => badge.id.isNotEmpty)
        .toList(growable: false);
  }
}

class StudentLearningService {
  StudentLearningService({Dio? dio}) : _dio = dio ?? Dio();

  final Dio _dio;

  static const String _newsEndpoint = String.fromEnvironment(
    'DAILY_LEARNING_NEWS_ENDPOINT',
    defaultValue: '/api/daily-learning-news',
  );
  static const String _localProgressPrefix =
      'teacherdesk_student_learning_progress_';

  static SupabaseClient get _client => Supabase.instance.client;

  Future<List<DailyLearningPrompt>> dailyPrompts({
    required String className,
  }) async {
    final today = DateTime.now();
    final prompts = <DailyLearningPrompt>[
      ..._basePromptsForDate(today, className),
    ];

    try {
      prompts.addAll(await _newsPrompts(today));
    } catch (_) {}

    return prompts;
  }

  Future<StudentLearningProgress> loadProgress(AppUserProfile? profile) async {
    final email = profile?.email.trim().toLowerCase() ?? '';
    final local = await _loadLocalProgress(email);
    if (email.isEmpty || !SupabaseService.isInitialized) return local;

    try {
      final row = await _client
          .from('student_learning_progress')
          .select()
          .eq('email', email)
          .maybeSingle();
      final remote = StudentLearningProgress.fromSupabaseRow(row);
      await _saveLocalProgress(email, remote);
      return remote;
    } catch (_) {
      return local;
    }
  }

  Future<StudentLearningProgress> recordAttempt({
    required AppUserProfile? profile,
    required DailyLearningPrompt prompt,
    required String transcript,
    required PracticeRating rating,
    required StudentLearningProgress current,
  }) async {
    final today = DateTime.now();
    final todayKey = _dateKey(today);
    final lastKey = _dateKey(current.lastPracticedOn);
    final yesterdayKey = _dateKey(today.subtract(const Duration(days: 1)));

    final nextStreak = lastKey == todayKey
        ? max(1, current.streakCount)
        : lastKey == yesterdayKey
        ? current.streakCount + 1
        : 1;
    final nextAttempts = current.totalAttempts + 1;
    final nextBadges = _earnedBadges(
      existing: current.badges,
      streak: nextStreak,
      attempts: nextAttempts,
      score: rating.overall,
      prompt: prompt,
    );
    final next = current.copyWith(
      streakCount: nextStreak,
      bestScore: max(current.bestScore, rating.overall),
      totalAttempts: nextAttempts,
      xpPoints: current.xpPoints + max(5, (rating.overall * 10).round()),
      lastPracticedOn: DateTime(today.year, today.month, today.day),
      badges: nextBadges,
    );

    final email = profile?.email.trim().toLowerCase() ?? '';
    await _saveLocalProgress(email, next);

    if (email.isNotEmpty && SupabaseService.isInitialized) {
      try {
        await _client
            .from('student_learning_progress')
            .upsert(next.toSupabaseRow(email), onConflict: 'email');
        await _client.from('student_learning_attempts').insert({
          'email': email,
          'prompt_id': prompt.id,
          'prompt_text': prompt.statement,
          'transcript': transcript,
          'score': rating.overall,
          'feedback': rating.feedback,
          'practiced_on': todayKey,
        });
      } catch (_) {}
    }

    return next;
  }

  Future<String> transcribeRepeatAudio(
    Uint8List bytes,
    String filename,
  ) async {
    final result = await transcribeAudio(
      'OPEN_AI',
      'gpt-4o-transcribe',
      bytes,
      filename,
      parameters: {'language': 'en'},
    );
    return result['text']?.toString().trim() ?? '';
  }

  Future<String> transcribeLearningAudio(
    Uint8List bytes,
    String filename,
  ) async {
    final result = await transcribeAudio(
      'OPEN_AI',
      'gpt-4o-transcribe',
      bytes,
      filename,
    );
    return result['text']?.toString().trim() ?? '';
  }

  Future<String> tutorWelcome({
    required DailyLearningPrompt? focusPrompt,
    required String preferredLanguage,
    required String className,
  }) async {
    final focusText = focusPrompt?.statement ??
        'student confidence, daily knowledge, and spoken communication';
    try {
      final result = await getChatCompletion(
        'OPEN_AI',
        'gpt-4o',
        [
          {
            'role': 'system',
            'content':
                '''You are a warm AI learning buddy for an Indian school student.
Welcome the student to a spoken practice session.
Use a natural mix of English, Hindi, and Marathi when useful.
Keep it under 45 words and end by inviting the student to ask a question or answer yours.''',
          },
          {
            'role': 'user',
            'content':
                'Class: $className\nPreferred language today: $preferredLanguage\nSession focus: $focusText',
          },
        ],
        parameters: {'max_completion_tokens': 140},
      );
      final content =
          result['choices']?[0]?['message']?['content']?.toString().trim() ??
          '';
      if (content.isNotEmpty) return content;
    } catch (_) {}

    return _fallbackWelcome(preferredLanguage, focusText);
  }

  Future<LearningTutorResponse> continueTutorConversation({
    required String studentText,
    required List<Map<String, String>> conversation,
    required DailyLearningPrompt? focusPrompt,
    required String preferredLanguage,
    required String className,
  }) async {
    final spoken = studentText.trim();
    if (spoken.isEmpty) {
      return _fallbackTutorResponse(spoken, preferredLanguage);
    }

    final recentConversation = conversation
        .take(8)
        .map((message) {
          final role = message['role'] ?? 'student';
          final content = message['content'] ?? '';
          return '$role: $content';
        })
        .join('\n');

    try {
      final result = await getChatCompletion(
        'OPEN_AI',
        'gpt-4o',
        [
          {
            'role': 'system',
            'content':
                '''You are a friendly AI tutor for Indian school students.
The student can speak in Marathi, Hindi, English, or a mix. Reply smoothly in the student's language when clear, and naturally mix the three languages sometimes.
Answer questions simply. If the student is answering you, correct gently and ask one short follow-up question.
Rate this turn for spoken confidence, clarity, and answer relevance/accuracy, each out of 10.
Return only valid JSON:
{
  "reply": "<short tutor reply, max 70 words, ending with one question>",
  "language": "<English|Hindi|Marathi|Mixed>",
  "confidence": <number 1-10>,
  "clarity": <number 1-10>,
  "accuracy": <number 1-10>,
  "overall": <average number 1-10>,
  "feedback": "<one kind sentence>",
  "next_tip": "<one short speaking tip>"
}''',
          },
          {
            'role': 'user',
            'content':
                '''Class: $className
Preferred language mode: $preferredLanguage
Current learning focus: ${focusPrompt?.statement ?? 'open student Q&A'}
Recent conversation:
$recentConversation

Latest student voice transcript: $spoken''',
          },
        ],
        parameters: {
          'max_completion_tokens': 450,
          'response_format': {'type': 'json_object'},
        },
      );
      final content =
          result['choices']?[0]?['message']?['content']?.toString() ?? '';
      return _parseTutorResponse(content, spoken, preferredLanguage);
    } catch (_) {
      return _fallbackTutorResponse(spoken, preferredLanguage);
    }
  }

  Future<PracticeRating> rateRepeat({
    required DailyLearningPrompt prompt,
    required String transcript,
  }) async {
    final spoken = transcript.trim();
    if (spoken.isEmpty) {
      return _fallbackRating(prompt.statement, spoken);
    }

    try {
      final result = await getChatCompletion(
        'OPEN_AI',
        'gpt-4o',
        [
          {
            'role': 'system',
            'content':
                '''You are an AI spoken-English evaluator for school students.
Rate how well the student repeated the target statement.
Use the previous app logic: confidence, speaking clarity, and accuracy, each out of 10.
Accuracy means the repeated text preserved the meaning and key words.
Keep feedback kind, short, and motivating.
Return only valid JSON with:
{
  "confidence": <number 1-10>,
  "clarity": <number 1-10>,
  "accuracy": <number 1-10>,
  "overall": <average number 1-10>,
  "feedback": "<one sentence>",
  "next_tip": "<one short speaking tip>"
}''',
          },
          {
            'role': 'user',
            'content':
                'Target statement: ${prompt.statement}\nStudent repetition/transcript: $spoken',
          },
        ],
        parameters: {
          'max_completion_tokens': 350,
          'response_format': {'type': 'json_object'},
        },
      );
      final content =
          result['choices']?[0]?['message']?['content']?.toString() ?? '';
      return _parseRating(content, prompt.statement, spoken);
    } catch (_) {
      return _fallbackRating(prompt.statement, spoken);
    }
  }

  Future<List<DailyLearningPrompt>> _newsPrompts(DateTime date) async {
    final response = await _dio.get<dynamic>(_newsEndpoint);
    final payload = response.data is String
        ? jsonDecode(response.data as String)
        : response.data;
    final items = payload is Map ? payload['items'] : null;
    if (items is! List) return const [];

    return items
        .whereType<Map>()
        .take(4)
        .map((item) {
          final map = Map<String, dynamic>.from(item);
          final statement = map['statement']?.toString().trim() ?? '';
          final title = map['title']?.toString().trim() ?? 'Daily knowledge';
          if (statement.isEmpty) return null;
          return DailyLearningPrompt(
            id: 'news-${_dateKey(date)}-${statement.hashCode}',
            title: title,
            statement: statement,
            category: map['category']?.toString() ?? 'Current Affairs',
            difficulty: 'Medium',
            sourceName: map['source']?.toString(),
            sourceUrl: map['url']?.toString(),
            isNews: true,
          );
        })
        .whereType<DailyLearningPrompt>()
        .toList(growable: false);
  }

  List<DailyLearningPrompt> _basePromptsForDate(
    DateTime date,
    String className,
  ) {
    final bank = [
      (
        'Interview Practice',
        'I can introduce myself clearly and answer questions with confidence.',
        'Speaking',
      ),
      (
        'Classroom English',
        'Could you please explain this topic once more?',
        'Conversation',
      ),
      (
        'Science Voice',
        'A balanced diet gives the body energy, proteins, vitamins, and minerals.',
        'Science',
      ),
      (
        'Geography Voice',
        'Rivers, mountains, and climate influence how people live in a region.',
        'Geography',
      ),
      (
        'Civic Sense',
        'Responsible citizens respect rules and help their community improve.',
        'Civics',
      ),
      (
        'Math Confidence',
        'I solve difficult problems by reading carefully and checking each step.',
        'Mathematics',
      ),
      (
        'Growth Mindset',
        'Mistakes help me learn when I correct them with patience and focus.',
        'Confidence',
      ),
    ];
    final start = date.difference(DateTime(2026, 1, 1)).inDays % bank.length;
    return List.generate(3, (index) {
      final item = bank[(start + index) % bank.length];
      return DailyLearningPrompt(
        id: 'daily-${_dateKey(date)}-$index-${className.hashCode}',
        title: item.$1,
        statement: item.$2,
        category: item.$3,
        difficulty: index == 0 ? 'Easy' : 'Medium',
      );
    });
  }

  List<LearningBadge> _earnedBadges({
    required List<LearningBadge> existing,
    required int streak,
    required int attempts,
    required double score,
    required DailyLearningPrompt prompt,
  }) {
    final badges = [...existing];

    void add(LearningBadge badge) {
      if (!badges.any((item) => item.id == badge.id)) badges.add(badge);
    }

    add(
      const LearningBadge(
        id: 'first_repeat',
        label: 'First Repeat',
        description: 'Completed the first read-and-repeat practice.',
        iconName: 'record_voice_over',
      ),
    );
    if (score >= 8) {
      add(
        const LearningBadge(
          id: 'clear_speaker',
          label: 'Clear Speaker',
          description: 'Scored 8 or more in a speaking attempt.',
          iconName: 'workspace_premium',
        ),
      );
    }
    if (streak >= 3) {
      add(
        const LearningBadge(
          id: 'three_day_streak',
          label: '3-Day Streak',
          description: 'Practised for three days in a row.',
          iconName: 'local_fire_department',
        ),
      );
    }
    if (streak >= 7) {
      add(
        const LearningBadge(
          id: 'weekly_winner',
          label: 'Weekly Winner',
          description: 'Built a seven-day learning streak.',
          iconName: 'emoji_events',
        ),
      );
    }
    if (attempts >= 10) {
      add(
        const LearningBadge(
          id: 'ten_attempts',
          label: 'Practice Pro',
          description: 'Completed ten speaking attempts.',
          iconName: 'military_tech',
        ),
      );
    }
    if (prompt.isNews) {
      add(
        const LearningBadge(
          id: 'news_explorer',
          label: 'News Explorer',
          description: 'Practised with a current affairs statement.',
          iconName: 'public',
        ),
      );
    }

    return badges;
  }

  PracticeRating _parseRating(
    String content,
    String target,
    String transcript,
  ) {
    try {
      final start = content.indexOf('{');
      final end = content.lastIndexOf('}');
      final jsonText = start == -1 || end == -1
          ? content
          : content.substring(start, end + 1);
      final decoded = jsonDecode(jsonText) as Map<String, dynamic>;
      final confidence = _score(decoded['confidence']);
      final clarity = _score(decoded['clarity']);
      final accuracy = _score(decoded['accuracy']);
      final overall = _score(
        decoded['overall'] ?? ((confidence + clarity + accuracy) / 3),
      );
      return PracticeRating(
        confidence: confidence,
        clarity: clarity,
        accuracy: accuracy,
        overall: overall,
        feedback: decoded['feedback']?.toString() ??
            'Good attempt. Keep your pace steady and speak each word clearly.',
        nextTip: decoded['next_tip']?.toString() ??
            'Pause briefly before important words.',
      );
    } catch (_) {
      return _fallbackRating(target, transcript);
    }
  }

  PracticeRating _fallbackRating(String target, String transcript) {
    final similarity = _similarity(target, transcript);
    final accuracy = (similarity * 10).clamp(1.0, 10.0).toDouble();
    final clarity = (accuracy + 1).clamp(1.0, 10.0).toDouble();
    final confidence = transcript.trim().isEmpty ? 1.0 : 7.0;
    final overall =
        ((confidence + clarity + accuracy) / 3).clamp(1.0, 10.0).toDouble();
    return PracticeRating(
      confidence: confidence,
      clarity: clarity,
      accuracy: accuracy,
      overall: overall,
      feedback: transcript.trim().isEmpty
          ? 'Record again or type the sentence you repeated so AI can rate it.'
          : 'Good attempt. Focus on matching the key words and speaking slowly.',
      nextTip: 'Read once silently, then repeat in a calm voice.',
    );
  }

  LearningTutorResponse _parseTutorResponse(
    String content,
    String studentText,
    String preferredLanguage,
  ) {
    try {
      final start = content.indexOf('{');
      final end = content.lastIndexOf('}');
      final jsonText = start == -1 || end == -1
          ? content
          : content.substring(start, end + 1);
      final decoded = jsonDecode(jsonText) as Map<String, dynamic>;
      final confidence = _score(decoded['confidence']);
      final clarity = _score(decoded['clarity']);
      final accuracy = _score(decoded['accuracy']);
      final overall = _score(
        decoded['overall'] ?? ((confidence + clarity + accuracy) / 3),
      );
      final reply = decoded['reply']?.toString().trim() ?? '';
      return LearningTutorResponse(
        reply: reply.isEmpty
            ? _fallbackTutorReply(studentText, preferredLanguage)
            : reply,
        language: decoded['language']?.toString().trim().isEmpty == false
            ? decoded['language'].toString()
            : preferredLanguage,
        rating: PracticeRating(
          confidence: confidence,
          clarity: clarity,
          accuracy: accuracy,
          overall: overall,
          feedback: decoded['feedback']?.toString() ??
              'Good speaking effort. Keep your answer clear and complete.',
          nextTip: decoded['next_tip']?.toString() ??
              'Speak in one steady sentence, then pause.',
        ),
      );
    } catch (_) {
      return _fallbackTutorResponse(studentText, preferredLanguage);
    }
  }

  LearningTutorResponse _fallbackTutorResponse(
    String studentText,
    String preferredLanguage,
  ) {
    final reply = _fallbackTutorReply(studentText, preferredLanguage);
    final rating = _fallbackRating(
      studentText.isEmpty ? 'Student conversation' : studentText,
      studentText,
    );
    return LearningTutorResponse(
      reply: reply,
      language: preferredLanguage,
      rating: rating,
    );
  }

  String _fallbackTutorReply(String studentText, String preferredLanguage) {
    if (preferredLanguage == 'Marathi') {
      return 'Chhan prayatna. Thode halu bola ani tumcha vichar eka vakyat sanga. Ata mala ek prashna vichara.';
    }
    if (preferredLanguage == 'Hindi') {
      return 'Achha effort. Thoda dheere boliye aur apna idea ek clear sentence mein batayiye. Ab aap mujhse ek question poochiye.';
    }
    if (studentText.trim().isEmpty) {
      return 'I could not hear that clearly. Tap the mic once more and ask me any question in English, Hindi, or Marathi.';
    }
    return 'Good effort. Say it a little slower and make one clear point. What would you like to ask next?';
  }

  String _fallbackWelcome(String preferredLanguage, String focusText) {
    if (preferredLanguage == 'Marathi') {
      return 'Namaskar! Aaj apan bolun shiknar aahot. Mic tap kara ani mala kontahi prashna vichara.';
    }
    if (preferredLanguage == 'Hindi') {
      return 'Namaste! Aaj hum bolkar practice karenge. Mic tap kijiye aur mujhse koi bhi question poochiye.';
    }
    if (preferredLanguage == 'Mixed') {
      return 'Hi! Aaj hum English, Hindi aur Marathi mix karke practice karenge. Tap the mic and ask me anything.';
    }
    return 'Hi! I am your learning buddy. Tap the mic and ask me a question about $focusText.';
  }

  double _similarity(String target, String transcript) {
    final targetWords = _tokens(target).toSet();
    final spokenWords = _tokens(transcript).toSet();
    if (targetWords.isEmpty || spokenWords.isEmpty) return 0.1;
    final common = targetWords.intersection(spokenWords).length;
    return common / targetWords.length;
  }

  List<String> _tokens(String value) {
    return value
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9 ]'), ' ')
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .toList(growable: false);
  }

  double _score(Object? value) {
    final parsed = value is num ? value.toDouble() : double.tryParse('$value');
    return (parsed ?? 0).clamp(1.0, 10.0).toDouble();
  }

  Future<StudentLearningProgress> _loadLocalProgress(String email) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_localKey(email));
    if (raw == null) return const StudentLearningProgress.empty();
    try {
      return StudentLearningProgress.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      );
    } catch (_) {
      return const StudentLearningProgress.empty();
    }
  }

  Future<void> _saveLocalProgress(
    String email,
    StudentLearningProgress progress,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_localKey(email), jsonEncode(progress.toJson()));
  }

  String _localKey(String email) =>
      '$_localProgressPrefix${email.trim().toLowerCase()}';
}

String _dateKey(DateTime? date) {
  if (date == null) return '';
  return '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';
}
