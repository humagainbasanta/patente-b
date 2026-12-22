// Usage:
//   cd tools/content
//   dart run bin/import_pictures.dart \
//     [--generated-dir /Users/me/project/patente-assets/generated] \
//     [--image-list /Users/me/project/patente-source/db/images/image_list.json] \
//     [--feedback /Users/me/project/patente-source/db/images/feedback.jsonl] \
//     [--overrides /Users/me/project/patente-source/db/images/prompt_overrides.json] \
//     [--repo /path/to/repo] \
//     [--no-resize]
import 'dart:io';

import 'package:content_tools/pictures_importer.dart';

String _argValue(List<String> args, String flag, String fallback) {
  final idx = args.indexOf(flag);
  if (idx >= 0 && idx + 1 < args.length) return args[idx + 1];
  return fallback;
}

void main(List<String> args) {
  final defaultRepo = Directory.current.parent.parent.path;
  final repo = _argValue(args, '--repo', defaultRepo);
  final generatedDir = _argValue(
    args,
    '--generated-dir',
    '/Users/me/project/patente-assets/generated',
  );
  final imageListPath = _argValue(
    args,
    '--image-list',
    '/Users/me/project/patente-source/db/images/image_list.json',
  );
  final feedbackPath = _argValue(
    args,
    '--feedback',
    '/Users/me/project/patente-source/db/images/feedback.jsonl',
  );
  final overridesPath = _argValue(
    args,
    '--overrides',
    '/Users/me/project/patente-source/db/images/prompt_overrides.json',
  );
  final resizeWithSips = !args.contains('--no-resize');

  final result = importPictures(
    repoRoot: repo,
    generatedDir: generatedDir,
    imageListPath: imageListPath,
    feedbackPath: feedbackPath,
    promptOverridesPath: overridesPath,
    resizeWithSips: resizeWithSips,
  );
  final mb = (result.totalAssetBytes / (1024 * 1024)).toStringAsFixed(2);
  stdout.writeln(
    'Imported ${result.matched.length} approved word pictures ($mb MB); '
    '${result.unmatched.length} approved pictures have no matching vocabulary concept yet.',
  );
  if (result.unmatched.isNotEmpty) {
    stdout.writeln('Unmatched approved pictures:');
    for (final u in result.unmatched) {
      stdout.writeln('  - ${u.imageId} (${u.lemma}, ${u.meaningEn})');
    }
  }
}
