import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class PracticeRecord {
  const PracticeRecord({
    required this.id,
    required this.activity,
    required this.correctAnswers,
    required this.questionCount,
    required this.completedAt,
  }) : assert(questionCount > 0),
       assert(correctAnswers >= 0 && correctAnswers <= questionCount);

  final String id;
  final String activity;
  final int correctAnswers;
  final int questionCount;
  final DateTime completedAt;

  Map<String, Object?> toJson() => {
    'id': id,
    'activity': activity,
    'correctAnswers': correctAnswers,
    'questionCount': questionCount,
    'completedAt': completedAt.toIso8601String(),
  };

  factory PracticeRecord.fromJson(Map<String, dynamic> json) => PracticeRecord(
    id: json['id'] as String,
    activity: json['activity'] as String,
    correctAnswers: json['correctAnswers'] as int,
    questionCount: json['questionCount'] as int,
    completedAt: DateTime.parse(json['completedAt'] as String),
  );

  @override
  bool operator ==(Object other) =>
      other is PracticeRecord &&
      other.id == id &&
      other.activity == activity &&
      other.correctAnswers == correctAnswers &&
      other.questionCount == questionCount &&
      other.completedAt == completedAt;

  @override
  int get hashCode =>
      Object.hash(id, activity, correctAnswers, questionCount, completedAt);
}

class AppProgress {
  const AppProgress({
    this.nativeLanguage = 'English',
    this.level = 'A1',
    this.xp = 0,
    this.streak = 0,
    this.completedLessonIds = const <String>{},
    this.lastLearningDate,
    this.practiceRecords = const <PracticeRecord>[],
    this.mistakeQuestionIds = const <String>{},
  });

  final String nativeLanguage;
  final String level;
  final int xp;
  final int streak;
  final Set<String> completedLessonIds;
  final DateTime? lastLearningDate;
  final List<PracticeRecord> practiceRecords;
  final Set<String> mistakeQuestionIds;

  int get currentStreak {
    final lastDay = lastLearningDate;
    if (lastDay == null) return 0;
    final now = DateTime.now();
    final lastDate = DateTime(lastDay.year, lastDay.month, lastDay.day);
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    return lastDate == today || lastDate == yesterday ? streak : 0;
  }

  int get practiceQuestionCount =>
      practiceRecords.fold(0, (sum, record) => sum + record.questionCount);

  int get practiceCorrectAnswers =>
      practiceRecords.fold(0, (sum, record) => sum + record.correctAnswers);

  double get practiceAccuracy => practiceQuestionCount == 0
      ? 0
      : practiceCorrectAnswers / practiceQuestionCount;

  AppProgress copyWith({
    String? nativeLanguage,
    String? level,
    int? xp,
    int? streak,
    Set<String>? completedLessonIds,
    DateTime? lastLearningDate,
    List<PracticeRecord>? practiceRecords,
    Set<String>? mistakeQuestionIds,
  }) {
    return AppProgress(
      nativeLanguage: nativeLanguage ?? this.nativeLanguage,
      level: level ?? this.level,
      xp: xp ?? this.xp,
      streak: streak ?? this.streak,
      completedLessonIds: completedLessonIds ?? this.completedLessonIds,
      lastLearningDate: lastLearningDate ?? this.lastLearningDate,
      practiceRecords: practiceRecords ?? this.practiceRecords,
      mistakeQuestionIds: mistakeQuestionIds ?? this.mistakeQuestionIds,
    );
  }

  Map<String, Object?> toJson() => {
    'nativeLanguage': nativeLanguage,
    'level': level,
    'xp': xp,
    'streak': streak,
    'completedLessonIds': completedLessonIds.toList(),
    'lastLearningDate': lastLearningDate?.toIso8601String(),
    'practiceRecords': practiceRecords
        .map((record) => record.toJson())
        .toList(),
    'mistakeQuestionIds': mistakeQuestionIds.toList(),
  };

