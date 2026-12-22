import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_settings.dart';
import '../../app/providers.dart';
import '../../core/content/official_quiz_repository.dart';
import '../../core/db/exam_history_store.dart';
import '../../ui/ui.dart';
import 'exam_simulation_screen.dart';
import 'exam_word_helper.dart';

/// Formats a UTC timestamp compactly as `YYYY-MM-DD HH:mm`.
String formatSimulationDate(DateTime utc) {
  final local = utc.toLocal();
  final y = local.year.toString().padLeft(4, '0');
  final m = local.month.toString().padLeft(2, '0');
  final d = local.day.toString().padLeft(2, '0');
  final hh = local.hour.toString().padLeft(2, '0');
  final mm = local.minute.toString().padLeft(2, '0');
  return '$y-$m-$d $hh:$mm';
}

/// Formats an elapsed duration as e.g. `4m 12s` or `45s`.
String formatSimulationDuration(Duration d) {
  final secs = d.inSeconds < 0 ? 0 : d.inSeconds;
  final mins = secs ~/ 60;
  final rem = secs % 60;
  if (mins == 0) return '${rem}s';
  return '${mins}m ${rem.toString().padLeft(2, '0')}s';
}

/// Review screen for a past exam simulation opened from the Exam History card
/// (`AG-011B`), displaying the saved score, date, duration, and every wrong or
/// unanswered question with official figures and tappable Word help.
class ExamHistoryDetailScreen extends ConsumerWidget {
  const ExamHistoryDetailScreen({
    super.key,
    required this.record,
    required this.officialQuiz,
  });

  final ExamSimulationRecord record;
  final OfficialQuizRepository officialQuiz;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final content = ref.watch(contentRepositoryProvider).value;
    final settings =
        ref.watch(appSettingsProvider).value ?? const AppSettings();
    final speech = ref.watch(uiSpeechControllerProvider);

    final wrongItems = <(OfficialQuizQuestion, bool?)>[];
    for (final qid in record.wrongQuestionIds) {
      final q = officialQuiz.getQuestion(qid);
      if (q != null) {
        wrongItems.add((q, !q.answer));
      }
    }
    for (final qid in record.unansweredQuestionIds) {
      final q = officialQuiz.getQuestion(qid);
      if (q != null) {
        wrongItems.add((q, null));
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.examHistoryReviewTitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.appTypography.title,
          textHeightBehavior: AppTypography.devanagariTextHeightBehavior,
        ),
      ),
      body: SafeArea(
        top: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppBreakpoints.maxExamContentWidth,
            ),
            child: ListView(
              key: const Key('exam_history_detail_list'),
              padding: const EdgeInsets.all(AppSpacing.space4),
              children: [
                SemanticFeedbackBanner(
                  verdict: record.passed
                      ? FeedbackVerdict.correct
                      : FeedbackVerdict.incorrect,
                  titleOverride: record.passed
                      ? l10n.examPassed
                      : l10n.examNotPassed,
                  detail:
                      '${record.correct}/${record.totalQuestions} '
                      '(${record.roundedPercentCorrect}%) · '
                      '${l10n.examErrorCount(record.errors)}',
                ),
                const SizedBox(height: AppSpacing.space3),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.space4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${formatSimulationDate(record.completedAtUtc)} · '
                          '${l10n.examHistoryDurationLabel(formatSimulationDuration(record.duration))}',
                          style: AppTypography.tabular(
                            context.appTypography.bodyMedium,
                          ),
                          textHeightBehavior:
                              AppTypography.devanagariTextHeightBehavior,
                        ),
                        const SizedBox(height: AppSpacing.space2),
                        Wrap(
                          spacing: AppSpacing.space4,
                          runSpacing: AppSpacing.space2,
                          children: [
                            Text(
                              l10n.examResultCorrectCount(
                                record.correct,
                                record.totalQuestions,
                              ),
                              style: AppTypography.tabular(
                                context.appTypography.labelLarge,
                              ),
                            ),
                            Text(
                              l10n.examResultWrongCount(record.wrong),
                              style: AppTypography.tabular(
                                context.appTypography.labelLarge,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.space1),
                        Text(
                          l10n.examResultUnansweredCount(record.unanswered),
                          style: context.appTypography.bodyMedium,
                          textHeightBehavior:
                              AppTypography.devanagariTextHeightBehavior,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.space4),
                Text(
                  l10n.examMistakesHeading(wrongItems.length),
                  style: context.appTypography.title,
                  textHeightBehavior:
                      AppTypography.devanagariTextHeightBehavior,
                ),
                const SizedBox(height: AppSpacing.space2),
                if (wrongItems.isEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.space4),
                      child: Text(
                        l10n.examNoMistakes,
                        style: context.appTypography.bodyLarge,
                      ),
                    ),
                  )
                else
                  for (var i = 0; i < wrongItems.length; i++) ...[
                    ExamMistakeCard(
                      index: i,
                      question: wrongItems[i].$1,
                      givenAnswer: wrongItems[i].$2,
                      knownWords: content == null
                          ? const []
                          : ExamWordHelper.findKnownWords(
                              wrongItems[i].$1.text,
                              content.concepts,
                            ),
                      supportLocaleCode: settings.supportLocaleCode,
                      speech: speech,
                    ),
                    const SizedBox(height: AppSpacing.space2),
                  ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
