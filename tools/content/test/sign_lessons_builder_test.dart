import 'dart:io';

import 'package:content_tools/sign_lessons_builder.dart';
import 'package:test/test.dart';

final repo = Directory.current.parent.parent.path;

void main() {
  test(
    'buildSignLessonsData prioritizes signs with quiz_ids, creates all 5 step types, and validates cleanly',
    () {
      final signs = <Map<String, Object?>>[];
      for (final spec in signLessonGroupSpecs) {
        for (var i = 0; i < 12; i++) {
          signs.add({
            'id': 'sig_${spec.kind}_$i',
            'kind': spec.kind,
            'name_it': '${spec.titleIt} $i',
            'meaning_en': '${spec.titleEn} $i',
            'meaning_ne': '${spec.titleNe} $i',
            'quiz_ids': i < 10 ? [1000 * spec.order + i] : <int>[],
          });
        }
      }
      final validQuizIds = <int>{
        for (final spec in signLessonGroupSpecs)
          for (var i = 0; i < 10; i++) 1000 * spec.order + i,
      };
      final doc = buildSignLessonsData(
        signs: signs,
        validQuizIds: validQuizIds,
      );
      final lessons = (doc['lessons'] as List).cast<Map<String, Object?>>();
      expect(lessons, hasLength(9));
      for (final lesson in lessons) {
        final signIds = (lesson['sign_ids'] as List).cast<String>();
        expect(signIds, hasLength(10));
        // Signs without quiz_ids (10, 11) should be excluded in favor of 0..9!
        expect(signIds.any((id) => id.endsWith('_10')), isFalse);
        final steps = (lesson['steps'] as List).cast<Map<String, Object?>>();
        expect(
          steps.map((s) => s['type']).toSet(),
          containsAll({
            'discover',
            'pick_name',
            'pick_sign',
            'listen_pick',
            'official_tf',
          }),
        );
        expect(
          steps.where((s) => s['type'] == 'official_tf'),
          hasLength(3),
        );
      }

      final report = validateSignLessonsData(
        doc: doc,
        validSignIds: {for (final s in signs) s['id'] as String},
        validQuizIds: validQuizIds,
      );
      expect(report.ok, isTrue, reason: report.errors.join('\n'));
    },
  );

  test('real repo sign_lessons.json validates with 0 errors', () {
    final report = validateSignLessons(repo, checkBundledCopy: true);
    expect(report.ok, isTrue, reason: report.errors.join('\n'));
  });
}
