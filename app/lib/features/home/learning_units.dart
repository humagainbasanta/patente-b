import 'package:material_ui/material_ui.dart';

import '../../core/content/content_repository.dart';

/// A Ministry-aligned learning chapter/unit that groups related lessons on the
/// Home path (`CNT-012`).
class LearningUnit {
  const LearningUnit({
    required this.id,
    required this.order,
    required this.titleIt,
    required this.titleEn,
    required this.titleNe,
    required this.icon,
    required this.topicIds,
  });

  final String id;
  final int order;
  final String titleIt;
  final String titleEn;
  final String titleNe;
  final IconData icon;
  final Set<String> topicIds;

  String subtitle(String supportLocaleCode) => switch (supportLocaleCode) {
    'ne' => titleNe,
    'it' => titleIt,
    _ => titleEn,
  };
}

/// Ordered lesson entry paired with its 1-based global lesson number and
/// optional prerequisite lesson so sequential unlocking stays unchanged across
/// chapter boundaries.
class NumberedLesson {
  const NumberedLesson({
    required this.lessonNumber,
    required this.lesson,
    required this.prerequisite,
  });

  final int lessonNumber;
  final ContentLesson lesson;
  final ContentLesson? prerequisite;
}

class LearningUnitGroup {
  const LearningUnitGroup({
    required this.unit,
    required this.chapterNumber,
    required this.lessons,
  });

  final LearningUnit unit;
  final int chapterNumber;
  final List<NumberedLesson> lessons;
}

/// Ministry-aligned learning path chapters (`docs/handoffs/AG-009-exam-practice.md`).
class LearningUnitsCatalog {
  LearningUnitsCatalog._();

  static const List<LearningUnit> units = [
    LearningUnit(
      id: 'unit_road_vehicles',
      order: 1,
      titleIt: 'Strada e veicoli',
      titleEn: 'Road & vehicles',
      titleNe: 'सडक र सवारी',
      icon: Icons.directions_car_outlined,
      topicIds: {
        'top_road_parts',
        'top_road_users',
        'top_road_places',
        'top_vehicle_parts',
      },
    ),
    LearningUnit(
      id: 'unit_exam_language',
      order: 2,
      titleIt: 'Azioni e linguaggio d’esame',
      titleEn: 'Driving actions & exam language',
      titleNe: 'ड्राइभिङ क्रिया र परीक्षा भाषा',
      icon: Icons.translate_rounded,
      topicIds: {
        'top_driving_verbs',
        'top_traffic_verbs',
        'top_rule_adjectives',
        'top_exam_adverbs',
        'top_grammar_modality',
      },
    ),
    LearningUnit(
      id: 'unit_signals',
      order: 3,
      titleIt: 'Segnali',
      titleEn: 'Traffic signs & signals',
      titleNe: 'ट्राफिक सङ्केतहरू',
      icon: Icons.warning_amber_rounded,
      topicIds: {'top_signals'},
    ),
    LearningUnit(
      id: 'unit_priority',
      order: 4,
      titleIt: 'Precedenza',
      titleEn: 'Right of way',
      titleNe: 'प्राथमिकता',
      icon: Icons.merge_type_rounded,
      topicIds: {'top_priority'},
    ),
    LearningUnit(
      id: 'unit_speed_distance',
      order: 5,
      titleIt: 'Velocità e distanza',
      titleEn: 'Speed & distance',
      titleNe: 'गति र दूरी',
      icon: Icons.speed_rounded,
      topicIds: {'top_speed_distance'},
    ),
    LearningUnit(
      id: 'unit_overtake_stop',
      order: 6,
      titleIt: 'Sorpasso, fermata e sosta',
      titleEn: 'Overtaking, stopping & parking',
      titleNe: 'ओभरटेकिङ, रोकाइ र पार्किङ',
      icon: Icons.local_parking_rounded,
      topicIds: {'top_overtake_stop', 'top_overtake', 'top_stopping'},
    ),
    LearningUnit(
      id: 'unit_lights_safety',
      order: 7,
      titleIt: 'Luci, dispositivi e sicurezza',
      titleEn: 'Lights, devices & road safety',
      titleNe: 'बत्ती, उपकरण र सडक सुरक्षा',
      icon: Icons.lightbulb_outline_rounded,
      topicIds: {'top_lights_safety', 'top_lights', 'top_safety'},
    ),
    LearningUnit(
      id: 'unit_docs_environment',
      order: 8,
      titleIt: 'Patente, documenti e ambiente',
      titleEn: 'Licence, documents & environment',
      titleNe: 'लाइसेन्स, कागजात र वातावरण',
      icon: Icons.badge_outlined,
      topicIds: {'top_docs_environment', 'top_license', 'top_environment'},
    ),
  ];

  static const LearningUnit fallbackUnit = LearningUnit(
    id: 'unit_general',
    order: 99,
    titleIt: 'Percorso di studio',
    titleEn: 'Learning path',
    titleNe: 'अध्ययन मार्ग',
    icon: Icons.school_outlined,
    topicIds: {},
  );

  static LearningUnit unitForTopic(String? topicId) {
    if (topicId == null) return fallbackUnit;
    for (final unit in units) {
      if (unit.topicIds.contains(topicId)) return unit;
    }
    return fallbackUnit;
  }

  /// Groups [sortedLessons] into contiguous chapters/units while strictly
  /// preserving ascending lesson order, 1-based global lesson numbers, and
  /// sequential prerequisites.
  static List<LearningUnitGroup> groupLessons(
    List<ContentLesson> sortedLessons,
  ) {
    final groups = <LearningUnitGroup>[];
    LearningUnit? currentUnit;
    var currentLessons = <NumberedLesson>[];

    void flush() {
      if (currentUnit == null || currentLessons.isEmpty) return;
      groups.add(
        LearningUnitGroup(
          unit: currentUnit,
          chapterNumber: groups.length + 1,
          lessons: List.unmodifiable(currentLessons),
        ),
      );
      currentLessons = [];
    }

    for (var i = 0; i < sortedLessons.length; i++) {
      final lesson = sortedLessons[i];
      final unit = unitForTopic(lesson.topicId);
      if (currentUnit != null && currentUnit.id != unit.id) {
        flush();
      }
      currentUnit = unit;
      currentLessons.add(
        NumberedLesson(
          lessonNumber: i + 1,
          lesson: lesson,
          prerequisite: i > 0 ? sortedLessons[i - 1] : null,
        ),
      );
    }
    flush();

    return groups;
  }
}
