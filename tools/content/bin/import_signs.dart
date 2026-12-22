// Usage:
//   cd tools/content
//   dart run bin/import_signs.dart \
//     [--signs-dir /Users/me/project/patente-assets/signs] \
//     [--feedback /Users/me/project/patente-source/db/signs/feedback.jsonl] \
//     [--repo /path/to/repo] \
//     [--no-resize]
import 'dart:io';

import 'package:content_tools/signs_importer.dart';

String _argValue(List<String> args, String flag, String fallback) {
  final idx = args.indexOf(flag);
  if (idx >= 0 && idx + 1 < args.length) return args[idx + 1];
  return fallback;
}

void main(List<String> args) {
  final defaultRepo = Directory.current.parent.parent.path;
  final repo = _argValue(args, '--repo', defaultRepo);
  final signsDir = _argValue(
    args,
    '--signs-dir',
    '/Users/me/project/patente-assets/signs',
  );
  final feedbackPath = _argValue(
    args,
    '--feedback',
    '/Users/me/project/patente-source/db/signs/feedback.jsonl',
  );
  final resizeWithSips = !args.contains('--no-resize');

  final result = importSigns(
    repoRoot: repo,
    signsDir: signsDir,
    feedbackPath: feedbackPath,
    resizeWithSips: resizeWithSips,
  );
  final mb = (result.totalAssetBytes / (1024 * 1024)).toStringAsFixed(2);
  stdout.writeln(
    'Imported ${result.approvedCount} approved road signs ($mb MB) '
    '[skipped old: ${result.skippedOldCount}, missing PNG: ${result.skippedMissingPngCount}]',
  );

  final report = validateSigns(repo);
  for (final w in report.warnings) {
    stdout.writeln('warning: $w');
  }
  for (final e in report.errors) {
    stderr.writeln('error: $e');
  }
  if (!report.ok) exit(1);
}
