import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:learning/learning.dart';

import '../core/content/content_repository.dart';
import '../core/content/glossary_repository.dart';
import '../core/content/official_explanations_repository.dart';
import '../core/content/official_quiz_repository.dart';
import '../core/content/sign_lessons_repository.dart';
import '../core/content/signs_repository.dart';
import '../core/db/drift_learner_store.dart';
import '../core/db/exam_history_store.dart';
import '../core/db/learner_database.dart';
import '../core/db/learner_progress_transfer.dart';
import '../core/speech/speech_service.dart';
import '../ui/contracts/ui_speech_controller.dart';
import 'app_settings.dart';
import 'learner_progress_snapshot.dart';
import 'speech_controller_adapter.dart';

final clockProvider = Provider<Clock>((ref) => const SystemClock());

final learnerDatabaseProvider = Provider<LearnerDatabase>((ref) {
  final db = LearnerDatabase();
  ref.onDispose(db.close);
  return db;
});

final learnerStoreProvider = Provider<LearnerStore>(
  (ref) => DriftLearnerStore(ref.watch(learnerDatabaseProvider)),
);

final examHistoryStoreProvider = Provider<ExamHistoryStore>((ref) {
  final store = ref.watch(learnerStoreProvider);
  if (store is DriftLearnerStore) {
    return DriftExamHistoryStore(store.database);
  }
  return InMemoryExamHistoryStore();
});

final examHistoryProvider = FutureProvider<List<ExamSimulationRecord>>((
  ref,
) async {
  ref.watch(progressRevisionProvider);
  return ref
      .watch(examHistoryStoreProvider)
      .listSimulations(kind: ExamSimulationRecord.kindOfficialSim);
});

final vocabQuizHistoryProvider = FutureProvider<List<ExamSimulationRecord>>((
  ref,
) async {
  ref.watch(progressRevisionProvider);
  return ref
      .watch(examHistoryStoreProvider)
      .listSimulations(kind: ExamSimulationRecord.kindVocabQuiz);
});

final chapterPracticeHistoryProvider =
    FutureProvider<Map<String, List<ChapterPracticeRecord>>>((ref) async {
      ref.watch(progressRevisionProvider);
      final sessions = await ref
          .watch(examHistoryStoreProvider)
          .listChapterSessions();
      final byChapter = <String, List<ChapterPracticeRecord>>{};
      for (final s in sessions) {
        (byChapter[s.chapterId] ??= []).add(s);
      }
      return Map<String, List<ChapterPracticeRecord>>.unmodifiable(
        byChapter.map(
          (k, v) => MapEntry(k, List<ChapterPracticeRecord>.unmodifiable(v)),
        ),
      );
    });

/// Minimal transfer interface backed by [LearnerProgressTransfer] in production
/// and fakeable in widget tests without invoking Android platform channels.
abstract interface class ProgressTransferService {
  Future<bool> exportToUserFile();
  Future<bool> importFromUserFile();
}

class _DriftProgressTransferService implements ProgressTransferService {
  _DriftProgressTransferService(this._transfer);

  final LearnerProgressTransfer _transfer;

  @override
  Future<bool> exportToUserFile() => _transfer.exportToUserFile();

  @override
  Future<bool> importFromUserFile() => _transfer.importFromUserFile();
}

final learnerProgressTransferProvider = Provider<ProgressTransferService>(
  (ref) => _DriftProgressTransferService(
    LearnerProgressTransfer(ref.watch(learnerDatabaseProvider)),
  ),
);

final learningServiceProvider = Provider<LearningService>(
  (ref) => LearningService(
    ref.watch(learnerStoreProvider),
    ref.watch(clockProvider),
  ),
);

final glossaryRepositoryProvider = FutureProvider<GlossaryRepository>(
  (ref) => GlossaryRepository.load(),
);

/// Curated pack concepts plus every base word from the official-question
/// glossary, so the Dictionary covers all words learners meet in questions.
final contentRepositoryProvider = FutureProvider<ContentRepository>((
  ref,
) async {
  final pack = await ContentRepository.load();
  final glossary = await ref.watch(glossaryRepositoryProvider.future);
  return pack.withGlossaryWords(glossary.lemmas);
});

final officialQuizRepositoryProvider = FutureProvider<OfficialQuizRepository>(
  (ref) => OfficialQuizRepository.load(),
);

final officialExplanationsRepositoryProvider =
    FutureProvider<OfficialExplanationsRepository>(
      (ref) => OfficialExplanationsRepository.load(),
    );

final signsRepositoryProvider = FutureProvider<SignsRepository>(
  (ref) => SignsRepository.load(),
);

final signLessonsRepositoryProvider = FutureProvider<SignLessonsRepository>(
  (ref) => SignLessonsRepository.load(),
);

final signLessonSessionsProvider = FutureProvider<Map<String, SessionState>>((
  ref,
) async {
  ref.watch(progressRevisionProvider);
  final repo = await ref.watch(signLessonsRepositoryProvider.future);
  final store = ref.watch(learnerStoreProvider);
  final map = <String, SessionState>{};
  for (final lesson in repo.lessons) {
    final session = await store.session(
      SignLessonsRepository.sessionIdFor(lesson.id),
    );
    if (session != null) map[lesson.id] = session;
  }
  return Map<String, SessionState>.unmodifiable(map);
});

final speechServiceProvider = Provider<SpeechService>(
  (ref) => FlutterSpeechService(),
);

