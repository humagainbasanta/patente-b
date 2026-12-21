// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning/learning.dart';
import 'package:patente_italiano/ui/ui.dart';

Widget _wrap({
  required Widget child,
  Locale locale = const Locale('en'),
  ThemeData? theme,
  double textScale = 1.0,
}) {
  return MaterialApp(
    locale: locale,
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    theme: theme ?? AppTheme.light(locale: locale),
    builder: (context, inner) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(textScale)),
      child: inner!,
    ),
    home: Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.space4),
          child: child,
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('DraftBadge displays icon + text and opens info dialog', (
    tester,
  ) async {
    await tester.pumpWidget(_wrap(child: const DraftBadge()));

    expect(find.byIcon(Icons.edit_note_rounded), findsOneWidget);
    expect(find.text('Draft – not reviewed'), findsOneWidget);

    await tester.tap(find.byType(DraftBadge));
    await tester.pumpAndSettle();

    expect(find.text('Draft study content'), findsOneWidget);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    expect(find.text('Draft study content'), findsNothing);
  });

  testWidgets(
    'LocalizedFallbackText marks missing Nepali with English fallback chip',
    (tester) async {
      const missingNe = LocalizedString(
        en: 'La strada is the whole road including the pavement.',
      );
      const presentNe = LocalizedString(
        en: 'The road and its parts',
        ne: 'सडक र यसका भागहरू',
      );

      await tester.pumpWidget(
        _wrap(
          locale: const Locale('ne'),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LocalizedFallbackText(content: presentNe),
              SizedBox(height: 16),
              LocalizedFallbackText(content: missingNe),
            ],
          ),
        ),
      );

      expect(find.text('सडक र यसका भागहरू'), findsOneWidget);
      expect(find.text('अङ्ग्रेजी (नेपाली अनुवाद बाँकी)'), findsOneWidget);
      expect(
        find.text('La strada is the whole road including the pavement.'),
        findsOneWidget,
      );
      expect(find.byIcon(Icons.translate_rounded), findsOneWidget);
    },
  );

  testWidgets('AudioControlBar plays 1.0x / 0.75x and toggles stop', (
    tester,
  ) async {
    final speech = FakeUiSpeechController();
    await tester.pumpWidget(
      _wrap(
        child: AudioControlBar(controller: speech, italianText: 'la strada'),
      ),
    );

    await tester.tap(find.text('Listen'));
    await tester.pump();
    expect(speech.spokenHistory.last, equals((text: 'la strada', rate: 1.0)));
    expect(find.text('Stop'), findsOneWidget);
    expect(find.text('Playing Italian pronunciation'), findsOneWidget);

    await tester.tap(find.text('Stop'));
    await tester.pump();
    expect(speech.stopCount, equals(1));
    expect(find.text('Listen'), findsOneWidget);

    await tester.tap(find.text('Slow 0.75×'));
    await tester.pump();
    expect(speech.spokenHistory.last, equals((text: 'la strada', rate: 0.75)));
  });

  testWidgets(
    'AudioControlBar shows offline voice fallback, IPA hint, and install guide',
    (tester) async {
      final speech = FakeUiSpeechController(
        initialStatus: UiSpeechStatus.noOfflineItalianVoice,
      );
      await tester.pumpWidget(
        _wrap(
          child: AudioControlBar(
            controller: speech,
            italianText: 'la strada',
            ipaHint: 'la ˈstraːda',
          ),
        ),
      );

      expect(find.byIcon(Icons.volume_off_rounded), findsOneWidget);
      expect(find.text('Offline Italian voice unavailable'), findsOneWidget);
      expect(find.textContaining('/la ˈstraːda/'), findsOneWidget);

      await tester.tap(find.text('How to install'));
      await tester.pumpAndSettle();
      expect(find.text('Install an offline Italian voice'), findsOneWidget);

      await tester.tap(find.text('Re-check voice').last);
      await tester.pumpAndSettle();
      expect(speech.refreshCount, equals(1));
    },
  );

  testWidgets('ConceptMediaFrame shows accessible placeholder when pending', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _wrap(
        child: const ConceptMediaFrame(
          italianTerm: 'la carreggiata',
          altText: LocalizedString(en: 'Highlight carriageway only'),
        ),
      ),
    );

    expect(find.text('la carreggiata'), findsOneWidget);
    expect(find.text('Visual diagram pending'), findsOneWidget);
    expect(
      tester.getSemantics(find.byType(ConceptMediaFrame)),
      matchesSemantics(label: 'Highlight carriageway only', isImage: true),
    );
    handle.dispose();
  });

  testWidgets(
    'MasteryChip pairs distinct icons and labels for all MasteryLabels',
    (tester) async {
      await tester.pumpWidget(
        _wrap(
          child: const Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              MasteryChip(label: MasteryLabel.newItem),
              MasteryChip(label: MasteryLabel.learning),
              MasteryChip(label: MasteryLabel.practising),
              MasteryChip(label: MasteryLabel.strong),
              MasteryChip(label: MasteryLabel.needsReview),
            ],
          ),
        ),
      );

      expect(find.byIcon(Icons.fiber_new_rounded), findsOneWidget);
      expect(find.byIcon(Icons.school_rounded), findsOneWidget);
      expect(find.byIcon(Icons.autorenew_rounded), findsOneWidget);
      expect(find.byIcon(Icons.verified_rounded), findsOneWidget);
      expect(find.byIcon(Icons.priority_high_rounded), findsOneWidget);
      expect(find.text('New'), findsOneWidget);
      expect(find.text('Learning'), findsOneWidget);
      expect(find.text('Practising'), findsOneWidget);
      expect(find.text('Strong'), findsOneWidget);
      expect(find.text('Needs review'), findsOneWidget);
    },
  );

  testWidgets(
    'SemanticFeedbackBanner pairs icons, text, and comparison across verdicts',
    (tester) async {
      await tester.pumpWidget(
        _wrap(
          child: const Column(
            children: [
              SemanticFeedbackBanner(verdict: FeedbackVerdict.correct),
              SizedBox(height: 8),
              SemanticFeedbackBanner(
                verdict: FeedbackVerdict.correctWithWarning,
              ),
              SizedBox(height: 8),
              SemanticFeedbackBanner(
                verdict: FeedbackVerdict.incorrect,
                wrongInput: 'la corsia',
                acceptedAnswer: 'la strada',
              ),
              SizedBox(height: 8),
              SemanticFeedbackBanner(verdict: FeedbackVerdict.skipped),
            ],
          ),
        ),
      );

      expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
      expect(find.byIcon(Icons.info_rounded), findsOneWidget);
      expect(find.byIcon(Icons.cancel_rounded), findsOneWidget);
      expect(find.byIcon(Icons.visibility_rounded), findsOneWidget);
      expect(find.text('Correct'), findsOneWidget);
      expect(find.text('Not quite'), findsOneWidget);
      expect(find.text('la corsia'), findsOneWidget);
      expect(find.text('la strada'), findsOneWidget);
    },
  );

  testWidgets('ConfidenceRatingBar wires all 3 ratings and Continue fallback', (
    tester,
  ) async {
    final picked = <Confidence>[];
    var continued = 0;

    await tester.pumpWidget(
      _wrap(
        child: ConfidenceRatingBar(
          showSchedulerOverrideNotice: true,
          onSelect: picked.add,
          onContinueWithoutRating: () => continued++,
        ),
      ),
    );

    expect(
      find.text(
        'Scheduled for review again so you can practise it independently.',
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('Need to learn well'));
    await tester.tap(find.text('I understand this'));
    await tester.tap(find.text('I know this well'));
    await tester.tap(find.text('Continue'));
    await tester.pump();

    expect(
      picked,
      equals([
        Confidence.needToLearn,
        Confidence.understand,
        Confidence.knowWell,
      ]),
    );
    expect(continued, equals(1));
  });
}
