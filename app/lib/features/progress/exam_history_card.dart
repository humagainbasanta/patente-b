import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/db/exam_history_store.dart';
import '../../ui/ui.dart';
import '../exam/exam_history_detail_screen.dart';
import '../exam/exam_trend_chart.dart';

/// Exam simulation history (trend chart + past attempts), shown on the
/// Progress tab so every progress view lives in one place.
class ExamHistoryCard extends ConsumerWidget {
  const ExamHistoryCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final simulations =
        ref.watch(examHistoryProvider).value ?? const <ExamSimulationRecord>[];
    final officialQuiz = ref.watch(officialQuizRepositoryProvider).value;
    if (simulations.isEmpty || officialQuiz == null) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.space4),
      child: Card(
        key: const Key('exam_history_card'),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.space4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.examHistoryCardTitle,
                style: context.appTypography.title,
                textHeightBehavior: AppTypography.devanagariTextHeightBehavior,
              ),
              const SizedBox(height: AppSpacing.space3),
              ExamTrendChart(simulationsNewestFirst: simulations),
              const SizedBox(height: AppSpacing.space3),
              const Divider(height: 1),
              for (final record in simulations) ...[
                ListTile(
                  key: Key('exam_history_item_${record.id}'),
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    record.passed
                        ? Icons.check_circle_rounded
                        : Icons.cancel_rounded,
                    color: record.passed
                        ? context.semanticColors.correct.ink
                        : context.semanticColors.incorrect.ink,
                  ),
                  title: Text(
                    '${record.passed ? l10n.examPassed : l10n.examNotPassed} · '
                    '${record.correct}/${record.totalQuestions} '
                    '(${record.roundedPercentCorrect}%)',
                    style: AppTypography.tabular(
                      context.appTypography.labelLarge,
                    ),
                    textHeightBehavior:
                        AppTypography.devanagariTextHeightBehavior,
                  ),
                  subtitle: Text(
                    '${formatSimulationDate(record.completedAtUtc)} · '
                    '${formatSimulationDuration(record.duration)} · '
                    '${l10n.examErrorCount(record.errors)}',
                    style: AppTypography.tabular(context.appTypography.caption),
                    textHeightBehavior:
                        AppTypography.devanagariTextHeightBehavior,
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.of(context, rootNavigator: true).push(
                    MaterialPageRoute<void>(
                      builder: (_) => ExamHistoryDetailScreen(
                        record: record,
                        officialQuiz: officialQuiz,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