  factory AppProgress.fromJson(Map<String, dynamic> json) => AppProgress(
    nativeLanguage: json['nativeLanguage'] as String? ?? 'English',
    level: json['level'] as String? ?? 'A1',
    xp: json['xp'] as int? ?? 0,
    streak: json['streak'] as int? ?? 0,
    completedLessonIds: Set<String>.from(
      (json['completedLessonIds'] as List<dynamic>? ?? const <dynamic>[])
          .whereType<String>(),
    ),
    lastLearningDate: json['lastLearningDate'] is String
        ? DateTime.tryParse(json['lastLearningDate'] as String)
        : null,
    practiceRecords: (json['practiceRecords'] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(PracticeRecord.fromJson)
        .toList(),
    mistakeQuestionIds: Set<String>.from(
      (json['mistakeQuestionIds'] as List<dynamic>? ?? const <dynamic>[])
          .whereType<String>(),
    ),
  );
}

abstract interface class ProgressRepository {
  Future<AppProgress> load();
  Future<void> savePreferences({
    required String nativeLanguage,
    required String level,
  });
  Future<AppProgress> completeLesson(String lessonId, {required int xp});
  Future<AppProgress> recordPractice(
    PracticeRecord record, {
    required Set<String> incorrectQuestionIds,
  });
}

class InMemoryProgressRepository implements ProgressRepository {
  AppProgress _progress = const AppProgress();

  @override
  Future<AppProgress> load() async => _progress;

  @override
  Future<void> savePreferences({
    required String nativeLanguage,
    required String level,
  }) async {
    _progress = _progress.copyWith(
      nativeLanguage: nativeLanguage,
      level: level,
    );
  }

  @override
  Future<AppProgress> completeLesson(String lessonId, {required int xp}) async {
    _progress = _advanceProgress(_progress, lessonId, xp, DateTime.now());
    return _progress;
  }

  @override
  Future<AppProgress> recordPractice(
    PracticeRecord record, {
    required Set<String> incorrectQuestionIds,
  }) async {
    _progress = _recordPractice(_progress, record, incorrectQuestionIds);
    return _progress;
  }
}

AppProgress _advanceProgress(
  AppProgress current,
  String lessonId,
  int xp,
  DateTime now,
) {
  if (current.completedLessonIds.contains(lessonId)) return current;
  final today = DateTime(now.year, now.month, now.day);
  final previous = current.lastLearningDate;
  final yesterday = today.subtract(const Duration(days: 1));
  final previousDay = previous == null
      ? null
      : DateTime(previous.year, previous.month, previous.day);
  final nextStreak = previousDay == null
      ? 1
      : previousDay == today
      ? current.streak
      : previousDay == yesterday
      ? current.streak + 1
      : 1;
  return current.copyWith(
    xp: current.xp + xp,
    streak: nextStreak,
    lastLearningDate: today,
    completedLessonIds: {...current.completedLessonIds, lessonId},
  );
}

AppProgress _recordPractice(
  AppProgress current,
  PracticeRecord record,
  Set<String> incorrectQuestionIds,
) {
  if (current.practiceRecords.any((item) => item.id == record.id)) {
    return current;
  }
  return current.copyWith(
    practiceRecords: [...current.practiceRecords, record],
    mistakeQuestionIds: {
      ...current.mistakeQuestionIds,
      ...incorrectQuestionIds,
    },
  );
}

class SharedPreferencesProgressRepository implements ProgressRepository {
  SharedPreferencesProgressRepository(this._preferences);

  static const _storageKey = 'english_buddy.progress.v1';
  final SharedPreferences _preferences;

  @override
  Future<AppProgress> load() async {
    final raw = _preferences.getString(_storageKey);
    if (raw == null) return const AppProgress();
    try {
      return AppProgress.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } on FormatException {
      return const AppProgress();
    } on TypeError {
      return const AppProgress();
    }
  }

  Future<void> _save(AppProgress progress) =>
      _preferences.setString(_storageKey, jsonEncode(progress.toJson()));

  @override
  Future<void> savePreferences({
    required String nativeLanguage,
    required String level,
  }) async {
    final current = await load();
    await _save(current.copyWith(nativeLanguage: nativeLanguage, level: level));
  }

  @override
  Future<AppProgress> completeLesson(String lessonId, {required int xp}) async {
    final current = await load();
    if (current.completedLessonIds.contains(lessonId)) return current;
    final next = _advanceProgress(current, lessonId, xp, DateTime.now());
    await _save(next);
    return next;
  }

  @override
  Future<AppProgress> recordPractice(
    PracticeRecord record, {
    required Set<String> incorrectQuestionIds,
  }) async {
    final current = await load();
    final next = _recordPractice(current, record, incorrectQuestionIds);
    if (identical(next, current)) return current;
    await _save(next);
    return next;
  }
}
