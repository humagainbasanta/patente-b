import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning/learning.dart';
import 'package:learning/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:patente_italiano/app/app_settings.dart';
import 'package:patente_italiano/app/providers.dart';
import 'package:patente_italiano/core/content/content_repository.dart';
import 'package:patente_italiano/features/review/review_screen.dart';
import 'package:patente_italiano/main.dart';
import 'package:patente_italiano/ui/ui.dart';

Future<void> _seedStrugglingCards(
  InMemoryLearnerStore store,
  DateTime nowUtc,
  String contentVersion,
) async {
  final configId = const Scheduler().config.id;
  final futureDue = nowUtc.add(const Duration(days: 2));

  // Card 1: voc_corsia production — missed twice in the last 5 tries.
  final corsiaCard = CardState(
    cardId: 'voc_corsia|production|supportToIt|v1',
    status: CardStatus.review,
    schedulerConfig: configId,
    due: futureDue,
    reps: 2,
    lapses: 1,
  );
  await store.putCard(corsiaCard);
  await store.appendEvent(
    ReviewEvent(
      eventId: 'evt_corsia_miss_1',
      sessionId: 'lesson:les_road_01',
      cardId: corsiaCard.cardId,
      kind: EventKind.scored,
      at: nowUtc.subtract(const Duration(hours: 3)),
      rating: Rating.again,
      grade: Grade.incorrect,
      before: corsiaCard,
      after: corsiaCard,
      contentVersion: contentVersion,
    ),
  );
  await store.appendEvent(
    ReviewEvent(
      eventId: 'evt_corsia_miss_2',
      sessionId: 'lesson:les_road_01',
      cardId: corsiaCard.cardId,
      kind: EventKind.scored,
      at: nowUtc.subtract(const Duration(hours: 2)),
      rating: Rating.again,
      grade: Grade.incorrect,
      before: corsiaCard,
      after: corsiaCard,
      contentVersion: contentVersion,
    ),
  );

  // Card 2: voc_semaforo production — missed once with "I know this well".
  final semaforoCard = CardState(
    cardId: 'voc_semaforo|production|supportToIt|v1',
    status: CardStatus.review,
    schedulerConfig: configId,
    due: futureDue,
    reps: 1,
  );
  await store.putCard(semaforoCard);
  await store.appendEvent(
    ReviewEvent(
      eventId: 'evt_semaforo_hce',
      sessionId: 'lesson:les_road_01',
      cardId: semaforoCard.cardId,
      kind: EventKind.scored,
      at: nowUtc.subtract(const Duration(hours: 1)),
      rating: Rating.again,
      grade: Grade.incorrect,
      confidence: Confidence.knowWell,
      highConfidenceError: true,
      before: semaforoCard,
      after: semaforoCard,
      contentVersion: contentVersion,
    ),
  );
}

Future<void> _completeCurrentTypedStep(WidgetTester tester) async {
  final text = find.textContaining('traffic lane').evaluate().isNotEmpty
      ? 'la corsia'
      : 'il semaforo';
  await tester.enterText(find.byKey(const Key('lesson_typed_input')), text);
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('lesson_check_button')));
  await tester.pumpAndSettle();
  expect(find.text('Correct'), findsOneWidget);
  await tester.tap(find.byKey(const Key('feedback_continue_button')));
  await tester.pumpAndSettle();
}

