import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:patente_italiano/core/content/content_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'bundled draft pack loads with images and marked English fallbacks',
    () async {
      final repository = await ContentRepository.load();
      expect(repository.packId, 'core');
      expect(repository.version, '1.0.0-draft');
      expect(repository.isDraft, isTrue);
      expect(repository.concepts.length, greaterThanOrEqualTo(15));
      expect(repository.lessons.length, greaterThanOrEqualTo(2));
      expect(repository.images, hasLength(8));

      final lesson = repository.getLesson('les_road_01')!;
      expect(lesson.isDraft, isTrue);
      expect(lesson.steps, hasLength(32));
      expect(lesson.title('ne').usedEnglishFallback, isFalse);
      final concept = repository.getConcept('voc_strada')!;
      expect(concept.pos, 'noun');
      expect(concept.displayIt, 'la strada');
      expect(concept.exampleEn, isNotEmpty);
      expect(concept.meaning('ne').text, 'सडक');
      expect(concept.meaning('ne').usedEnglishFallback, isFalse);

      final incrocio = repository.getConcept('voc_incrocio')!;
      expect(incrocio.displayIt, "l'incrocio");
      expect(
        repository.search('l’incrocio').map((item) => item.id),
        contains('voc_incrocio'),
      );
      expect(
        repository.search('rotatoria').map((item) => item.id),
        contains('voc_rotatoria'),
      );
      expect(
        repository
            .search('traffic light', supportLocale: 'ne')
            .map((i) => i.id),
        contains('voc_semaforo'),
      );

      final image = repository.getImage(concept.imageId!)!;
      expect(image.isDraft, isTrue);
      expect(image.assetPath, 'assets/media/lesson1/strada.webp');
      expect(image.license, isNotEmpty);
      expect(image.altText('ne').usedEnglishFallback, isTrue);
      expect(
        (await rootBundle.load(image.assetPath)).lengthInBytes,
        greaterThan(0),
      );

      final feedback = lesson.steps
          .firstWhere((step) => step.id == 'ex_voc_strada_meaning')
          .feedback('ne');
      expect(feedback.usedEnglishFallback, isTrue);
      expect(feedback.text, isNotEmpty);
      expect(
        repository.search('strada').map((item) => item.id),
        contains('voc_strada'),
      );
      expect(
        repository.search('सडक', supportLocale: 'ne').map((item) => item.id),
        contains('voc_strada'),
      );
    },
  );

  test('rejects unsupported, orphaned and unsafe packs', () async {
    final source = await rootBundle.loadString(ContentRepository.assetKey);
    final original = jsonDecode(source) as Map<String, dynamic>;

    final wrongFormat = jsonDecode(source) as Map<String, dynamic>;
    wrongFormat['format'] = 999;
    expect(
      () => ContentRepository.fromJson(jsonEncode(wrongFormat)),
      throwsFormatException,
    );

    final orphaned = jsonDecode(source) as Map<String, dynamic>;
    (orphaned['lessons'] as List).first['concept_ids'].add('missing_concept');
    expect(
      () => ContentRepository.fromJson(jsonEncode(orphaned)),
      throwsFormatException,
    );

    final unsafe = jsonDecode(source) as Map<String, dynamic>;
    (unsafe['images'] as List).first['file'] = 'media/../private.txt';
    expect(
      () => ContentRepository.fromJson(jsonEncode(unsafe)),
      throwsFormatException,
    );

    expect(original['format'], 1);
  });
}
