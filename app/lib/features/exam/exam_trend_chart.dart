import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/db/exam_history_store.dart';
import '../../ui/ui.dart';

/// Pure `CustomPainter` trend chart of `% correct` per simulation (oldest left
/// to newest right) with a 90% pass threshold line (max 3 errors on 30
/// questions), zero third-party chart packages (`AG-011B`).
class ExamTrendChart extends StatelessWidget {
  const ExamTrendChart({
    super.key,
    required this.simulationsNewestFirst,
    this.height = 140,
  });

  final List<ExamSimulationRecord> simulationsNewestFirst;
  final double height;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final semantics = context.semanticColors;
    final chronological = simulationsNewestFirst.reversed.toList();
    final stats = ExamTrendStats.fromNewestFirst(simulationsNewestFirst);
    final deltaStr = stats == null
        ? ''
        : (stats.deltaPercent >= 0
              ? '+${stats.deltaPercent}%'
              : '${stats.deltaPercent}%');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.examTrendChartTitle,
                style: context.appTypography.labelLarge,
                textHeightBehavior: AppTypography.devanagariTextHeightBehavior,
              ),
            ),
            Text(
              l10n.examTrendPassLineLabel,
              style: context.appTypography.caption.copyWith(
                color: semantics.correct.ink,
              ),
              textHeightBehavior: AppTypography.devanagariTextHeightBehavior,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.space2),
        Semantics(
          image: true,
          label: stats == null
              ? l10n.examTrendChartTitle
              : '${l10n.examTrendChartTitle}. ${l10n.examTrendFirstVsLast(stats.windowSize, stats.firstWindowAvgPercent, stats.lastWindowAvgPercent, deltaStr)}',
          child: SizedBox(
            key: const Key('exam_trend_chart'),
            height: height,
            width: double.infinity,
            child: CustomPaint(
              painter: _ExamTrendPainter(
                points: chronological,
                lineColor: colors.primary,
                gridColor: colors.outlineVariant,
                labelColor: colors.onSurfaceVariant,
                passColor: semantics.correct.ink,
                failColor: semantics.incorrect.ink,
                surfaceColor: colors.surface,
              ),
            ),
          ),
        ),
        if (stats != null) ...[
          const SizedBox(height: AppSpacing.space2),
          Text(
            l10n.examTrendFirstVsLast(
              stats.windowSize,
              stats.firstWindowAvgPercent,
              stats.lastWindowAvgPercent,
              deltaStr,
            ),
            key: const Key('exam_trend_summary'),
            style: AppTypography.tabular(context.appTypography.caption),
            textHeightBehavior: AppTypography.devanagariTextHeightBehavior,
          ),
        ],
      ],
    );
  }
}

class _ExamTrendPainter extends CustomPainter {
  _ExamTrendPainter({
    required this.points,
    required this.lineColor,
    required this.gridColor,
    required this.labelColor,
    required this.passColor,
    required this.failColor,
    required this.surfaceColor,
  });

  final List<ExamSimulationRecord> points;
  final Color lineColor;
  final Color gridColor;
  final Color labelColor;
  final Color passColor;
  final Color failColor;
  final Color surfaceColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    const leftPad = 34.0;
    const rightPad = 12.0;
    const topPad = 10.0;
    const bottomPad = 16.0;
    final chartW = math.max(1.0, size.width - leftPad - rightPad);
    final chartH = math.max(1.0, size.height - topPad - bottomPad);

    double yForPercent(double pct) {
      final clamped = pct.clamp(0.0, 100.0);
      return topPad + chartH * (1.0 - clamped / 100.0);
    }

    final gridPaint = Paint()
      ..color = gridColor.withValues(alpha: 0.6)
      ..strokeWidth = 1;

    // Horizontal reference grid lines at 0%, 50%, 100%.
    for (final pct in [0.0, 50.0, 100.0]) {
      final y = yForPercent(pct);
      canvas.drawLine(
        Offset(leftPad, y),
        Offset(leftPad + chartW, y),
        gridPaint,
      );
      _drawAxisLabel(
        canvas,
        '${pct.toInt()}%',
        Offset(0, y - 6),
        leftPad - 4,
        labelColor,
      );
    }

    // Dashed 90% pass line (27/30).
    final passY = yForPercent(90.0);
    final passLinePaint = Paint()
      ..color = passColor.withValues(alpha: 0.75)
      ..strokeWidth = 1.5;
    const dashW = 5.0;
    const gapW = 4.0;
    for (var x = leftPad; x < leftPad + chartW; x += dashW + gapW) {
      final endX = math.min(x + dashW, leftPad + chartW);
      canvas.drawLine(Offset(x, passY), Offset(endX, passY), passLinePaint);
    }

    if (points.isEmpty) return;

    final offsets = <Offset>[];
    for (var i = 0; i < points.length; i++) {
      final x = points.length == 1
          ? leftPad + chartW / 2
          : leftPad + (chartW * i) / (points.length - 1);
      final y = yForPercent(points[i].percentCorrect);
      offsets.add(Offset(x, y));
    }

    if (offsets.length >= 2) {
      final path = Path()..moveTo(offsets.first.dx, offsets.first.dy);
      for (var i = 1; i < offsets.length; i++) {
        path.lineTo(offsets[i].dx, offsets[i].dy);
      }
      final linePaint = Paint()
        ..color = lineColor
        ..strokeWidth = 2.5
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      canvas.drawPath(path, linePaint);
    }

    for (var i = 0; i < offsets.length; i++) {
      final dotColor = points[i].passed ? passColor : failColor;
      canvas.drawCircle(offsets[i], 5.5, Paint()..color = surfaceColor);
      canvas.drawCircle(offsets[i], 4.0, Paint()..color = dotColor);
    }
  }

  void _drawAxisLabel(
    Canvas canvas,
    String text,
    Offset offset,
    double maxWidth,
    Color color,
  ) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(fontSize: 10, color: color),
      ),
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.right,
    )..layout(minWidth: maxWidth, maxWidth: maxWidth);
    painter.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant _ExamTrendPainter oldDelegate) =>
      oldDelegate.points != points ||
      oldDelegate.lineColor != lineColor ||
      oldDelegate.gridColor != gridColor;
}
