import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:patente_italiano/app/app_settings.dart';
import 'package:patente_italiano/app/providers.dart';
import 'package:patente_italiano/core/content/content_repository.dart';
import 'package:patente_italiano/core/content/official_quiz_repository.dart';
import 'package:patente_italiano/core/content/signs_repository.dart';
import 'package:patente_italiano/features/signs/sign_detail_screen.dart';
import 'package:patente_italiano/features/signs/signs_screen.dart';
import 'package:patente_italiano/main.dart';
import 'package:patente_italiano/ui/ui.dart';

SignsRepository _buildSignsFixture(OfficialQuizRepository official) {
  final sampleQ1 = official.questions.firstWhere((q) => q.figure != null);
  final sampleQ2 = official.questions.firstWhere(
    (q) => q.figure != null && q.id != sampleQ1.id,
  );
  final fig1 = sampleQ1.figureAssetPath!;
  final fig2 = sampleQ2.figureAssetPath!;

  return SignsRepository.fromJsonString(
    jsonEncode({
      'format': 1,
      'signs': [
        {
          'id': 'sig_curva_a_destra',
          'file': 'curva_a_destra.png',
          'asset_path_override': fig1,
          'kind': 'warning',
          'name_it': 'Curva a destra',
          'meaning_en': 'Right bend ahead',
          'meaning_ne': 'अगाडि दायाँ मोड',
          'review': 'draft',
          'license': 'CC BY-SA 4.0',
          'license_url': 'https://creativecommons.org/licenses/by-sa/4.0/',
          'author': 'Gigillo83',
          'source': 'https://commons.wikimedia.org/wiki/File:Italian_traffic_signs_-_curva_a_destra.svg',
          'official_ref': 'Fig. II.35, Art. 84',
          'quiz_ids': [sampleQ1.id, sampleQ2.id],
        },
        {
          'id': 'sig_dare_precedenza',
          'file': 'dare_precedenza.png',
          'asset_path_override': fig2,
          'kind': 'priority',
          'name_it': 'Dare precedenza',
          'meaning_en': 'Give way / yield',
          'meaning_ne': 'प्राथमिकता दिनुहोस्',
          'review': 'draft',
          'license': 'Public domain',
          'license_url': 'https://creativecommons.org/publicdomain/mark/1.0/',
          'author': 'Ministero dei Trasporti',
          'source': 'https://commons.wikimedia.org/wiki/File:Italian_traffic_signs_-_dare_precedenza.svg',
          'quiz_ids': [sampleQ2.id],
        },
        {
          'id': 'sig_divieto_di_sosta',
          'file': 'divieto_di_sosta.png',
          'asset_path_override': fig1,
          'kind': 'prohibitory',
          'name_it': 'Divieto di sosta',
          'meaning_en': 'No parking',
          'meaning_ne': 'पार्किङ निषेध',
          'review': 'draft',
          'license': 'CC BY-SA 3.0',
          'license_url': 'https://creativecommons.org/licenses/by-sa/3.0/',
          'author': 'F l a n k e r',
          'source': 'https://commons.wikimedia.org/wiki/File:Italian_traffic_signs_-_divieto_di_sosta.svg',
          'quiz_ids': <int>[],
        },
      ],
    }),
  );
}