void main() {
  late ContentRepository content;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    content = await ContentRepository.load();
  });

  test('AG-008 Needs practice ICU plurals in en, it, and ne', () async {
    final en = await AppLocalizations.delegate.load(const Locale('en'));
    expect(en.reviewNeedsPracticeTitle, 'Needs practice');
    expect(en.reviewNeedsPracticeCount(1), '1 card needs extra practice');
    expect(en.reviewNeedsPracticeCount(3), '3 cards need extra practice');

    final it = await AppLocalizations.delegate.load(const Locale('it'));
    expect(it.reviewNeedsPracticeTitle, 'Da esercitare');
    expect(it.reviewNeedsPracticeCount(1), '1 scheda richiede più pratica');
    expect(it.reviewNeedsPracticeCount(3), '3 schede richiedono più pratica');

    final ne = await AppLocalizations.delegate.load(const Locale('ne'));
    expect(ne.reviewNeedsPracticeTitle, 'अभ्यास आवश्यक');
    expect(ne.reviewNeedsPracticeCount(1), '1 कार्डमा थप अभ्यास आवश्यक छ');
    expect(ne.reviewNeedsPracticeCount(3), '3 कार्डहरूमा थप अभ्यास आवश्यक छ');
  });

  testWidgets(
    'AG-008 Review hub hides Needs practice when no cards are struggling',
    (tester) async {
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

      await tester.tap(find.text('Review'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('review_needs_practice_card')), findsNothing);
    },
  );

  testWidgets(
    'AG-008 Review hub shows Needs practice for struggling cards, runs a practice session, and clears them after 2 correct recalls in a row',
    (tester) async {
      final store = InMemoryLearnerStore();
      final clock = FakeClock(DateTime.utc(2026, 12, 22, 12));
      await _seedStrugglingCards(store, clock.nowUtc(), content.version);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            learnerStoreProvider.overrideWithValue(store),
            clockProvider.overrideWithValue(clock),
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

      // Open Review Hub: neither card is due, yet Needs practice surfaces both!
      await tester.tap(find.text('Review'));
      await tester.pumpAndSettle();
      expect(find.text('All caught up for now'), findsOneWidget);
      expect(
        find.byKey(const Key('review_needs_practice_card')),
        findsOneWidget,
      );
      expect(find.text('Needs practice'), findsOneWidget);
      expect(find.text('2 cards need extra practice'), findsOneWidget);
      expect(
        find.byKey(const Key('review_struggling_concept_voc_corsia')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('review_struggling_concept_voc_semaforo')),
        findsOneWidget,
      );

      // Session 1: practise both struggling cards (streak becomes 1).
      final startBtn = find.byKey(const Key('review_start_struggling_button'));
      await tester.ensureVisible(startBtn);
      await tester.tap(startBtn);
      await tester.pumpAndSettle();

      expect(find.text('1 / 2'), findsOneWidget);
      expect(find.text('Priority review'), findsOneWidget);
      await _completeCurrentTypedStep(tester);

      expect(find.text('2 / 2'), findsOneWidget);
      await _completeCurrentTypedStep(tester);
      expect(find.text('Session complete'), findsWidgets);

      await tester.tap(find.byKey(const Key('lesson_back_home_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Review'));
      await tester.pumpAndSettle();

      // Recovery streak is 2, so after 1 correct pass both still need practice.
      expect(
        find.byKey(const Key('review_needs_practice_card')),
        findsOneWidget,
      );

      // Session 2: second independent correct recall clears both cards!
      clock.advance(const Duration(minutes: 5));
      await tester.ensureVisible(startBtn);
      await tester.tap(startBtn);
      await tester.pumpAndSettle();
      await _completeCurrentTypedStep(tester);
      await _completeCurrentTypedStep(tester);
      expect(find.text('Session complete'), findsWidgets);

      await tester.tap(find.byKey(const Key('lesson_back_home_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Review'));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('review_needs_practice_card')), findsNothing);
    },
  );

  testWidgets(
    'AG-008 Review hub Needs practice renders cleanly at 200% text scale (360x800)',
    (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final store = InMemoryLearnerStore();
      final clock = FakeClock(DateTime.utc(2026, 12, 22, 12));
      await _seedStrugglingCards(store, clock.nowUtc(), content.version);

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
        ),
      );
      await tester.pumpAndSettle();

      final reviewNav = find.text('Review');
      await tester.ensureVisible(reviewNav);
      await tester.pumpAndSettle();
      await tester.tap(reviewNav);
      await tester.pumpAndSettle();

      final needsPracticeCard = find.byKey(
        const Key('review_needs_practice_card'),
      );
      await tester.scrollUntilVisible(
        needsPracticeCard,
        200,
        scrollable: find.descendant(
          of: find.byType(ReviewScreen),
          matching: find.byType(Scrollable),
        ),
      );
      await tester.pumpAndSettle();

      expect(needsPracticeCard, findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
