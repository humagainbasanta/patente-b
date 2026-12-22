import 'package:material_ui/material_ui.dart';

import '../../core/content/content_repository.dart';
import '../../ui/ui.dart';

/// Tappable "Word help" row (`AG-010`) showing vocabulary words found inside an
/// official Italian exam question; tapping a chip reveals its EN/NE meaning and
/// Italian definition.
class WordHelpRow extends StatelessWidget {
  const WordHelpRow({
    super.key,
    required this.words,
    required this.supportLocaleCode,
    this.speech,
  });

  final List<ContentConcept> words;
  final String supportLocaleCode;
  final UiSpeechController? speech;

  void _showWordMeaning(BuildContext context, ContentConcept concept) {
    final l10n = AppLocalizations.of(context);
    final meaningEn = concept.meaning('en').text;
    final meaningNe = concept.meaning('ne');
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            key: Key('word_help_sheet_${concept.id}'),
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
                Text(
                  concept.displayIt,
                  style: sheetContext.appTypography.headline,
                ),
                const SizedBox(height: AppSpacing.space1),
                Text(meaningEn, style: sheetContext.appTypography.title),
                if (!meaningNe.usedEnglishFallback) ...[
                  const SizedBox(height: AppSpacing.space1),
                  Text(
                    meaningNe.text,
                    style: AppTypography.forText(
                      sheetContext.appTypography.title,
                      meaningNe.text,
                    ),
                    textHeightBehavior:
                        AppTypography.devanagariTextHeightBehavior,
                  ),
                ],
                const SizedBox(height: AppSpacing.space3),
                Text(
                  concept.definitionIt,
                  style: sheetContext.appTypography.bodyLarge,
                ),
                if (concept.exampleIt.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.space2),
                  Text(
                    concept.exampleIt,
                    style: sheetContext.appTypography.italianSentence,
                  ),
                  if (concept.exampleEn != null)
                    Text(
                      concept.exampleEn!,
                      style: sheetContext.appTypography.bodyMedium,
                    ),
                ],
                if (speech != null) ...[
                  const SizedBox(height: AppSpacing.space3),
                  AudioControlBar(
                    controller: speech!,
                    italianText: concept.displayIt,
                  ),
                ],
                const SizedBox(height: AppSpacing.space3),
                Align(
                  alignment: Alignment.centerRight,
                  child: FilledButton(
                    onPressed: () => Navigator.of(sheetContext).pop(),
                    child: Text(l10n.draftDialogClose),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (words.isEmpty) return const SizedBox.shrink();
    return Column(
      key: const Key('exam_word_help_row'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.examWordHelpTitle,
          style: context.appTypography.caption.copyWith(
            fontWeight: FontWeight.w700,
          ),
          textHeightBehavior: AppTypography.devanagariTextHeightBehavior,
        ),
        const SizedBox(height: AppSpacing.space2),
        Wrap(
          spacing: AppSpacing.space2,
          runSpacing: AppSpacing.space2,
          children: [
            for (final concept in words)
              ActionChip(
                key: Key('word_help_chip_${concept.id}'),
                avatar: const Icon(Icons.translate_rounded, size: 16),
                label: Text(concept.displayIt),
                onPressed: () => _showWordMeaning(context, concept),
              ),
          ],
        ),
      ],
    );
  }
}
