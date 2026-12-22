import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning/learning.dart';
import 'package:learning/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:patente_italiano/app/app_settings.dart';
import 'package:patente_italiano/app/providers.dart';
import 'package:patente_italiano/core/content/content_repository.dart';
import 'package:patente_italiano/main.dart';
import 'package:patente_italiano/ui/ui.dart';

/// Builds a 3-lesson test pack fixture with lessons deliberately stored out of
/// order (`order: 3, 1, 2`) so sorting, prerequisite locking, independent
/// per-lesson resume, and cross-lesson review sessions are all verified.
ContentRepository _buildThreeLessonPack() {
  Map<String, Object?> concept({
    required String id,
    required String lemmaIt,
    required String articleIt,
    required String meaningEn,
    required String meaningNe,
    required String defIt,
    required String exampleIt,
  }) => {
    'id': id,
    'lemma_it': lemmaIt,
    'pos': 'noun',
    'article_it': articleIt,
    'definition_it': defIt,
    'example_it': exampleIt,
    'example_en': 'Example for $meaningEn.',
    'source_ids': ['src_cds'],
    'status': 'draft',
    'meaning_en': meaningEn,
    'meaning_ne': meaningNe,
  };

  List<Map<String, Object?>> fourSteps({
    required String prefix,
    required String conceptA,
    required String labelAIt,
    required String meaningAEn,
    required String distractorEn,
    required String conceptB,
    required String lemmaBIt,
    required String meaningBEn,
    required String tfStatementIt,
  }) => [
    {
      'id': '${prefix}_01_discover',
      'type': 'discover',
      'concept_id': conceptA,
      'skill': 'meaningRecall',
      'direction': 'itToSupport',
      'prompt': {'it': labelAIt},
    },
    {
      'id': '${prefix}_02_choice',
      'type': 'choice',
      'concept_id': conceptA,
      'skill': 'meaningRecall',
      'direction': 'itToSupport',
      'prompt': {'it': labelAIt, 'en': 'Choose the meaning'},
      'options': [
        {
          'id': 'a',
          'text': {'en': meaningAEn},
        },
        {
          'id': 'b',
          'text': {'en': distractorEn},
        },
      ],
      'answer': {'correct_option_id': 'a'},
      'feedback': {'en': '$labelAIt means $meaningAEn.'},
    },
    {
      'id': '${prefix}_03_typed',
      'type': 'typed',
      'concept_id': conceptB,
      'skill': 'production',
      'direction': 'supportToIt',
      'prompt': {'en': 'Type the Italian for "$meaningBEn"'},
      'answer': {
        'accepted': [lemmaBIt],
      },
      'policy': {'forgive_articles': true},
      'feedback': {'en': 'Italian term: $lemmaBIt.'},
    },
    {
      'id': '${prefix}_04_tf',
      'type': 'true_false',
      'concept_id': conceptB,
      'skill': 'ruleUnderstanding',
      'direction': 'itToSupport',
      'prompt': {'it': tfStatementIt, 'en': 'True or false?'},
      'answer': {'value': true},
      'feedback': {'en': 'Vero — $meaningBEn rule applies.'},
    },
  ];

  final pack = {
    'format': 1,
    'pack_id': 'test-multi-lesson-pack',
    'version': '0.2.0-test',
    'content_status': 'draft',
    'images': <Object?>[],
    'concepts': [
      concept(
        id: 'con_strada',
        lemmaIt: 'strada',
        articleIt: 'la',
        meaningEn: 'road',
        meaningNe: 'सडक',
        defIt: 'Area ad uso pubblico destinata alla circolazione.',
        exampleIt: 'La strada è aperta al traffico.',
      ),
      concept(
        id: 'con_corsia',
        lemmaIt: 'corsia',
        articleIt: 'la',
        meaningEn: 'lane',
        meaningNe: 'लेन',
        defIt: 'Parte longitudinale della strada.',
        exampleIt: 'Resta nella tua corsia.',
      ),
      concept(
        id: 'con_segnale',
        lemmaIt: 'segnale',
        articleIt: 'il',
        meaningEn: 'road sign',
        meaningNe: 'सडक संकेत',
        defIt: 'Indicazione stradale per chi guida.',
        exampleIt: 'Rispetta il segnale di pericolo.',
      ),
      concept(
        id: 'con_divieto',
        lemmaIt: 'divieto',
        articleIt: 'il',
        meaningEn: 'prohibition',
        meaningNe: 'निषेध',
        defIt: 'Prescrizione che vieta un comportamento.',
        exampleIt: 'Il segnale indica un divieto di sosta.',
      ),
      concept(
        id: 'con_precedenza',
        lemmaIt: 'precedenza',
        articleIt: 'la',
        meaningEn: 'right of way',
        meaningNe: 'प्राथमिकता',
        defIt: 'Diritto di passare prima di altri veicoli.',
        exampleIt: 'Dare precedenza a destra.',
      ),
      concept(
        id: 'con_semaforo',
        lemmaIt: 'semaforo',
        articleIt: 'il',
        meaningEn: 'traffic light',
        meaningNe: 'ट्राफिक बत्ती',
        defIt: 'Dispositivo luminoso che regola il traffico.',
        exampleIt: 'Fermati quando il semaforo è rosso.',
      ),
    ],
    // Deliberately unsorted (3, 1, 2) to verify sorting by `order`.
    'lessons': [
      {
        'id': 'les_03',
        'order': 3,
        'topic_id': 'top_priority',
        'status': 'draft',
        'title': {
          'it': 'La precedenza',
          'en': 'Right of way',
          'ne': 'प्राथमिकता',
        },
        'concept_ids': ['con_precedenza', 'con_semaforo'],
        'steps': fourSteps(
          prefix: 'l3',
          conceptA: 'con_precedenza',
          labelAIt: 'la precedenza',
          meaningAEn: 'right of way',
          distractorEn: 'traffic light',
          conceptB: 'con_semaforo',
          lemmaBIt: 'semaforo',
          meaningBEn: 'traffic light',
          tfStatementIt: 'Con il semaforo rosso bisogna fermarsi.',
        ),
      },
      {
        'id': 'les_01',
        'order': 1,
        'topic_id': 'top_road',
        'status': 'draft',
        'title': {'it': 'La strada', 'en': 'The road', 'ne': 'सडक'},
        'concept_ids': ['con_strada', 'con_corsia'],
        'steps': fourSteps(
          prefix: 'l1',
          conceptA: 'con_strada',
          labelAIt: 'la strada',
          meaningAEn: 'road',
          distractorEn: 'lane',
          conceptB: 'con_corsia',
          lemmaBIt: 'corsia',
          meaningBEn: 'lane',
          tfStatementIt: 'La corsia permette il transito di una sola fila.',
        ),
      },
      {
        'id': 'les_02',
        'order': 2,
        'topic_id': 'top_signs',
        'status': 'draft',
        'title': {'it': 'I segnali', 'en': 'Road signs', 'ne': 'संकेतहरू'},
        'concept_ids': ['con_segnale', 'con_divieto'],
        'steps': fourSteps(
          prefix: 'l2',
          conceptA: 'con_segnale',
          labelAIt: 'il segnale',
          meaningAEn: 'road sign',
          distractorEn: 'prohibition',
          conceptB: 'con_divieto',
          lemmaBIt: 'divieto',
          meaningBEn: 'prohibition',
          tfStatementIt: 'Il segnale di divieto impone un limite.',
        ),
      },
    ],
  };

  return ContentRepository.fromJson(jsonEncode(pack));
}