void main() {
  late ContentRepository content;
  late OfficialQuizRepository official;
  late SignsRepository fixtureSigns;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    content = await ContentRepository.load();
    official = await OfficialQuizRepository.load();
    fixtureSigns = _buildSignsFixture(official);
  });

  testWidgets(
    'SIG-001 Signs screen opens from Dictionary & Exam sign chapters, shows grouped grid, detail TTS, quiz practice, and Add to review',
    (tester) async {
      final store = InMemoryLearnerStore();
      final clock = FakeClock(DateTime.utc(2026, 12, 22, 16));
      final speech = FakeUiSpeechController();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            learnerStoreProvider.overrideWithValue(store),
            clockProvider.overrideWithValue(clock),
            contentRepositoryProvider.overrideWith((ref) async => content),
            officialQuizRepositoryProvider.overrideWith(
              (ref) async => official,
            ),
            signsRepositoryProvider.overrideWith((ref) async => fixtureSigns),
            appSettingsStoreProvider.overrideWithValue(
              InMemoryAppSettingsStore(
                const AppSettings(onboardingCompleted: true),
              ),
            ),
            uiSpeechControllerProvider.overrideWithValue(speech),
          ],
          child: const PatenteItalianoApp(),
        ),
      );
      await tester.pumpAndSettle();

      // 1. Reachable from Dictionary tab.
      await tester.tap(find.text('Dictionary'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('dictionary_open_signs_button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('signs_group_warning')), findsOneWidget);
      expect(find.byKey(const Key('signs_group_priority')), findsOneWidget);
      final prohibitoryGroup = find.byKey(const Key('signs_group_prohibitory'));
      await tester.scrollUntilVisible(
        prohibitoryGroup,
        250,
        scrollable: find.descendant(
          of: find.byType(SignsScreen),
          matching: find.byType(Scrollable),
        ),
      );
      expect(prohibitoryGroup, findsOneWidget);

      // 2. Open Sign detail: verify EN/NE meaning, TTS, Add to review, and Practise questions.
      final firstSignCard = find.byKey(
        const Key('sign_card_sig_curva_a_destra'),
      );
      await tester.scrollUntilVisible(
        firstSignCard,
        -250,
        scrollable: find.descendant(
          of: find.byType(SignsScreen),
          matching: find.byType(Scrollable),
        ),
      );
      await tester.ensureVisible(firstSignCard);
      await tester.tap(firstSignCard);
      await tester.pumpAndSettle();

      expect(find.text('Curva a destra'), findsOneWidget);
      expect(find.text('Right bend ahead'), findsOneWidget);
      expect(find.text('अगाडि दायाँ मोड'), findsOneWidget);
      final officialRefText = find.byKey(const Key('sign_official_ref'));
      await tester.scrollUntilVisible(
        officialRefText,
        200,
        scrollable: find.byType(Scrollable).last,
      );
      expect(
        find.text('Official reference (DPR 495/1992): Fig. II.35, Art. 84'),
        findsOneWidget,
      );
      await tester.scrollUntilVisible(
        find.text('Listen'),
        -200,
        scrollable: find.byType(Scrollable).last,
      );

      // Trigger Italian TTS.
      await tester.tap(find.text('Listen'));
      await tester.pumpAndSettle();
      expect(
        speech.spokenHistory.map((h) => h.text),
        contains('Curva a destra'),
      );

      // Add to review records sign card into LearningService.
      final addReviewBtn = find.byKey(const Key('sign_add_to_review_button'));
      await tester.ensureVisible(addReviewBtn);
      await tester.tap(addReviewBtn);
      await tester.pumpAndSettle();
      expect(await store.card('sign:sig_curva_a_destra'), isNotNull);

      // Practise linked official questions for this sign.
      final practiseBtn = find.byKey(
        const Key('sign_practise_questions_button'),
      );
      await tester.ensureVisible(practiseBtn);
      await tester.tap(practiseBtn);
      await tester.pumpAndSettle();

      expect(find.text('1 / 2'), findsOneWidget);
      await tester.tap(find.byKey(const Key('sign_quiz_vero_button')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('sign_quiz_next_button')), findsOneWidget);

      // Navigate back to app shell and verify Exam sign chapter entry point too.
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();

      await tester.tap(find.text('Exam'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('exam_open_signs_button')), findsOneWidget);
      await tester.tap(find.byKey(const Key('exam_chapter_ch_01_pericolo')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('exam_chapter_open_signs_button')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('signs_group_warning')), findsOneWidget);
    },
  );

  testWidgets(
    'SIG-001 Settings > About > Road sign images shows author, CC BY-SA licence name and link, and source URL',
    (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            learnerStoreProvider.overrideWithValue(InMemoryLearnerStore()),
            contentRepositoryProvider.overrideWith((ref) async => content),
            officialQuizRepositoryProvider.overrideWith(
              (ref) async => official,
            ),
            signsRepositoryProvider.overrideWith((ref) async => fixtureSigns),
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

      await tester.tap(find.byIcon(Icons.settings_outlined).first);
      await tester.pumpAndSettle();

      final attrBtn = find.byKey(
        const Key('settings_signs_attribution_button'),
      );
      await tester.scrollUntilVisible(
        attrBtn,
        300,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.ensureVisible(attrBtn);
      await tester.pumpAndSettle();
      await tester.tap(attrBtn);
      await tester.pumpAndSettle();

      expect(find.text('Curva a destra'), findsOneWidget);
      expect(find.textContaining('Gigillo83'), findsOneWidget);
      expect(find.textContaining('CC BY-SA 4.0'), findsOneWidget);
      expect(
        find.textContaining('https://creativecommons.org/licenses/by-sa/4.0/'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'SIG-001 Signs grid and detail render cleanly at 200% text scale on 360x800 phone',
    (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            learnerStoreProvider.overrideWithValue(InMemoryLearnerStore()),
            contentRepositoryProvider.overrideWith((ref) async => content),
            officialQuizRepositoryProvider.overrideWith(
              (ref) async => official,
            ),
            signsRepositoryProvider.overrideWith((ref) async => fixtureSigns),
            appSettingsStoreProvider.overrideWithValue(
              InMemoryAppSettingsStore(
                const AppSettings(onboardingCompleted: true),
              ),
            ),
            uiSpeechControllerProvider.overrideWithValue(
              FakeUiSpeechController(),
            ),
          ],
          child: MediaQuery(
            data: const MediaQueryData(
              size: Size(360, 800),
              textScaler: TextScaler.linear(2.0),
            ),
            child: MaterialApp(
              locale: const Locale('en'),
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              theme: AppTheme.light(),
              home: const SignsScreen(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('signs_group_warning')), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(
        ProviderScope(
          key: UniqueKey(),
          overrides: [
            learnerStoreProvider.overrideWithValue(InMemoryLearnerStore()),
            contentRepositoryProvider.overrideWith((ref) async => content),
            officialQuizRepositoryProvider.overrideWith(
              (ref) async => official,
            ),
            signsRepositoryProvider.overrideWith((ref) async => fixtureSigns),
            appSettingsStoreProvider.overrideWithValue(
              InMemoryAppSettingsStore(
                const AppSettings(onboardingCompleted: true),
              ),
            ),
            uiSpeechControllerProvider.overrideWithValue(
              FakeUiSpeechController(),
            ),
          ],
          child: MediaQuery(
            data: const MediaQueryData(
              size: Size(360, 800),
              textScaler: TextScaler.linear(2.0),
            ),
            child: MaterialApp(
              locale: const Locale('en'),
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              theme: AppTheme.light(),
              home: const SignDetailScreen(signId: 'sig_curva_a_destra'),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Curva a destra'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  test('SIG-002 bundled signs include DPR 495/1992 official_ref entries and enhanced quiz_ids links', () async {
    final realSigns = await SignsRepository.load();
    // Curated set: one sign per numeric family, only signs used by exam questions.
    expect(realSigns.signs.length, greaterThanOrEqualTo(250));
    final withRef = realSigns.signs
        .where((s) => s.officialRef != null && s.officialRef!.isNotEmpty)
        .length;
    final withQuiz = realSigns.signs.where((s) => s.quizIds.isNotEmpty).length;
    expect(withRef, greaterThanOrEqualTo(120));
    expect(withQuiz, realSigns.signs.length);
  });
}
