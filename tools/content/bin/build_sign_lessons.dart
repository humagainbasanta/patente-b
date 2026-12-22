// Usage: cd tools/content && dart run bin/build_sign_lessons.dart [--repo <path>]
// Generates content/signs/sign_lessons.json and app/assets/signs/sign_lessons.json
// directly from content/signs/signs.json and content/official/quiz_ab.json.
import 'dart:io';

import 'package:content_tools/sign_lessons_builder.dart';

void main(List<String> args) {
  final idx = args.indexOf('--repo');
  final repo = idx >= 0 && idx + 1 < args.length
      ? args[idx + 1]
      : Directory.current.parent.parent.path;
  final doc = generateSignLessons(repo);
  final lessons = (doc['lessons'] as List).cast<Map<String, Object?>>();
  final totalSteps = lessons.fold<int>(
    0,
    (sum, l) => sum + ((l['steps'] as List).length),
  );
  stdout.writeln(
    'Generated ${lessons.length} road-sign lessons ($totalSteps total steps) '
    'into content/signs/sign_lessons.json and app/assets/signs/sign_lessons.json',
  );
}