Future<void> _scrollToKey(WidgetTester tester, Key key) async {
  final finder = find.byKey(key);
  await tester.scrollUntilVisible(
    finder,
    200,
    scrollable: find.byType(Scrollable).last,
  );
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
}

Future<void> _answerCurrentExerciseCorrectly(
  WidgetTester tester, {
  required String typedFallback,
}) async {
  if (find.byKey(const Key('lesson_discover_continue')).evaluate().isNotEmpty) {
    await tester.tap(find.byKey(const Key('lesson_discover_continue')));
    await tester.pumpAndSettle();
    return;
  }
  if (find.byKey(const Key('option_a')).evaluate().isNotEmpty) {
    await tester.tap(find.byKey(const Key('option_a')));
    await tester.pumpAndSettle();
  } else if (find
      .byKey(const Key('lesson_typed_input'))
      .evaluate()
      .isNotEmpty) {
    await tester.enterText(
      find.byKey(const Key('lesson_typed_input')),
      typedFallback,
    );
    await tester.pumpAndSettle();
  } else if (find.byKey(const Key('lesson_tf_true')).evaluate().isNotEmpty) {
    await tester.tap(find.byKey(const Key('lesson_tf_true')));
    await tester.pumpAndSettle();
  }
  await tester.tap(find.byKey(const Key('lesson_check_button')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('feedback_continue_button')));
  await tester.pumpAndSettle();
}

