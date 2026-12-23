import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:patente_italiano/app/app_settings.dart';
import 'package:patente_italiano/app/providers.dart';
import 'package:patente_italiano/core/content/content_repository.dart';
import 'package:patente_italiano/features/dictionary/dictionary_detail_screen.dart';
import 'package:patente_italiano/features/dictionary/dictionary_screen.dart';
import 'package:patente_italiano/features/lesson/lesson_player_screen.dart';
import 'package:patente_italiano/ui/ui.dart';

void main() {
  late ContentRepository content;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    content = await ContentRepository.load();
  });

  test('IMG-002/IMG-003 links every approved JPEG word picture to exactly one vocabulary concept in pack.json', () {
    final wordImages = content.images
        .where((img) => img.assetPath.startsWith('assets/media/words/'))
        .toList();
    expect(wordImages.length, greaterThanOrEqualTo(300));
    // One picture per concept, and every picture's concept points back to it.
    final conceptIds = wordImages.map((img) => img.conceptId).toList();
    expect(conceptIds.toSet().length, conceptIds.length);
    for (final img in wordImages) {
      expect(content.getConcept(img.conceptId)?.imageId, img.id);
    }
    expect(wordImages.every((img) => img.assetPath.endsWith('.jpg')), isTrue);

    final veicolo = content.getConcept('voc_veicolo')!;
    expect(veicolo.imageId, 'img_noun_veicolo');
    expect(
      content.getImage(veicolo.imageId!)?.assetPath,
      'assets/media/words/img_noun_veicolo.jpg',
    );

    final autovettura = content.getConcept('voc_autovettura')!;
    expect(autovettura.imageId, 'img_noun_autovettura');
    expect(
      content.getImage(autovettura.imageId!)?.assetPath,
      'assets/media/words/img_noun_autovettura.jpg',
    );

    // Concepts without an approved word picture cleanly remain null (fallback).
    final arresto = content.getConcept('voc_arresto')!;
    expect(arresto.imageId, isNull);
  });

  testWidgets(
    'IMG-002 Lesson and Review cards display approved word pictures and fall back cleanly when absent',
    (tester) async {
      // 1. Lesson 2 (les_users_02): voc_veicolo (step 1 discover) has an approved picture.
      await tester.pumpWidget(
        ProviderScope(
          key: UniqueKey(),
          overrides: [
            learnerStoreProvider.overrideWithValue(InMemoryLearnerStore()),
            contentRepositoryProvider.overrideWith((ref) async => content),
            appSettingsStoreProvider.overrideWithValue(
              InMemoryAppSettingsStore(
                const AppSettings(onboardingCompleted: true),
              ),
            ),
            uiSpeechControllerProvider.overrideWithValue(
              FakeUiSpeechController(),
            ),
          ],
          child: MaterialApp(
            locale: const Locale('en'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            theme: AppTheme.light(),
            home: const LessonPlayerScreen(lessonId: 'les_users_02'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ConceptMediaFrame), findsOneWidget);
      final frame = tester.widget<ConceptMediaFrame>(
        find.byType(ConceptMediaFrame),
      );
      expect(frame.imageAssetPath, 'assets/media/words/img_noun_veicolo.jpg');

      // 2. Review (voluntary extra practice scoped to voc_veicolo): shows picture on choice card.
      await tester.pumpWidget(
        ProviderScope(
          key: UniqueKey(),
          overrides: [
            learnerStoreProvider.overrideWithValue(InMemoryLearnerStore()),
            contentRepositoryProvider.overrideWith((ref) async => content),
            appSettingsStoreProvider.overrideWithValue(
              InMemoryAppSettingsStore(
                const AppSettings(onboardingCompleted: true),
              ),
            ),
            uiSpeechControllerProvider.overrideWithValue(
              FakeUiSpeechController(),
            ),
          ],
          child: MaterialApp(
            locale: const Locale('en'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            theme: AppTheme.light(),
            home: const LessonPlayerScreen(
              reviewMode: true,
              voluntaryExtraPractice: true,
              conceptFilterId: 'voc_veicolo',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      // Voluntary review skips discover steps, landing directly on the choice card.
      expect(
        find.byKey(const Key('lesson_concept_image_voc_veicolo')),
        findsOneWidget,
      );

      // 3. Fallback: concept without image (voc_arresto) uses no-image layout on choice card.
      await tester.pumpWidget(
        ProviderScope(
          key: UniqueKey(),
          overrides: [
            learnerStoreProvider.overrideWithValue(InMemoryLearnerStore()),
            contentRepositoryProvider.overrideWith((ref) async => content),
            appSettingsStoreProvider.overrideWithValue(
              InMemoryAppSettingsStore(
                const AppSettings(onboardingCompleted: true),
              ),
            ),
            uiSpeechControllerProvider.overrideWithValue(
              FakeUiSpeechController(),
            ),
          ],
          child: MaterialApp(
            locale: const Locale('en'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            theme: AppTheme.light(),
            home: const LessonPlayerScreen(
              reviewMode: true,
              voluntaryExtraPractice: true,
              conceptFilterId: 'voc_arresto',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('lesson_concept_image_voc_arresto')),
        findsNothing,
      );
    },
  );

  testWidgets(
    'IMG-002 Dictionary list and detail display approved word pictures cleanly at 200% text scale (360x800)',
    (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            learnerStoreProvider.overrideWithValue(InMemoryLearnerStore()),
            contentRepositoryProvider.overrideWith((ref) async => content),
            appSettingsStoreProvider.overrideWithValue(
              InMemoryAppSettingsStore(
                const AppSettings(onboardingCompleted: true),
              ),
            ),
            uiSpeechControllerProvider.overrideWithValue(
              FakeUiSpeechController(),
            ),
          ],
          child: MediaQuery(
            data: const MediaQueryData(
              size: Size(360, 800),
              textScaler: TextScaler.linear(2.0),
            ),
            child: MaterialApp(
              locale: const Locale('en'),
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              theme: AppTheme.light(),
              home: const Scaffold(body: DictionaryScreen()),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('dictionary_search_input')),
        'veicolo',
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('dict_item_voc_veicolo')), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(
        ProviderScope(
          key: UniqueKey(),
          overrides: [
            learnerStoreProvider.overrideWithValue(InMemoryLearnerStore()),
            contentRepositoryProvider.overrideWith((ref) async => content),
            appSettingsStoreProvider.overrideWithValue(
              InMemoryAppSettingsStore(
                const AppSettings(onboardingCompleted: true),
              ),
            ),
            uiSpeechControllerProvider.overrideWithValue(
              FakeUiSpeechController(),
            ),
          ],
          child: MediaQuery(
            data: const MediaQueryData(
              size: Size(360, 800),
              textScaler: TextScaler.linear(2.0),
            ),
            child: MaterialApp(
              locale: const Locale('en'),
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              theme: AppTheme.light(),
              home: const DictionaryDetailScreen(conceptId: 'voc_veicolo'),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final detailFrame = tester.widget<ConceptMediaFrame>(
        find.byType(ConceptMediaFrame),
      );
      expect(
        detailFrame.imageAssetPath,
        'assets/media/words/img_noun_veicolo.jpg',
      );
      expect(tester.takeException(), isNull);
    },
  );
}
