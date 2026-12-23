// Usage: dart run bin/build_pack.dart [--check] [--out <file>]
// Run from tools/content. --check validates only (CI).
import 'dart:io';

import 'package:content_tools/pack_builder.dart';
import 'package:content_tools/pictures_importer.dart';
import 'package:content_tools/sign_lessons_builder.dart';
import 'package:content_tools/signs_importer.dart';

void main(List<String> args) {
  final repo = Directory.current.parent.parent.path;
  final check = args.contains('--check');
  final outIdx = args.indexOf('--out');
  final out =
      outIdx >= 0 ? args[outIdx + 1] : '$repo/app/assets/content/pack.json';

  final pack = buildPack(repo, version: '1.0.0-draft');
  final report = validatePack(pack);
  final officialReport = validateOfficialQuiz(
    repo,
    checkBundledCopies: check || outIdx >= 0,
  );
  report.errors.addAll(officialReport.errors);
  report.warnings.addAll(officialReport.warnings);
  final explanationsReport = validateOfficialExplanations(
    repo,
    checkBundledCopy: check || outIdx >= 0,
  );
  report.errors.addAll(explanationsReport.errors);
  report.warnings.addAll(explanationsReport.warnings);
  final glossaryReport = validateGlossary(
    repo,
    checkBundledCopy: check || outIdx >= 0,
  );
  report.errors.addAll(glossaryReport.errors);
  report.warnings.addAll(glossaryReport.warnings);
  final signsReport = validateSigns(
    repo,
    checkBundledCopies: check || outIdx >= 0,
  );
  report.errors.addAll(signsReport.errors);
  report.warnings.addAll(signsReport.warnings);
  final signLessonsReport = validateSignLessons(
    repo,
    checkBundledCopy: check || outIdx >= 0,
  );
  report.errors.addAll(signLessonsReport.errors);
  report.warnings.addAll(signLessonsReport.warnings);
  final wordPicturesReport = validateWordPictures(
    repo,
    checkBundledCopies: check || outIdx >= 0,
  );
  report.errors.addAll(wordPicturesReport.errors);
  report.warnings.addAll(wordPicturesReport.warnings);
  for (final w in report.warnings) {
    stdout.writeln('warning: $w');
  }
  for (final e in report.errors) {
    stderr.writeln('error: $e');
  }
  stdout.writeln('${(pack['concepts'] as List).length} concepts, '
      '${(pack['lessons'] as List).length} lessons, '
      '${report.errors.length} errors, ${report.warnings.length} warnings');
  if (!report.ok) exit(1);
  if (check) return;
  File(out)
    ..createSync(recursive: true)
    ..writeAsStringSync(encodePack(pack));
  stdout.writeln('wrote $out');
  if (outIdx < 0) {
    syncOfficialQuizAssets(repo);
    syncSignsAssets(repo);
    syncSignLessonsAsset(repo);
    stdout.writeln(
        'synced app/assets/official/{quiz_ab,chapters}.json and app/assets/signs/{signs,sign_lessons}.json');
  }
}