void main() {
  late ContentRepository threeLessonPack;

  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    threeLessonPack = _buildThreeLessonPack();
  });

  test('AG-006 ICU plurals for multi-lesson path and review queue', () async {
    final en = await AppLocalizations.delegate.load(const Locale('en'));
    expect(en.homePathCountHeading(1), 'Learning path · 1 lesson');
    expect(en.homePathCountHeading(3), 'Learning path · 3 lessons');
    expect(en.reviewQueueBreakdown(1), '1 card ready across your lessons');
    expect(en.reviewQueueBreakdown(3), '3 cards ready across your lessons');

    final it = await AppLocalizations.delegate.load(const Locale('it'));
    expect(it.homePathCountHeading(1), 'Percorso · 1 lezione');
    expect(it.homePathCountHeading(3), 'Percorso · 3 lezioni');
    expect(it.reviewQueueBreakdown(1), '1 scheda pronta dalle tue lezioni');
    expect(it.reviewQueueBreakdown(3), '3 schede pronte dalle tue lezioni');

    final ne = await AppLocalizations.delegate.load(const Locale('ne'));
    expect(ne.homePathCountHeading(1), 'अध्ययन मार्ग · 1 पाठ');
    expect(ne.homePathCountHeading(3), 'अध्ययन मार्ग · 3 पाठहरू');
    expect(ne.reviewQueueBreakdown(1), 'तपाईँका पाठहरूबाट 1 कार्ड तयार छ');
    expect(ne.reviewQueueBreakdown(3), 'तपाईँका पाठहरूबाट 3 कार्डहरू तयार छन्');
  });

  testWidgets(
    'AG-006 Home renders all 3 lessons sorted by order with prerequisite locking',
    (tester) async {
      tester.view.physicalSize = const Size(420, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final store = InMemoryLearnerStore();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            learnerStoreProvider.overrideWithValue(store),
            contentRepositoryProvider.overrideWith(
              (ref) async => threeLessonPack,
            ),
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

      expect(find.text('Learning path · 3 lessons'), findsOneWidget);

      final card1 = find.byKey(const Key('home_lesson_card_les_01'));
      final card2 = find.byKey(const Key('home_lesson_card_les_02'));
      final card3 = find.byKey(const Key('home_lesson_card_les_03'));

      expect(card1, findsOneWidget);
      expect(card2, findsOneWidget);
      expect(card3, findsOneWidget);

      // Verify ascending visual order (1 -> 2 -> 3) despite unsorted JSON.
      expect(tester.getRect(card1).top, lessThan(tester.getRect(card2).top));
      expect(tester.getRect(card2).top, lessThan(tester.getRect(card3).top));

      // Lesson 1 unlocked; Lessons 2 & 3 locked with prerequisite hints.
      final cta1 = tester.widget<FilledButton>(
        find.byKey(const Key('home_lesson_cta_les_01')),
      );
      final cta2 = tester.widget<FilledButton>(
        find.byKey(const Key('home_lesson_cta_les_02')),
      );
      final cta3 = tester.widget<FilledButton>(
        find.byKey(const Key('home_lesson_cta_les_03')),
      );
      expect(cta1.onPressed, isNotNull);
      expect(cta2.onPressed, isNull);
      expect(cta3.onPressed, isNull);

      expect(find.text('Complete “La strada” to unlock'), findsOneWidget);
      expect(find.text('Complete “I segnali” to unlock'), findsOneWidget);
    },
  );

  testWidgets(
    'AG-006 Independent per-lesson resume and sequential prerequisite unlock',
    (tester) async {
      tester.view.physicalSize = const Size(420, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final store = InMemoryLearnerStore();
      final clock = FakeClock(DateTime.utc(2026, 12, 22, 10));

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            learnerStoreProvider.overrideWithValue(store),
            clockProvider.overrideWithValue(clock),
            contentRepositoryProvider.overrideWith(
              (ref) async => threeLessonPack,
            ),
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

      // Start Lesson 1 and complete 2 of 4 steps, then save & exit.
      await tester.tap(find.byKey(const Key('home_lesson_cta_les_01')));
      await tester.pumpAndSettle();
      expect(find.text('1 / 4'), findsOneWidget);
      await _answerCurrentExerciseCorrectly(tester, typedFallback: 'corsia');
      expect(find.text('2 / 4'), findsOneWidget);
      await _answerCurrentExerciseCorrectly(tester, typedFallback: 'corsia');
      expect(find.text('3 / 4'), findsOneWidget);

      await tester.tap(find.byKey(const Key('lesson_exit_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('lesson_confirm_exit_button')));
      await tester.pumpAndSettle();

      // Back on Home: Lesson 1 shows Resume (Step 2 of 4); Lesson 2 still locked.
      expect(find.text('Resume lesson'), findsOneWidget);
      expect(find.textContaining('Step 2 of 4'), findsOneWidget);
      expect(
        tester
            .widget<FilledButton>(
              find.byKey(const Key('home_lesson_cta_les_02')),
            )
            .onPressed,
        isNull,
      );

      // Resume Lesson 1 -> opens directly at step 3 / 4, finish remaining steps.
      await tester.tap(find.byKey(const Key('home_lesson_cta_les_01')));
      await tester.pumpAndSettle();
      expect(find.text('3 / 4'), findsOneWidget);
      await _answerCurrentExerciseCorrectly(tester, typedFallback: 'corsia');
      expect(find.text('4 / 4'), findsOneWidget);
      await _answerCurrentExerciseCorrectly(tester, typedFallback: 'corsia');
      expect(find.text('Session complete'), findsWidgets);

      await tester.tap(find.byKey(const Key('lesson_back_home_button')));
      await tester.pumpAndSettle();

      // Lesson 1 is Completed; Lesson 2 is now unlocked; Lesson 3 still locked.
      expect(find.text('Completed'), findsOneWidget);
      expect(find.text('Practise again'), findsOneWidget);
      expect(
        tester
            .widget<FilledButton>(
              find.byKey(const Key('home_lesson_cta_les_02')),
            )
            .onPressed,
        isNotNull,
      );
      expect(
        tester
            .widget<FilledButton>(
              find.byKey(const Key('home_lesson_cta_les_03')),
            )
            .onPressed,
        isNull,
      );

      // Start Lesson 2, complete 1 step, exit -> independent resume for Lesson 2.
      await _scrollToKey(tester, const Key('home_lesson_cta_les_02'));
      await tester.tap(find.byKey(const Key('home_lesson_cta_les_02')));
      await tester.pumpAndSettle();
      expect(find.text('1 / 4'), findsOneWidget);
      await _answerCurrentExerciseCorrectly(tester, typedFallback: 'divieto');
      expect(find.text('2 / 4'), findsOneWidget);

      await tester.tap(find.byKey(const Key('lesson_exit_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('lesson_confirm_exit_button')));
      await tester.pumpAndSettle();

      expect(find.textContaining('Step 4 of 4'), findsOneWidget);
      expect(find.textContaining('Step 1 of 4'), findsOneWidget);
      expect(find.text('Resume lesson'), findsOneWidget);

      // Resuming Lesson 2 lands back at 2 / 4.
      await _scrollToKey(tester, const Key('home_lesson_cta_les_02'));
      await tester.tap(find.byKey(const Key('home_lesson_cta_les_02')));
      await tester.pumpAndSettle();
      expect(find.text('2 / 4'), findsOneWidget);
    },
  );

  testWidgets(
    'AG-006 Review Hub runs a single session over all due cards across all 3 lessons',
    (tester) async {
      final store = InMemoryLearnerStore();
      final clock = FakeClock(DateTime.utc(2026, 12, 22, 12));
      final configId = const Scheduler().config.id;

      // Seed 3 due cards: one from Lesson 1, one from Lesson 2 (with an
      // unresolved high-confidence misconception), and one from Lesson 3.
      final l1Card = CardState(
        cardId: 'con_strada|meaningRecall|itToSupport|v1',
        status: CardStatus.review,
        schedulerConfig: configId,
        stability: 2.0,
        difficulty: 5.0,
        due: DateTime.utc(2026, 12, 22, 10),
        lastReview: DateTime.utc(2026, 12, 20, 10),
        reps: 2,
      );
      final l2Card = CardState(
        cardId: 'con_divieto|production|supportToIt|v1',
        status: CardStatus.relearning,
        schedulerConfig: configId,
        stability: 0.5,
        difficulty: 6.5,
        step: 0,
        due: DateTime.utc(2026, 12, 22, 11),
        lastReview: DateTime.utc(2026, 12, 22, 10, 50),
        reps: 2,
        lapses: 1,
      );
      final l3Card = CardState(
        cardId: 'con_semaforo|ruleUnderstanding|itToSupport|v1',
        status: CardStatus.review,
        schedulerConfig: configId,
        stability: 3.0,
        difficulty: 4.5,
        due: DateTime.utc(2026, 12, 22, 11, 30),
        lastReview: DateTime.utc(2026, 12, 19, 11, 30),
        reps: 3,
      );

      await store.putCard(l1Card);
      await store.putCard(l2Card);
      await store.putCard(l3Card);
      await store.appendEvent(
        ReviewEvent(
          eventId: 'evt_misconception_l2',
          sessionId: 'lesson:les_02',
          cardId: l2Card.cardId,
          kind: EventKind.scored,
          at: DateTime.utc(2026, 12, 22, 10, 50),
          rating: Rating.again,
          grade: Grade.incorrect,
          confidence: Confidence.knowWell,
          highConfidenceError: true,
          before: l2Card,
          after: l2Card,
          contentVersion: threeLessonPack.version,
        ),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            learnerStoreProvider.overrideWithValue(store),
            clockProvider.overrideWithValue(clock),
            contentRepositoryProvider.overrideWith(
              (ref) async => threeLessonPack,
            ),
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

      // Open Review tab and verify cross-lesson due count & breakdown chips.
      await tester.tap(find.text('Review'));
      await tester.pumpAndSettle();

      expect(find.text('3 cards due for review'), findsOneWidget);
      expect(find.text('3 cards ready across your lessons'), findsOneWidget);
      expect(find.byKey(const Key('review_due_lesson_les_01')), findsOneWidget);
      expect(find.byKey(const Key('review_due_lesson_les_02')), findsOneWidget);
      expect(find.byKey(const Key('review_due_lesson_les_03')), findsOneWidget);

      // Start review session over all 3 due cards.
      await tester.tap(find.byKey(const Key('review_start_due_button')));
      await tester.pumpAndSettle();

      // Card 1 / 3 must be the unresolved misconception from Lesson 2.
      expect(find.text('1 / 3'), findsOneWidget);
      expect(find.text('Priority review'), findsOneWidget);
      await _answerCurrentExerciseCorrectly(tester, typedFallback: 'divieto');

      // Card 2 / 3 (scheduled review across remaining lessons).
      expect(find.text('2 / 3'), findsOneWidget);
      expect(find.text('Scheduled review'), findsOneWidget);
      await _answerCurrentExerciseCorrectly(tester, typedFallback: 'divieto');

      // Card 3 / 3.
      expect(find.text('3 / 3'), findsOneWidget);
      expect(find.text('Scheduled review'), findsOneWidget);
      await _answerCurrentExerciseCorrectly(tester, typedFallback: 'divieto');

      expect(find.text('Session complete'), findsWidgets);
      expect(
        find.text('Completed 3 steps · 3 independent recalls'),
        findsOneWidget,
      );

      // All 3 due cards were rescheduled into the future -> 0 due now.
      expect(await store.dueCards(clock.nowUtc()), isEmpty);

      await tester.tap(find.byKey(const Key('lesson_back_home_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Review'));
      await tester.pumpAndSettle();
      expect(find.text('All caught up for now'), findsOneWidget);
    },
  );

  testWidgets(
    'AG-006 Multi-lesson Home and Review render cleanly at 200% text scale (360x800)',
    (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final store = InMemoryLearnerStore();
      final clock = FakeClock(DateTime.utc(2026, 12, 22, 12));
      await store.putCard(
        CardState(
          cardId: 'con_strada|meaningRecall|itToSupport|v1',
          status: CardStatus.review,
          schedulerConfig: const Scheduler().config.id,
          due: DateTime.utc(2026, 12, 22, 10),
          reps: 2,
        ),
      );
      await store.putCard(
        CardState(
          cardId: 'con_divieto|production|supportToIt|v1',
          status: CardStatus.review,
          schedulerConfig: const Scheduler().config.id,
          due: DateTime.utc(2026, 12, 22, 11),
          reps: 1,
        ),
      );

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(
            size: Size(360, 800),
            textScaler: TextScaler.linear(2.0),
          ),
          child: ProviderScope(
            overrides: [
              learnerStoreProvider.overrideWithValue(store),
              clockProvider.overrideWithValue(clock),
              contentRepositoryProvider.overrideWith(
                (ref) async => threeLessonPack,
              ),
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
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      final reviewNav = find.text('Review (2)');
      await tester.ensureVisible(reviewNav);
      await tester.pumpAndSettle();
      await tester.tap(reviewNav);
      await tester.pumpAndSettle();
      expect(find.text('2 cards due for review'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
