import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_router.dart';
import '../../app/app_settings.dart';
import '../../app/providers.dart';
import '../../core/content/content_repository.dart';
import '../../core/content/glossary_repository.dart';
import '../../ui/ui.dart';

/// Official question sentence where every word is tappable (Duolingo style):
/// a tap shows a small bubble with the English meaning, word type and grammar
/// note; the `>` button opens a bottom sheet with full details. Words inside a
/// known phrase (e.g. *dare la precedenza*) highlight together and show the
/// phrase meaning first. Each lookup is remembered for practice in Review.
class TappableQuestionText extends ConsumerStatefulWidget {
  const TappableQuestionText({super.key, required this.text, this.style});

  final String text;
  final TextStyle? style;

  @override
  ConsumerState<TappableQuestionText> createState() =>
      _TappableQuestionTextState();
}

class _TappableQuestionTextState extends ConsumerState<TappableQuestionText> {
  OverlayEntry? _bubble;
  int? _selectedIndex;
  final Map<int, GlobalKey> _wordKeys = {};

  @override
  void didUpdateWidget(covariant TappableQuestionText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text) _closeBubble();
  }

  @override
  void dispose() {
    _bubble?.remove();
    _bubble = null;
    super.dispose();
  }

  void _closeBubble() {
    _bubble?.remove();
    _bubble = null;
    if (mounted && _selectedIndex != null) {
      setState(() => _selectedIndex = null);
    }
  }

  void _onWordTap(int index, GlossaryToken token, ContentRepository? content) {
    _bubble?.remove();
    _bubble = null;
    setState(() => _selectedIndex = index);

    final form = token.form!;
    final concept = content?.conceptForLemma(form.lemma);
    if (concept != null) {
      ref.read(appSettingsProvider.notifier).recordWordLookup(concept.id);
    }

    final box =
        _wordKeys[index]?.currentContext?.findRenderObject() as RenderBox?;
    final overlay = Overlay.of(context);
    final overlayBox = overlay.context.findRenderObject() as RenderBox?;
    if (box == null || overlayBox == null) return;
    final wordRect =
        box.localToGlobal(Offset.zero, ancestor: overlayBox) & box.size;

    _bubble = OverlayEntry(
      builder: (overlayContext) => _WordBubble(
        anchor: wordRect,
        overlaySize: overlayBox.size,
        token: token,
        concept: concept,
        onDismiss: _closeBubble,
        onMore: () {
          _closeBubble();
          _showDetails(token, concept);
        },
        onListen: () {
          final settings =
              ref.read(appSettingsProvider).value ?? const AppSettings();
          ref
              .read(uiSpeechControllerProvider)
              .speak(token.text, rate: settings.defaultSpeechRate);
        },
      ),
    );
    overlay.insert(_bubble!);
  }

  void _showDetails(GlossaryToken token, ContentConcept? concept) {
    final glossary = ref.read(glossaryRepositoryProvider).value;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => _WordDetailsSheet(
        token: token,
        concept: concept,
        otherForms: [
          for (final f in glossary?.formsOf(token.form!.lemma) ?? const [])
            if (f != token.form!.form) f,
        ],
        lemma: glossary?.lemma(token.form!.lemma),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final glossary = ref.watch(glossaryRepositoryProvider).value;
    final content = ref.watch(contentRepositoryProvider).value;
    final style = widget.style ?? context.appTypography.italianSentence;
    if (glossary == null || glossary.isEmpty) {
      return Text(widget.text, style: style);
    }
    final colors = Theme.of(context).colorScheme;
    final tokens = glossary.tokenize(widget.text);
    final selected = _selectedIndex == null ? null : tokens[_selectedIndex!];

    bool highlighted(GlossaryToken t, int i) {
      if (selected == null) return false;
      if (i == _selectedIndex) return true;
      return selected.phraseStart != null &&
          t.phraseStart == selected.phraseStart;
    }

    final spans = <InlineSpan>[];
    for (var i = 0; i < tokens.length; i++) {
      final t = tokens[i];
      if (!t.isWord) {
        spans.add(TextSpan(text: t.text, style: style));
        continue;
      }
      final key = _wordKeys.putIfAbsent(i, GlobalKey.new);
      final isOn = highlighted(t, i);
      spans.add(
        WidgetSpan(
          alignment: PlaceholderAlignment.baseline,
          baseline: TextBaseline.alphabetic,
          child: GestureDetector(
            key: Key('qword_$i'),
            behavior: HitTestBehavior.opaque,
            onTap: () => _onWordTap(i, t, content),
            child: Container(
              key: key,
              decoration: BoxDecoration(
                color: isOn ? colors.primaryContainer : null,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                t.text,
                style: style.copyWith(
                  decoration: TextDecoration.underline,
                  decorationStyle: TextDecorationStyle.dotted,
                  decorationColor: colors.outline,
                  decorationThickness: 1.5,
                ),
              ),
            ),
          ),
        ),
      );
    }
    return Semantics(
      label: widget.text,
      child: Text.rich(
        TextSpan(children: spans),
        key: const Key('tappable_question_text'),
      ),
    );
  }
}

