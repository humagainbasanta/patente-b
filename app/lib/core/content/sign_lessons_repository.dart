import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

enum SignLessonStepType { discover, pickName, pickSign, listenPick, officialTf }

@immutable
class SignLessonStep {
  const SignLessonStep({
    required this.id,
    required this.type,
    required this.signId,
    this.optionSignIds = const [],
    this.questionId,
  });

  final String id;
  final SignLessonStepType type;
  final String signId;
  final List<String> optionSignIds;
  final int? questionId;
}

@immutable
class SignLesson {
  const SignLesson({
    required this.id,
    required this.order,
    required this.kind,
    required this.titleIt,
    required this.titleEn,
    required this.titleNe,
    required this.signIds,
    required this.steps,
  });

  final String id;
  final int order;
  final String kind;
  final String titleIt;
  final String titleEn;
  final String titleNe;
  final List<String> signIds;
  final List<SignLessonStep> steps;

  String subtitle(String supportLocaleCode) => switch (supportLocaleCode) {
    'ne' => titleNe.isNotEmpty ? titleNe : titleEn,
    'it' => titleIt,
    _ => titleEn,
  };
}

/// Immutable repository of the 9 generated Road-signs Learn lessons
/// (`assets/signs/sign_lessons.json`, built from `content/signs/signs.json` by
/// `tools/content/bin/build_sign_lessons.dart`, `AG-011F`).
class SignLessonsRepository {
  const SignLessonsRepository._(this.lessons, this._byId);

  const SignLessonsRepository.empty() : lessons = const [], _byId = const {};

  static const assetKey = 'assets/signs/sign_lessons.json';

  static String sessionIdFor(String lessonId) => 'sign_lesson:$lessonId';

  final List<SignLesson> lessons;
  final Map<String, SignLesson> _byId;

  bool get isEmpty => lessons.isEmpty;

  SignLesson? getLesson(String id) => _byId[id];

  static Future<SignLessonsRepository> load({AssetBundle? bundle}) async {
    try {
      final raw = await (bundle ?? rootBundle).loadString(assetKey);
      return fromJsonString(raw);
    } catch (_) {
      return const SignLessonsRepository.empty();
    }
  }

  static SignLessonsRepository fromJsonString(String source) {
    final doc = jsonDecode(source) as Map<String, Object?>;
    final rawLessons = (doc['lessons'] as List?) ?? const [];
    final lessons = <SignLesson>[];
    final byId = <String, SignLesson>{};

    for (final raw in rawLessons.whereType<Map<String, Object?>>()) {
      final id = raw['id'] as String;
      final title = (raw['title'] as Map?)?.cast<String, Object?>() ?? const {};
      final rawSteps = (raw['steps'] as List?) ?? const [];
      final steps = <SignLessonStep>[];
      for (final rs in rawSteps.whereType<Map<String, Object?>>()) {
        final type = switch (rs['type'] as String?) {
          'discover' => SignLessonStepType.discover,
          'pick_name' => SignLessonStepType.pickName,
          'pick_sign' => SignLessonStepType.pickSign,
          'listen_pick' => SignLessonStepType.listenPick,
          'official_tf' => SignLessonStepType.officialTf,
          _ => null,
        };
        if (type == null) continue;
        steps.add(
          SignLessonStep(
            id: rs['id'] as String,
            type: type,
            signId: rs['sign_id'] as String,
            optionSignIds: List.unmodifiable(
              ((rs['option_sign_ids'] as List?) ?? const []).cast<String>(),
            ),
            questionId: rs['question_id'] as int?,
          ),
        );
      }
      final lesson = SignLesson(
        id: id,
        order: (raw['order'] as int?) ?? lessons.length + 1,
        kind: (raw['kind'] as String?) ?? '',
        titleIt: (title['it'] as String?) ?? id,
        titleEn: (title['en'] as String?) ?? id,
        titleNe: (title['ne'] as String?) ?? '',
        signIds: List.unmodifiable(
          ((raw['sign_ids'] as List?) ?? const []).cast<String>(),
        ),
        steps: List.unmodifiable(steps),
      );
      lessons.add(lesson);
      byId[id] = lesson;
    }
    lessons.sort((a, b) => a.order.compareTo(b.order));
    return SignLessonsRepository._(
      List.unmodifiable(lessons),
      Map.unmodifiable(byId),
    );
  }
}
