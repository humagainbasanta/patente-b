import 'dart:convert';
import 'dart:math' as math;

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';

import 'learner_database.dart';

/// Persisted record of a finished exam simulation (or vocabulary quiz).
@immutable
class ExamSimulationRecord {
  const ExamSimulationRecord({
    this.id = 0,
    this.kind = kindOfficialSim,
    required this.completedAtUtc,
    required this.duration,
    required this.totalQuestions,
    required this.correct,
    required this.wrong,
    required this.unanswered,
    required this.errors,
    required this.passed,
    required this.wrongQuestionIds,
    this.unansweredQuestionIds = const [],
  });

  static const kindOfficialSim = 'official_sim';
  static const kindVocabQuiz = 'vocab_quiz';

  final int id;
  final String kind;
  final DateTime completedAtUtc;
  final Duration duration;
  final int totalQuestions;
  final int correct;
  final int wrong;
  final int unanswered;
  final int errors;
  final bool passed;
  final List<int> wrongQuestionIds;
  final List<int> unansweredQuestionIds;

  double get percentCorrect =>
      totalQuestions == 0 ? 0.0 : (correct * 100.0) / totalQuestions;

  int get roundedPercentCorrect => percentCorrect.round();

  List<int> get missedQuestionIds => [
    ...wrongQuestionIds,
    ...unansweredQuestionIds,
  ];
}

/// Persisted summary of a chapter-practice session for per-chapter accuracy
/// over time.
@immutable
class ChapterPracticeRecord {
  const ChapterPracticeRecord({
    this.id = 0,
    required this.chapterId,
    required this.completedAtUtc,
    required this.answered,
    required this.correct,
    required this.wrong,
  });

  final int id;
  final String chapterId;
  final DateTime completedAtUtc;
  final int answered;
  final int correct;
  final int wrong;

  double get percentCorrect =>
      answered == 0 ? 0.0 : (correct * 100.0) / answered;

  int get roundedPercentCorrect => percentCorrect.round();
}

/// Pure summary stats comparing the first N (up to 5) simulations against the
/// last N (up to 5) simulations in chronological order.
@immutable
class ExamTrendStats {
  const ExamTrendStats({
    required this.windowSize,
    required this.firstWindowAvgPercent,
    required this.lastWindowAvgPercent,
  });

  final int windowSize;
  final int firstWindowAvgPercent;
  final int lastWindowAvgPercent;

  int get deltaPercent => lastWindowAvgPercent - firstWindowAvgPercent;

  /// Computes trend stats from [newestFirst]. Returns null if empty.
  static ExamTrendStats? fromNewestFirst(
    List<ExamSimulationRecord> newestFirst, {
    int maxWindow = 5,
  }) {
    if (newestFirst.isEmpty) return null;
    final chronological = newestFirst.reversed.toList();
    final window = math.min(maxWindow, chronological.length);
    final firstSlice = chronological.take(window);
    final lastSlice = chronological.skip(chronological.length - window);
    final firstAvg =
        firstSlice.fold<double>(0, (sum, r) => sum + r.percentCorrect) / window;
    final lastAvg =
        lastSlice.fold<double>(0, (sum, r) => sum + r.percentCorrect) / window;
    return ExamTrendStats(
      windowSize: window,
      firstWindowAvgPercent: firstAvg.round(),
      lastWindowAvgPercent: lastAvg.round(),
    );
  }
}

abstract interface class ExamHistoryStore {
  Future<int> saveSimulation(ExamSimulationRecord record);
  Future<List<ExamSimulationRecord>> listSimulations({
    String kind = ExamSimulationRecord.kindOfficialSim,
  });
  Future<int> saveChapterSession(ChapterPracticeRecord record);
  Future<List<ChapterPracticeRecord>> listChapterSessions({String? chapterId});
  Future<void> clearAll();
}

List<int> _decodeIntList(String raw) {
  try {
    final decoded = jsonDecode(raw);
    if (decoded is List) {
      return [
        for (final item in decoded)
          if (item is int) item,
      ];
    }
  } catch (_) {}
  return const [];
}

class DriftExamHistoryStore implements ExamHistoryStore {
  DriftExamHistoryStore(this.database);

  final LearnerDatabase database;

  @override
  Future<int> saveSimulation(ExamSimulationRecord record) {
    return database
        .into(database.examSimulations)
        .insert(
          ExamSimulationsCompanion.insert(
            kind: Value(record.kind),
            completedAtUtcUs: record.completedAtUtc.microsecondsSinceEpoch,
            durationSeconds: record.duration.inSeconds < 0
                ? 0
                : record.duration.inSeconds,
            totalQuestions: record.totalQuestions,
            correct: record.correct,
            wrong: record.wrong,
            unanswered: record.unanswered,
            errors: record.errors,
            passed: record.passed,
            wrongQuestionIdsJson: jsonEncode(record.wrongQuestionIds),
            unansweredQuestionIdsJson: Value(
              jsonEncode(record.unansweredQuestionIds),
            ),
          ),
        );
  }

  @override
  Future<List<ExamSimulationRecord>> listSimulations({
    String kind = ExamSimulationRecord.kindOfficialSim,
  }) async {
    final rows =
        await (database.select(database.examSimulations)
              ..where((t) => t.kind.equals(kind))
              ..orderBy([
                (t) => OrderingTerm.desc(t.completedAtUtcUs),
                (t) => OrderingTerm.desc(t.id),
              ]))
            .get();
    return [
      for (final row in rows)
        ExamSimulationRecord(
          id: row.id,
          kind: row.kind,
          completedAtUtc: DateTime.fromMicrosecondsSinceEpoch(
            row.completedAtUtcUs,
            isUtc: true,
          ),
          duration: Duration(seconds: row.durationSeconds),
          totalQuestions: row.totalQuestions,
          correct: row.correct,
          wrong: row.wrong,
          unanswered: row.unanswered,
          errors: row.errors,
          passed: row.passed,
          wrongQuestionIds: List.unmodifiable(
            _decodeIntList(row.wrongQuestionIdsJson),
          ),
          unansweredQuestionIds: List.unmodifiable(
            _decodeIntList(row.unansweredQuestionIdsJson),
          ),
        ),
    ];
  }

