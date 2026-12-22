import 'dart:convert';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:patente_italiano/app/app_settings.dart';
import 'package:patente_italiano/app/providers.dart';
import 'package:patente_italiano/core/content/content_repository.dart';
import 'package:patente_italiano/core/content/official_explanations_repository.dart';
import 'package:patente_italiano/core/content/official_quiz_repository.dart';
import 'package:patente_italiano/core/content/signs_repository.dart';
import 'package:patente_italiano/features/exam/exam_screen.dart';
import 'package:patente_italiano/features/signs/sign_detail_screen.dart';
import 'package:patente_italiano/ui/ui.dart';

OfficialQuizRepository _fixture(String sampleFigure) {
  final chaptersJson = jsonEncode({
    'license': 'CC BY 3.0',
    'attribution': OfficialQuizRepository.attribution,
    'chapters': [
      {
        'id': 'ch_01_pericolo',
        'order': 1,
        'group': 'signs',
        'source_name': 'Segnali di pericolo',
        'title_it': 'Segnali di pericolo',
        'title_en': 'Warning signs',
        'title_ne': 'खतराका सङ्केतहरू',
        'review': 'draft',
      },
    ],
  });
  final questions = [
    {
      'id': 8801,
      'quesito_id': 801,
      'chapter': 'Segnali di pericolo',
      'text':
          'Il segnale raffigurato preannuncia una curva pericolosa a destra.',
      'answer': true,
      'figure': sampleFigure,
      'page': 1,
    },
    {
      'id': 8802,
      'quesito_id': 802,
      'chapter': 'Segnali di pericolo',
      'text': 'Il segnale indica un tratto di strada rettilineo.',
      'answer': false,
      'figure': null,
      'page': 1,
    },
  ];
  return OfficialQuizRepository.fromJsonStrings(
    quizJson: jsonEncode({'questions': questions}),
    chaptersJson: chaptersJson,
  );
}

SignsRepository _signsFixture() => SignsRepository.fromJsonString(
  jsonEncode({
    'signs': [
      {
        'id': 'sig_curva_dx_test',
        'file': 'sig_curva_pericolosa_a_destra.png',
        'kind': 'warning',
        'name_it': 'Curva pericolosa a destra',
        'meaning_en': 'Dangerous bend to the right',
        'meaning_ne': 'दायाँतिरको खतरनाक घुम्ती',
        'review': 'approved',
        'license': 'CC0 1.0',
        'author': 'Wikimedia Commons',
        'source': 'https://commons.wikimedia.org/wiki/File:test.svg',
        'quiz_ids': [8801],
      },
    ],
  }),
);

void main() {
  late ContentRepository content;
  late String sampleFigure;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    content = await ContentRepository.load();
    final realOfficial = await OfficialQuizRepository.load();
    sampleFigure = realOfficial.questions
        .firstWhere((q) => q.figure != null)
        .figure!;
  });

  test('AG-011C OfficialExplanationsRepository.load returns empty gracefully when explanations.json is absent', () async {
    final repo = await OfficialExplanationsRepository.load();
    expect(repo.forQuestion(999999), isNull);
  });

  testWidgets(
    'AG-011C Chapter practice shows Why explanation when present, About this sign link to SignDetailScreen, and falls back cleanly when missing',
    (tester) async {
      final official = _fixture(sampleFigure);
      final signs = _signsFixture();
      final explanations = OfficialExplanationsRepository.fromJsonString(
        jsonEncode({
          '8801': {
            'why_it':
                'Il triangolo rosso segnala una curva pericolosa a destra.',
            'why_en':
                'The red triangle warns of a dangerous bend to the right.',
            'why_ne': 'रातो त्रिभुजले दायाँतिरको खतरनाक घुम्ती जनाउँछ।',
            'review': 'draft',
          },
        }),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            learnerStoreProvider.overrideWithValue(InMemoryLearnerStore()),
            contentRepositoryProvider.overrideWith((ref) async => content),
            officialQuizRepositoryProvider.overrideWith(
              (ref) async => official,
            ),
            officialExplanationsRepositoryProvider.overrideWith(
              (ref) async => explanations,
            ),
            signsRepositoryProvider.overrideWith((ref) async => signs),
            appSettingsStoreProvider.overrideWithValue(
              InMemoryAppSettingsStore(
                const AppSettings(onboardingCompleted: true),
              ),
            ),
            uiSpeechControllerProvider.overrideWithValue(
              FakeUiSpeechController(),
            ),
          ],
          child: MaterialApp(
            locale: const Locale('en'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            theme: AppTheme.light(),
            home: Scaffold(body: ExamScreen(random: Random(1))),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('exam_chapter_ch_01_pericolo')));
      await tester.pumpAndSettle();

      // Question 8801 has both an explanation and a linked sign figure.
      await tester.tap(find.byKey(const Key('exam_practice_falso_button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('exam_explanation_card')), findsOneWidget);
      expect(find.text('Why?'), findsOneWidget);
      expect(
        find.text('The red triangle warns of a dangerous bend to the right.'),
        findsOneWidget,
      );
      expect(
        find.text('Il triangolo rosso segnala una curva pericolosa a destra.'),
        findsOneWidget,
      );

      // About this sign button opens SignDetailScreen for the matched sign.
      final aboutSignBtn = find.byKey(const Key('exam_about_sign_button'));
      expect(aboutSignBtn, findsOneWidget);
      await tester.ensureVisible(aboutSignBtn);
      await tester.pumpAndSettle();
      await tester.tap(aboutSignBtn);
      await tester.pumpAndSettle();
      expect(find.byType(SignDetailScreen), findsOneWidget);
      expect(find.text('Curva pericolosa a destra'), findsAtLeastNWidgets(1));

      // Return to chapter practice and advance to question 8802 (no explanation entry).
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('exam_practice_next_button')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('exam_practice_vero_button')));
      await tester.pumpAndSettle();

      // Missing explanation -> shows correct answer only, no explanation card, no error!
      expect(find.text('Correct answer: Falso'), findsOneWidget);
      expect(find.byKey(const Key('exam_explanation_card')), findsNothing);
      expect(find.byKey(const Key('exam_about_sign_button')), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
}
