import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:patente_italiano/app/app_settings.dart';
import 'package:patente_italiano/app/providers.dart';
import 'package:patente_italiano/core/content/content_repository.dart';
import 'package:patente_italiano/core/content/glossary_repository.dart';
import 'package:patente_italiano/features/exam/tappable_question_text.dart';
import 'package:patente_italiano/ui/ui.dart';

final _glossaryJson = jsonEncode({
  'forms': {
    'il': ['il', 'art', 'the', 'masculine singular article'],
    'segnale': ['segnale', 'noun', 'sign', 'noun, masculine'],
    'raffigurato': [
      'raffigurare',
      'verb',
      'depicted',
      'past participle of raffigurare (to depict)',
    ],
    'obbliga': ['obbligare', 'verb', 'obliges', '3rd person present'],
    'a': ['a', 'prep', 'to', ''],
    'dare': ['dare', 'verb', 'to give', ''],
    'la': ['il', 'art', 'the', 'feminine singular article'],
    'precedenza': ['precedenza', 'noun', 'right of way', 'noun, feminine'],
  },
  'lemmas': {
    'segnale': {'pos': 'noun', 'en': 'sign'},
    'raffigurare': {
      'pos': 'verb',
      'en': 'to depict',
      'ex': 'Il segnale raffigurato vieta la sosta',
    },
    'obbligare': {'pos': 'verb', 'en': 'to oblige'},
    'dare': {'pos': 'verb', 'en': 'to give'},
    'precedenza': {'pos': 'noun', 'en': 'right of way'},
    'il': {'pos': 'art', 'en': 'the'},
  },
  'phrases': {
    'dare la precedenza': ['to give way', 'precedenza = right of way'],
  },
});

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late ContentRepository pack;
  setUpAll(() async {
    pack = ContentRepository.fromJson(
      await File('assets/content/pack.json').readAsString(),
    );
  });

  test('tokenize finds words, glossary forms and longest phrase', () {
    final g = GlossaryRepository.fromJsonString(_glossaryJson);
    final tokens = g.tokenize(
      'Il segnale raffigurato obbliga a dare la precedenza',
    );
    final words = tokens.where((t) => t.isWord).toList();
    expect(words.map((t) => t.text), [
      'Il',
      'segnale',
      'raffigurato',
      'obbliga',
      'a',
      'dare',
      'la',
      'precedenza',
    ]);
    expect(words[2].form!.lemma, 'raffigurare');
    expect(words[5].phrase!.meaningEn, 'to give way');
    expect(words[7].phrase!.meaningEn, 'to give way');
    expect(words[4].phrase, isNull);
    // Text round-trips exactly.
    expect(tokens.map((t) => t.text).join(), contains('obbliga a dare'));
  });

  test('glossary base words join the Dictionary without duplicating '
      'curated concepts', () {
    final g = GlossaryRepository.fromJsonString(_glossaryJson);
    final merged = pack.withGlossaryWords(g.lemmas);
    expect(
      merged.getConcept('gl_raffigurare')?.meaning('en').text,
      'to depict',
    );
    expect(merged.getConcept('gl_raffigurare')!.category, WordCategory.verb);
    // Articles are not Dictionary entries.
    expect(merged.getConcept('gl_il'), isNull);
    // Curated "segnale" already exists, so no glossary duplicate.
    final segnali = merged.concepts.where((c) => c.lemmaIt == 'segnale');
    expect(segnali.length, 1);
    expect(segnali.single.isFromGlossary, isFalse);
  });

  testWidgets('tapping a question word shows a bubble; > opens details and '
      'the lookup is remembered', (tester) async {
    final g = GlossaryRepository.fromJsonString(_glossaryJson);
    final settingsStore = InMemoryAppSettingsStore(
      const AppSettings(onboardingCompleted: true),
    );
    late WidgetRef capturedRef;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          glossaryRepositoryProvider.overrideWith((ref) async => g),
          contentRepositoryProvider.overrideWith(
            (ref) async => pack.withGlossaryWords(g.lemmas),
          ),
          appSettingsStoreProvider.overrideWithValue(settingsStore),
          uiSpeechControllerProvider.overrideWithValue(
            FakeUiSpeechController(),
          ),
        ],
        child: MaterialApp(
          locale: const Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          theme: AppTheme.light(),
          home: Scaffold(
            body: Consumer(
              builder: (context, ref, _) {
                capturedRef = ref;
                return const Padding(
                  padding: EdgeInsets.all(16),
                  child: TappableQuestionText(
                    text: 'Il segnale raffigurato obbliga a dare la precedenza',
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Word 4 = "raffigurato" (tokens: Il, ' ', segnale, ' ', raffigurato).
    await tester.tap(find.byKey(const Key('qword_4')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('word_bubble')), findsOneWidget);
    expect(find.text('depicted'), findsOneWidget);
    expect(find.text('raffigurato → raffigurare'), findsOneWidget);

    final settings = capturedRef.read(appSettingsProvider).value!;
    expect(settings.wordLookups['gl_raffigurare'], 1);

    await tester.tap(find.byKey(const Key('word_bubble_more')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('word_bubble')), findsNothing);
    expect(find.byKey(const Key('word_details_sheet')), findsOneWidget);
    expect(find.text('raffigurare = to depict'), findsOneWidget);
    Navigator.of(tester.element(find.byKey(const Key('word_details_sheet'))))
        .pop();
    await tester.pumpAndSettle();

    // A word inside "dare la precedenza" shows the phrase meaning first.
    final precedenza = find.byKey(const Key('qword_14'));
    await tester.tap(precedenza);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('word_bubble_phrase_meaning')), findsOneWidget);
    expect(find.text('to give way'), findsOneWidget);

    // Tapping outside closes the bubble.
    await tester.tapAt(const Offset(5, 590));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('word_bubble')), findsNothing);
  });
}
