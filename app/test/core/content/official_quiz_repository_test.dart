import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning/learning.dart';
import 'package:learning/testing.dart';
import 'package:patente_italiano/app/app_settings.dart';
import 'package:patente_italiano/app/providers.dart';
import 'package:patente_italiano/core/content/content_repository.dart';
import 'package:patente_italiano/core/content/official_quiz_repository.dart';
import 'package:patente_italiano/core/db/drift_learner_store.dart';
import 'package:patente_italiano/core/db/learner_database.dart';
import 'package:patente_italiano/main.dart';
import 'package:patente_italiano/ui/ui.dart';

void main() {
  late ContentRepository content;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    content = await ContentRepository.load();
  });

  test('bundled official Ministry A/B bank loads 7,020 questions, 25 chapters, and figures', () async {
    final repo = await OfficialQuizRepository.load();
    expect(repo.chapters, hasLength(25));
    expect(repo.questions, hasLength(7020));
    expect(repo.chapters.where((c) => c.isSigns), hasLength(9));
    expect(repo.chapters.fold<int>(0, (sum, c) => sum + c.questionCount), 7020);
    expect(
      repo.attributionText,
      'Domande e figure: Ministero delle Infrastrutture e dei Trasporti, licenza CC BY 3.0',
    );

    // Every chapter has Italian, English, and Nepali (draft) titles.
    for (final ch in repo.chapters) {
      expect(ch.title('it'), isNotEmpty);
      expect(ch.title('en'), isNotEmpty);
      expect(ch.title('ne'), isNotEmpty);
      expect(ch.questionCount, greaterThan(0));
    }

    // Sample figure assets exist in the Flutter asset bundle.
    final withFigures = repo.questions
        .where((q) => q.figure != null)
        .take(5)
        .toList();
    expect(withFigures, hasLength(5));
    for (final q in withFigures) {
      final data = await rootBundle.load(q.figureAssetPath!);
      expect(data.lengthInBytes, greaterThan(0));
    }
  });

  test('official question attempts persist via existing LearningService and DriftLearnerStore', () async {
    final repo = await OfficialQuizRepository.load();
    final q = repo.questions.first;
    final db = LearnerDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final store = DriftLearnerStore(db);
    final clock = FakeClock(DateTime.utc(2026, 12, 22, 12));
    final service = LearningService(store, clock);

    final res = await service.recordAttempt(
      AttemptCommand(
        attemptId: 'att_official_1',
        sessionId: 'official:${q.chapterId}',
        cardId: q.cardId,
        mode: AttemptMode.retrieval,
        response: TrueFalseResponse(expected: q.answer, answer: q.answer),
        contentVersion: 'official-ab-1',
      ),
    );
    expect(res.event.kind, EventKind.scored);
    expect(res.event.independentCorrect, isTrue);

    final persisted = await store.card(q.cardId);
    expect(persisted, isNotNull);
    expect(persisted!.reps, 1);
    expect(OfficialQuizRepository.questionIdFromCardId(q.cardId), q.id);
  });

  testWidgets('Settings > About displays CC BY 3.0 Ministry attribution', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          learnerStoreProvider.overrideWithValue(InMemoryLearnerStore()),
          contentRepositoryProvider.overrideWith((ref) async => content),
          appSettingsStoreProvider.overrideWithValue(
            InMemoryAppSettingsStore(
              const AppSettings(onboardingCompleted: true),
            ),
          ),
          uiSpeechControllerProvider.overrideWithValue(
            FakeUiSpeechController(),
          ),
        ],
        child: const PatenteItalianoApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('app_shell_settings_button')));
    await tester.pumpAndSettle();

    final aboutCard = find.byKey(const Key('settings_about_card'));
    await tester.scrollUntilVisible(
      aboutCard,
      250,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.ensureVisible(aboutCard);
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Domande e figure: Ministero delle Infrastrutture e dei Trasporti, licenza CC BY 3.0',
      ),
      findsOneWidget,
    );
  });
}