final uiSpeechControllerProvider = Provider<UiSpeechController>((ref) {
  final adapter = SpeechServiceUiAdapter(ref.watch(speechServiceProvider));
  ref.onDispose(adapter.dispose);
  return adapter;
});

final appSettingsStoreProvider = Provider<AppSettingsStore>(
  (ref) => FileAppSettingsStore(),
);

class AppSettingsNotifier extends AsyncNotifier<AppSettings> {
  @override
  Future<AppSettings> build() => ref.watch(appSettingsStoreProvider).load();

  Future<void> _update(
    AppSettings Function(AppSettings current) transform,
  ) async {
    final current = state.value ?? await future;
    final next = transform(current);
    state = AsyncData(next);
    await ref.read(appSettingsStoreProvider).save(next);
  }

  Future<void> completeOnboarding({
    required String supportLocaleCode,
    required int dailyGoalMinutes,
  }) => _update(
    (s) => s.copyWith(
      onboardingCompleted: true,
      supportLocaleCode: supportLocaleCode,
      dailyGoalMinutes: dailyGoalMinutes,
    ),
  );

  Future<void> setSupportLocale(String code) =>
      _update((s) => s.copyWith(supportLocaleCode: code));

  Future<void> setDailyGoalMinutes(int minutes) =>
      _update((s) => s.copyWith(dailyGoalMinutes: minutes));

  Future<void> setDefaultSpeechRate(double rate) =>
      _update((s) => s.copyWith(defaultSpeechRate: rate));

  Future<void> setAutoPlayAudio(bool enabled) =>
      _update((s) => s.copyWith(autoPlayAudio: enabled));

  Future<void> setHighContrast(bool enabled) =>
      _update((s) => s.copyWith(highContrast: enabled));

  Future<void> setReduceMotion(bool enabled) =>
      _update((s) => s.copyWith(reduceMotion: enabled));

  Future<void> setAllowNewDespiteBacklog(bool enabled) =>
      _update((s) => s.copyWith(allowNewDespiteBacklog: enabled));

  Future<void> toggleBookmark(String conceptId) => _update((s) {
    final next = {...s.bookmarkedConceptIds};
    if (!next.add(conceptId)) next.remove(conceptId);
    return s.copyWith(bookmarkedConceptIds: next);
  });

  /// Remembers that the learner tapped a question word to see its meaning.
  Future<void> recordWordLookup(String conceptId) => _update(
    (s) => s.copyWith(
      wordLookups: {
        ...s.wordLookups,
        conceptId: (s.wordLookups[conceptId] ?? 0) + 1,
      },
    ),
  );

  /// Records a word-practice answer: a miss adds an open mistake, a correct
  /// answer clears one.
  Future<void> recordWordResult(String conceptId, {required bool correct}) =>
      _update((s) {
        final open = {...s.wordMissesOpen};
        final total = {...s.wordMissesTotal};
        if (correct) {
          final left = (open[conceptId] ?? 0) - 1;
          if (left > 0) {
            open[conceptId] = left;
          } else {
            open.remove(conceptId);
          }
        } else {
          open[conceptId] = (open[conceptId] ?? 0) + 1;
          total[conceptId] = (total[conceptId] ?? 0) + 1;
        }
        return s.copyWith(wordMissesOpen: open, wordMissesTotal: total);
      });

  Future<void> addIssueReport(Map<String, Object?> report) => _update(
    (s) => s.copyWith(
      issueReports: List.unmodifiable([...s.issueReports, report]),
    ),
  );

  Future<void> recordExamResult(Map<String, Object?> summary) => _update(
    (s) =>
        s.copyWith(examHistory: List.unmodifiable([summary, ...s.examHistory])),
  );

  Future<void> resetAllProgressAndReports() async {
    await LearnerProgressQueries.clearAllLearnerData(
      ref.read(learnerStoreProvider),
    );
    await ref.read(examHistoryStoreProvider).clearAll();
    await _update(
      (s) => s.copyWith(
        bookmarkedConceptIds: const {},
        examHistory: const [],
        wordLookups: const {},
        wordMissesOpen: const {},
        wordMissesTotal: const {},
      ),
    );
    ref.read(progressRevisionProvider.notifier).bump();
  }
}

final appSettingsProvider =
    AsyncNotifierProvider<AppSettingsNotifier, AppSettings>(
      AppSettingsNotifier.new,
    );

class ProgressRevisionNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void bump() => state++;
}

final progressRevisionProvider =
    NotifierProvider<ProgressRevisionNotifier, int>(
      ProgressRevisionNotifier.new,
    );

final learnerProgressProvider = FutureProvider<LearnerProgressSnapshot>((
  ref,
) async {
  ref.watch(progressRevisionProvider);
  final content = await ref.watch(contentRepositoryProvider.future);
  final store = ref.watch(learnerStoreProvider);
  final service = ref.watch(learningServiceProvider);
  final clock = ref.watch(clockProvider);
  final officialQuiz = store is DriftLearnerStore
      ? null
      : ref.read(officialQuizRepositoryProvider).value;
  final signs = store is DriftLearnerStore
      ? null
      : ref.read(signsRepositoryProvider).value;
  return LearnerProgressQueries.load(
    store: store,
    content: content,
    learningService: service,
    nowUtc: clock.nowUtc(),
    localOffset: DateTime.now().timeZoneOffset,
    officialQuiz: officialQuiz,
    signs: signs,
  );
});
