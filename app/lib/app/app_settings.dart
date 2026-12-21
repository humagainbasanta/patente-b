import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

/// Persisted offline learner preferences and lightweight local metadata.
@immutable
class AppSettings {
  const AppSettings({
    this.onboardingCompleted = false,
    this.supportLocaleCode = 'en',
    this.dailyGoalMinutes = 10,
    this.defaultSpeechRate = 1.0,
    this.highContrast = false,
    this.reduceMotion = false,
    this.allowNewDespiteBacklog = false,
    this.bookmarkedConceptIds = const {},
    this.issueReports = const [],
    this.examHistory = const [],
  });

  final bool onboardingCompleted;
  final String supportLocaleCode;
  final int dailyGoalMinutes;
  final double defaultSpeechRate;
  final bool highContrast;
  final bool reduceMotion;
  final bool allowNewDespiteBacklog;
  final Set<String> bookmarkedConceptIds;
  final List<Map<String, Object?>> issueReports;
  final List<Map<String, Object?>> examHistory;

  AppSettings copyWith({
    bool? onboardingCompleted,
    String? supportLocaleCode,
    int? dailyGoalMinutes,
    double? defaultSpeechRate,
    bool? highContrast,
    bool? reduceMotion,
    bool? allowNewDespiteBacklog,
    Set<String>? bookmarkedConceptIds,
    List<Map<String, Object?>>? issueReports,
    List<Map<String, Object?>>? examHistory,
  }) => AppSettings(
    onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
    supportLocaleCode: supportLocaleCode ?? this.supportLocaleCode,
    dailyGoalMinutes: dailyGoalMinutes ?? this.dailyGoalMinutes,
    defaultSpeechRate: defaultSpeechRate ?? this.defaultSpeechRate,
    highContrast: highContrast ?? this.highContrast,
    reduceMotion: reduceMotion ?? this.reduceMotion,
    allowNewDespiteBacklog:
        allowNewDespiteBacklog ?? this.allowNewDespiteBacklog,
    bookmarkedConceptIds: bookmarkedConceptIds ?? this.bookmarkedConceptIds,
    issueReports: issueReports ?? this.issueReports,
    examHistory: examHistory ?? this.examHistory,
  );

  Map<String, Object?> toJson() => {
    'schema_version': 1,
    'onboarding_completed': onboardingCompleted,
    'support_locale': supportLocaleCode,
    'daily_goal_minutes': dailyGoalMinutes,
    'default_speech_rate': defaultSpeechRate,
    'high_contrast': highContrast,
    'reduce_motion': reduceMotion,
    'allow_new_despite_backlog': allowNewDespiteBacklog,
    'bookmarked_concept_ids': bookmarkedConceptIds.toList()..sort(),
    'issue_reports': issueReports,
    'exam_history': examHistory,
  };

  factory AppSettings.fromJson(Map<String, Object?> json) {
    final locale = json['support_locale'];
    final validLocale = locale == 'ne' || locale == 'it' || locale == 'en'
        ? locale as String
        : 'en';
    final goal = json['daily_goal_minutes'];
    final rate = json['default_speech_rate'];
    final bookmarks = (json['bookmarked_concept_ids'] as List?)
        ?.whereType<String>()
        .toSet();
    final reports = (json['issue_reports'] as List?)
        ?.whereType<Map>()
        .map((e) => Map<String, Object?>.from(e))
        .toList();
    final exams = (json['exam_history'] as List?)
        ?.whereType<Map>()
        .map((e) => Map<String, Object?>.from(e))
        .toList();

    return AppSettings(
      onboardingCompleted: json['onboarding_completed'] == true,
      supportLocaleCode: validLocale,
      dailyGoalMinutes: goal is int && goal > 0 ? goal : 10,
      defaultSpeechRate: rate is num && rate > 0 && rate <= 2
          ? rate.toDouble()
          : 1.0,
      highContrast: json['high_contrast'] == true,
      reduceMotion: json['reduce_motion'] == true,
      allowNewDespiteBacklog: json['allow_new_despite_backlog'] == true,
      bookmarkedConceptIds: bookmarks ?? const {},
      issueReports: List.unmodifiable(reports ?? const []),
      examHistory: List.unmodifiable(exams ?? const []),
    );
  }
}

abstract interface class AppSettingsStore {
  Future<AppSettings> load();
  Future<void> save(AppSettings settings);
}

/// Offline JSON file persistence for [AppSettings].
class FileAppSettingsStore implements AppSettingsStore {
  FileAppSettingsStore({Future<Directory> Function()? directoryProvider})
    : _directoryProvider =
          directoryProvider ?? getApplicationDocumentsDirectory;

  final Future<Directory> Function() _directoryProvider;

  Future<File> _file() async {
    final dir = await _directoryProvider();
    return File('${dir.path}/patente_settings.json');
  }

  @override
  Future<AppSettings> load() async {
    try {
      final file = await _file();
      if (!await file.exists()) return const AppSettings();
      final raw = await file.readAsString();
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return const AppSettings();
      return AppSettings.fromJson(Map<String, Object?>.from(decoded));
    } catch (_) {
      return const AppSettings();
    }
  }

  @override
  Future<void> save(AppSettings settings) async {
    final file = await _file();
    await file.parent.create(recursive: true);
    final tmp = File('${file.path}.tmp');
    await tmp.writeAsString(jsonEncode(settings.toJson()), flush: true);
    await tmp.rename(file.path);
  }
}

/// In-memory settings store for fast deterministic widget tests.
class InMemoryAppSettingsStore implements AppSettingsStore {
  InMemoryAppSettingsStore([this._current = const AppSettings()]);

  AppSettings _current;

  @override
  Future<AppSettings> load() async => _current;

  @override
  Future<void> save(AppSettings settings) async {
    _current = settings;
  }
}
