import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_settings.dart';
import '../../app/providers.dart';
import '../../core/content/glossary_repository.dart';
import '../../ui/ui.dart';

/// Review → Phrases: common multi-word expressions from the official
/// questions ("dare la precedenza"), in random order with the meaning shown
/// and the phrase read aloud automatically.
class PhrasePracticeScreen extends ConsumerStatefulWidget {
  const PhrasePracticeScreen({super.key, this.deckSize = 20, this.random});

  final int deckSize;
  final Random? random;

  @override
  ConsumerState<PhrasePracticeScreen> createState() =>
      _PhrasePracticeScreenState();
}

class _PhrasePracticeScreenState extends ConsumerState<PhrasePracticeScreen> {
  late final Random _rng = widget.random ?? Random();
  List<GlossaryPhrase>? _deck;
  int _index = 0;
  final Set<String> _autoPlayed = {};

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final glossary = ref.watch(glossaryRepositoryProvider).value;
    final settings =
        ref.watch(appSettingsProvider).value ?? const AppSettings();
    final speech = ref.watch(uiSpeechControllerProvider);
    if (glossary != null && _deck == null) {
      _deck = (glossary.phrases.toList()..shuffle(_rng))
          .take(widget.deckSize)
          .toList();
    }
    final deck = _deck ?? const <GlossaryPhrase>[];

    Widget body;
    if (glossary == null) {
      body = const Center(child: CircularProgressIndicator());
    } else if (deck.isEmpty || _index >= deck.length) {
      body = Center(
        child: Column(
          key: const Key('phrase_practice_done'),
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              deck.isEmpty
                  ? l10n.wordPracticeEmpty
                  : l10n.wordPracticeDone(deck.length),
              style: context.appTypography.headline,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.space4),
            if (deck.isNotEmpty)
              FilledButton(
                onPressed: () => setState(() {
                  _deck = null;
                  _index = 0;
                }),
                child: Text(l10n.wordPracticeMore),
              ),
            TextButton(
              onPressed: () => Navigator.of(context).maybePop(),
              child: Text(l10n.wordPracticeFinish),
            ),
          ],
        ),
      );
    } else {
      final p = deck[_index];
      body = Column(
        children: [
          Expanded(
            child: ListView(
              key: Key('phrase_practice_card_$_index'),
              padding: const EdgeInsets.all(AppSpacing.space4),
              children: [
                LinearProgressIndicator(value: _index / deck.length),
                const SizedBox(height: AppSpacing.space2),
                Text(
                  l10n.wordPracticeProgress(_index + 1, deck.length),
                  style: AppTypography.tabular(context.appTypography.caption),
                ),
                const SizedBox(height: AppSpacing.space4),
                Text(p.phrase, style: context.appTypography.italianPrompt),
                const SizedBox(height: AppSpacing.space2),
                AudioControlBar(
                  controller: speech,
                  italianText: p.phrase,
                  normalRate: settings.defaultSpeechRate,
                  autoPlay: settings.autoPlayAudio,
                  autoPlayKey: 'phrase_practice:$_index:${p.phrase}',
                  playedKeys: _autoPlayed,
                ),
                const SizedBox(height: AppSpacing.space3),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.space4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          p.meaningEn,
                          key: const Key('phrase_practice_meaning'),
                          style: context.appTypography.headline,
                        ),
                        if (p.note.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.space2),
                          Text(p.note, style: context.appTypography.bodyMedium),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.space4),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton(
                key: const Key('phrase_practice_next'),
                onPressed: () => setState(() => _index++),
                child: Text(l10n.wordPracticeKnown),
              ),
            ),
          ),
        ],
      );
    }
    return Scaffold(
      appBar: AppBar(title: Text(l10n.practiceSourcePhrases)),
      body: SafeArea(child: body),
    );
  }
}