String wordTypeLabel(String pos) => switch (pos) {
  'noun' => 'noun',
  'verb' => 'verb',
  'adjective' || 'adj' => 'adjective',
  'adverb' || 'adv' => 'adverb',
  'prep' => 'preposition',
  'pron' => 'pronoun',
  'conj' => 'conjunction',
  'art' => 'article',
  'num' => 'number',
  _ => 'word',
};

class _WordBubble extends StatelessWidget {
  const _WordBubble({
    required this.anchor,
    required this.overlaySize,
    required this.token,
    required this.concept,
    required this.onDismiss,
    required this.onMore,
    required this.onListen,
  });

  final Rect anchor;
  final Size overlaySize;
  final GlossaryToken token;
  final ContentConcept? concept;
  final VoidCallback onDismiss;
  final VoidCallback onMore;
  final VoidCallback onListen;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final form = token.form!;
    final width = (overlaySize.width - 32).clamp(200.0, 340.0);
    final left = (anchor.center.dx - width / 2).clamp(
      16.0,
      overlaySize.width - width - 16,
    );
    final showBelow = anchor.bottom < overlaySize.height * 0.62;
    final typeLine = [
      wordTypeLabel(form.pos),
      if (form.note.isNotEmpty) form.note,
    ].join(' · ');
    final showLemma = form.lemma != form.form;

    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            key: const Key('word_bubble_barrier'),
            behavior: HitTestBehavior.translucent,
            onTap: onDismiss,
          ),
        ),
        Positioned(
          left: left,
          width: width,
          top: showBelow ? anchor.bottom + 8 : null,
          bottom: showBelow ? null : overlaySize.height - anchor.top + 8,
          child: Material(
            key: const Key('word_bubble'),
            elevation: 6,
            color: colors.inverseSurface,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 4, 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: DefaultTextStyle.merge(
                      style: TextStyle(color: colors.onInverseSurface),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (token.phrase != null) ...[
                            Text(
                              token.phrase!.phrase,
                              style: context.appTypography.caption.copyWith(
                                color: colors.onInverseSurface.withValues(
                                  alpha: 0.75,
                                ),
                              ),
                            ),
                            Text(
                              token.phrase!.meaningEn,
                              key: const Key('word_bubble_phrase_meaning'),
                              style: context.appTypography.title.copyWith(
                                color: colors.onInverseSurface,
                              ),
                            ),
                            const SizedBox(height: 6),
                          ],
                          Text(
                            showLemma
                                ? '${token.text} → ${form.lemma}'
                                : token.text,
                            style: context.appTypography.caption.copyWith(
                              color: colors.onInverseSurface.withValues(
                                alpha: 0.75,
                              ),
                            ),
                          ),
                          Text(
                            form.meaningEn,
                            key: const Key('word_bubble_meaning'),
                            style:
                                (token.phrase != null
                                        ? context.appTypography.labelLarge
                                        : context.appTypography.title)
                                    .copyWith(color: colors.onInverseSurface),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            typeLine,
                            style: context.appTypography.caption.copyWith(
                              color: colors.onInverseSurface.withValues(
                                alpha: 0.8,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  IconButton(
                    key: const Key('word_bubble_listen'),
                    tooltip: AppLocalizations.of(context).audioListenSemantics,
                    color: colors.onInverseSurface,
                    onPressed: onListen,
                    icon: const Icon(Icons.volume_up_rounded, size: 20),
                  ),
                  IconButton(
                    key: const Key('word_bubble_more'),
                    tooltip: 'More',
                    color: colors.onInverseSurface,
                    onPressed: onMore,
                    icon: const Icon(Icons.chevron_right_rounded),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _WordDetailsSheet extends ConsumerWidget {
  const _WordDetailsSheet({
    required this.token,
    required this.concept,
    required this.otherForms,
    required this.lemma,
  });

  final GlossaryToken token;
  final ContentConcept? concept;
  final List<String> otherForms;
  final GlossaryLemma? lemma;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final settings =
        ref.watch(appSettingsProvider).value ?? const AppSettings();
    final speech = ref.watch(uiSpeechControllerProvider);
    final form = token.form!;
    final c = concept;
    final saved = c != null && settings.bookmarkedConceptIds.contains(c.id);
    final baseMeaning = lemma?.meaningEn ?? c?.meaning('en').text;
    final example = c?.exampleIt.isNotEmpty == true
        ? c!.exampleIt
        : lemma?.exampleIt;

    return SafeArea(
      child: SingleChildScrollView(
        child: Padding(
          key: const Key('word_details_sheet'),
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.space4,
            0,
            AppSpacing.space4,
            AppSpacing.space4,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (token.phrase != null) ...[
                Text(
                  token.phrase!.phrase,
                  style: context.appTypography.headline,
                ),
                Text(
                  token.phrase!.meaningEn,
                  style: context.appTypography.title,
                ),
                if (token.phrase!.note.isNotEmpty)
                  Text(
                    token.phrase!.note,
                    style: context.appTypography.bodyMedium,
                  ),
                const Divider(height: AppSpacing.space6),
              ],
              Text(token.text, style: context.appTypography.headline),
              Text(form.meaningEn, style: context.appTypography.title),
              const SizedBox(height: AppSpacing.space2),
              Wrap(
                spacing: AppSpacing.space2,
                runSpacing: AppSpacing.space1,
                children: [
                  Chip(label: Text(wordTypeLabel(form.pos))),
                  if (form.lemma != form.form)
                    Chip(label: Text('base form: ${form.lemma}')),
                ],
              ),
              if (form.note.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.space2),
                Text(form.note, style: context.appTypography.bodyLarge),
              ],
              if (form.lemma != form.form && baseMeaning != null) ...[
                const SizedBox(height: AppSpacing.space2),
                Text(
                  '${form.lemma} = $baseMeaning',
                  style: context.appTypography.bodyLarge,
                ),
              ],
              if (otherForms.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.space3),
                Text(
                  'Other forms in exam questions',
                  style: context.appTypography.caption.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.space1),
                Text(
                  otherForms.take(12).join(', '),
                  style: context.appTypography.bodyMedium,
                ),
              ],
              if (example != null && example.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.space3),
                Text(example, style: context.appTypography.italianSentence),
              ],
              const SizedBox(height: AppSpacing.space3),
              AudioControlBar(controller: speech, italianText: token.text),
              const SizedBox(height: AppSpacing.space3),
              Wrap(
                spacing: AppSpacing.space2,
                runSpacing: AppSpacing.space2,
                alignment: WrapAlignment.end,
                children: [
                  if (c != null)
                    OutlinedButton.icon(
                      key: const Key('word_details_save'),
                      onPressed: () => ref
                          .read(appSettingsProvider.notifier)
                          .toggleBookmark(c.id),
                      icon: Icon(
                        saved
                            ? Icons.bookmark_rounded
                            : Icons.bookmark_border_rounded,
                      ),
                      label: Text(
                        saved
                            ? l10n.dictFilterSaved
                            : l10n.dictBookmarkSemantics,
                      ),
                    ),
                  if (c != null)
                    OutlinedButton(
                      key: const Key('word_details_open_dictionary'),
                      onPressed: () {
                        Navigator.of(context).pop();
                        context.push(AppRoutes.conceptDetail(c.id));
                      },
                      child: Text(l10n.navDictionary),
                    ),
                  FilledButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(l10n.draftDialogClose),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