  @override
  Future<int> saveChapterSession(ChapterPracticeRecord record) {
    return database
        .into(database.chapterPracticeSessions)
        .insert(
          ChapterPracticeSessionsCompanion.insert(
            chapterId: record.chapterId,
            completedAtUtcUs: record.completedAtUtc.microsecondsSinceEpoch,
            answered: record.answered,
            correct: record.correct,
            wrong: record.wrong,
          ),
        );
  }

  @override
  Future<List<ChapterPracticeRecord>> listChapterSessions({
    String? chapterId,
  }) async {
    final query = database.select(database.chapterPracticeSessions);
    if (chapterId != null) {
      query.where((t) => t.chapterId.equals(chapterId));
    }
    query.orderBy([
      (t) => OrderingTerm.desc(t.completedAtUtcUs),
      (t) => OrderingTerm.desc(t.id),
    ]);
    final rows = await query.get();
    return [
      for (final row in rows)
        ChapterPracticeRecord(
          id: row.id,
          chapterId: row.chapterId,
          completedAtUtc: DateTime.fromMicrosecondsSinceEpoch(
            row.completedAtUtcUs,
            isUtc: true,
          ),
          answered: row.answered,
          correct: row.correct,
          wrong: row.wrong,
        ),
    ];
  }

  @override
  Future<void> clearAll() async {
    await database.transaction(() async {
      await database.delete(database.examSimulations).go();
      await database.delete(database.chapterPracticeSessions).go();
    });
  }
}

/// Fast deterministic in-memory store for widget tests.
class InMemoryExamHistoryStore implements ExamHistoryStore {
  InMemoryExamHistoryStore({
    List<ExamSimulationRecord> initialSimulations = const [],
    List<ChapterPracticeRecord> initialChapterSessions = const [],
  }) {
    for (final s in initialSimulations) {
      final id = s.id > 0 ? s.id : ++_nextSimId;
      if (id > _nextSimId) _nextSimId = id;
      _simulations.add(
        ExamSimulationRecord(
          id: id,
          kind: s.kind,
          completedAtUtc: s.completedAtUtc,
          duration: s.duration,
          totalQuestions: s.totalQuestions,
          correct: s.correct,
          wrong: s.wrong,
          unanswered: s.unanswered,
          errors: s.errors,
          passed: s.passed,
          wrongQuestionIds: List.unmodifiable(s.wrongQuestionIds),
          unansweredQuestionIds: List.unmodifiable(s.unansweredQuestionIds),
        ),
      );
    }
    for (final c in initialChapterSessions) {
      final id = c.id > 0 ? c.id : ++_nextChapterId;
      if (id > _nextChapterId) _nextChapterId = id;
      _chapterSessions.add(
        ChapterPracticeRecord(
          id: id,
          chapterId: c.chapterId,
          completedAtUtc: c.completedAtUtc,
          answered: c.answered,
          correct: c.correct,
          wrong: c.wrong,
        ),
      );
    }
  }

  int _nextSimId = 0;
  int _nextChapterId = 0;
  final List<ExamSimulationRecord> _simulations = [];
  final List<ChapterPracticeRecord> _chapterSessions = [];

  @override
  Future<int> saveSimulation(ExamSimulationRecord record) async {
    final id = ++_nextSimId;
    _simulations.add(
      ExamSimulationRecord(
        id: id,
        kind: record.kind,
        completedAtUtc: record.completedAtUtc,
        duration: record.duration,
        totalQuestions: record.totalQuestions,
        correct: record.correct,
        wrong: record.wrong,
        unanswered: record.unanswered,
        errors: record.errors,
        passed: record.passed,
        wrongQuestionIds: List.unmodifiable(record.wrongQuestionIds),
        unansweredQuestionIds: List.unmodifiable(record.unansweredQuestionIds),
      ),
    );
    return id;
  }

  @override
  Future<List<ExamSimulationRecord>> listSimulations({
    String kind = ExamSimulationRecord.kindOfficialSim,
  }) async {
    final list = _simulations.where((s) => s.kind == kind).toList()
      ..sort((a, b) {
        final cmp = b.completedAtUtc.compareTo(a.completedAtUtc);
        return cmp != 0 ? cmp : b.id.compareTo(a.id);
      });
    return List.unmodifiable(list);
  }

  @override
  Future<int> saveChapterSession(ChapterPracticeRecord record) async {
    final id = ++_nextChapterId;
    _chapterSessions.add(
      ChapterPracticeRecord(
        id: id,
        chapterId: record.chapterId,
        completedAtUtc: record.completedAtUtc,
        answered: record.answered,
        correct: record.correct,
        wrong: record.wrong,
      ),
    );
    return id;
  }

  @override
  Future<List<ChapterPracticeRecord>> listChapterSessions({
    String? chapterId,
  }) async {
    final list =
        _chapterSessions
            .where((c) => chapterId == null || c.chapterId == chapterId)
            .toList()
          ..sort((a, b) {
            final cmp = b.completedAtUtc.compareTo(a.completedAtUtc);
            return cmp != 0 ? cmp : b.id.compareTo(a.id);
          });
    return List.unmodifiable(list);
  }

  @override
  Future<void> clearAll() async {
    _simulations.clear();
    _chapterSessions.clear();
  }
}
