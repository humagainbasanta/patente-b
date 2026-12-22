import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning/learning.dart';
import 'package:learning/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:patente_italiano/app/app_settings.dart';
import 'package:patente_italiano/app/learner_progress_snapshot.dart';
import 'package:patente_italiano/app/providers.dart';
import 'package:patente_italiano/core/content/content_repository.dart';
import 'package:patente_italiano/main.dart';
import 'package:patente_italiano/ui/ui.dart';

class _FakeProgressTransferService implements ProgressTransferService {
  _FakeProgressTransferService({
    Future<bool> Function()? onExport,
    Future<bool> Function()? onImport,
  }) : _onExport = onExport ?? (() async => true),
       _onImport = onImport ?? (() async => true);

  final Future<bool> Function() _onExport;
  final Future<bool> Function() _onImport;

  int exportCalls = 0;
  int importCalls = 0;

  @override
  Future<bool> exportToUserFile() async {
    exportCalls++;
    return _onExport();
  }

  @override
  Future<bool> importFromUserFile() async {
    importCalls++;
    return _onImport();
  }
}

Future<void> _openSettingsAndScrollTo(WidgetTester tester, Key key) async {
  await tester.tap(find.byKey(const Key('app_shell_settings_button')));
  await tester.pumpAndSettle();
  final finder = find.byKey(key);
  await tester.scrollUntilVisible(
    finder,
    200,
    scrollable: find.byType(Scrollable).last,
  );
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
}

void main() {
  late ContentRepository content;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    content = await ContentRepository.load();
  });

  test('AG-005b export/import l10n strings exist in en, it, and ne', () async {
    final en = await AppLocalizations.delegate.load(const Locale('en'));
    expect(en.settingsExportButton, 'Export progress');
    expect(en.settingsImportButton, 'Import progress');
    expect(
      en.settingsImportBody,
      contains('This replaces your current progress'),
    );
    expect(en.settingsImportSuccess, 'Progress imported.');
    expect(en.settingsExportSuccess, 'Progress exported.');

    final it = await AppLocalizations.delegate.load(const Locale('it'));
    expect(it.settingsExportButton, 'Esporta progressi');
    expect(it.settingsImportButton, 'Importa progressi');
    expect(it.settingsImportSuccess, 'Progressi importati.');
    expect(it.settingsExportSuccess, 'Progressi esportati.');

    final ne = await AppLocalizations.delegate.load(const Locale('ne'));
    expect(ne.settingsExportButton, 'प्रगति निर्यात गर्नुहोस्');
    expect(ne.settingsImportButton, 'प्रगति आयात गर्नुहोस्');
    expect(ne.settingsImportSuccess, 'प्रगति आयात गरियो।');
    expect(ne.settingsExportSuccess, 'प्रगति निर्यात गरियो।');
  });

  testWidgets(
    'AG-005b Export handles success, silent picker cancel, and error',
    (tester) async {
      var mode = 'success';
      final transfer = _FakeProgressTransferService(
        onExport: () async {
          if (mode == 'cancel') return false;
          if (mode == 'error') {
            throw PlatformException(
              code: 'export_failed',
              message: 'disk full',
            );
          }
          return true;
        },
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            learnerStoreProvider.overrideWithValue(InMemoryLearnerStore()),
            learnerProgressTransferProvider.overrideWithValue(transfer),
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
          child: const PatenteItalianoApp(),
        ),
      );
      await tester.pumpAndSettle();

      await _openSettingsAndScrollTo(
        tester,
        const Key('settings_export_button'),
      );

      // 1. Picker cancelled -> silent (no SnackBar, no error).
      mode = 'cancel';
      await tester.tap(find.byKey(const Key('settings_export_button')));
      await tester.pumpAndSettle();
      expect(transfer.exportCalls, 1);
      expect(find.byType(SnackBar), findsNothing);

      // 2. Success -> clear confirmation SnackBar.
      mode = 'success';
      await tester.tap(find.byKey(const Key('settings_export_button')));
      await tester.pumpAndSettle();
      expect(transfer.exportCalls, 2);
      expect(find.text('Progress exported.'), findsOneWidget);

      // Clear SnackBar before testing error.
      ScaffoldMessenger.of(
        tester.element(find.byKey(const Key('settings_export_button'))),
      ).clearSnackBars();
      await tester.pumpAndSettle();

      // 3. Platform failure -> readable error SnackBar.
      mode = 'error';
      await tester.tap(find.byKey(const Key('settings_export_button')));
      await tester.pumpAndSettle();
      expect(transfer.exportCalls, 3);
      expect(
        find.text('Could not export progress. Please try again.'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'AG-005b Import confirms first, stays silent on cancel, shows readable errors, and refreshes Home & due counts on success',
    (tester) async {
      final store = InMemoryLearnerStore();
      final clock = FakeClock(DateTime.utc(2026, 12, 22, 12));
      var mode = 'picker_cancel';

      final transfer = _FakeProgressTransferService(
        onImport: () async {
          switch (mode) {
            case 'picker_cancel':
              return false;
            case 'invalid_file':
              throw const FormatException('Unsupported learner progress file');
            case 'io_error':
              throw PlatformException(code: 'read_failed');
            case 'success':
              // Simulate transactional import populating cards & session.
              final configId = const Scheduler().config.id;
              await store.putCard(
                CardState(
                  cardId: 'voc_strada|meaningRecall|itToSupport|v1',
                  status: CardStatus.review,
                  schedulerConfig: configId,
                  due: DateTime.utc(2026, 12, 22, 10),
                  reps: 2,
                ),
              );
              await store.putCard(
                CardState(
                  cardId: 'voc_corsia|meaningRecall|itToSupport|v1',
                  status: CardStatus.review,
                  schedulerConfig: configId,
                  due: DateTime.utc(2026, 12, 22, 11),
                  reps: 1,
                ),
              );
              await store.putSession(
                SessionState(
                  sessionId: LearnerProgressQueries.sessionIdForLesson(
                    'les_road_01',
                  ),
                  cursor: 12,
                  updatedAt: DateTime.utc(2026, 12, 22, 11),
                ),
              );
              return true;
          }
          return false;
        },
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            learnerStoreProvider.overrideWithValue(store),
            clockProvider.overrideWithValue(clock),
            learnerProgressTransferProvider.overrideWithValue(transfer),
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
          child: const PatenteItalianoApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Initially empty progress on Home.
      expect(find.byKey(const Key('home_review_now_button')), findsNothing);
      expect(find.textContaining('Step 0 of 32'), findsOneWidget);

      await _openSettingsAndScrollTo(
        tester,
        const Key('settings_import_button'),
      );

      // 1. Cancel confirmation dialog -> picker never called, no message.
      await tester.tap(find.byKey(const Key('settings_import_button')));
      await tester.pumpAndSettle();
      expect(find.text('Import progress?'), findsOneWidget);
      expect(
        find.textContaining('This replaces your current progress'),
        findsOneWidget,
      );
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(transfer.importCalls, 0);
      expect(find.byType(SnackBar), findsNothing);

      // 2. Confirm dialog, then cancel Android document picker -> silent.
      mode = 'picker_cancel';
      await tester.tap(find.byKey(const Key('settings_import_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('settings_confirm_import_button')));
      await tester.pumpAndSettle();
      expect(transfer.importCalls, 1);
      expect(find.byType(SnackBar), findsNothing);

      // 3. Invalid JSON/backup file -> readable error message.
      mode = 'invalid_file';
      await tester.tap(find.byKey(const Key('settings_import_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('settings_confirm_import_button')));
      await tester.pumpAndSettle();
      expect(transfer.importCalls, 2);
      expect(
        find.text(
          'Could not import: this file is not a valid Patente Italiano progress backup.',
        ),
        findsOneWidget,
      );

      ScaffoldMessenger.of(
        tester.element(find.byKey(const Key('settings_import_button'))),
      ).clearSnackBars();
      await tester.pumpAndSettle();

      // 4. Platform/IO error -> readable error message.
      mode = 'io_error';
      await tester.tap(find.byKey(const Key('settings_import_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('settings_confirm_import_button')));
      await tester.pumpAndSettle();
      expect(transfer.importCalls, 3);
      expect(
        find.text('Could not import progress. Please try another file.'),
        findsOneWidget,
      );

      ScaffoldMessenger.of(
        tester.element(find.byKey(const Key('settings_import_button'))),
      ).clearSnackBars();
      await tester.pumpAndSettle();

      // 5. Valid import -> success SnackBar + Home & due counts refreshed.
      mode = 'success';
      await tester.tap(find.byKey(const Key('settings_import_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('settings_confirm_import_button')));
      await tester.pumpAndSettle();
      expect(transfer.importCalls, 4);
      expect(find.text('Progress imported.'), findsOneWidget);

      // Navigate back to Home and verify refreshed due banner + lesson cursor.
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('2 cards due for review'), findsOneWidget);
      expect(find.text('Resume lesson'), findsOneWidget);
      expect(find.textContaining('Step 12 of 32'), findsOneWidget);

      // Review tab also reflects the refreshed due count.
      await tester.tap(find.text('Review'));
      await tester.pumpAndSettle();
      expect(find.text('2 cards due for review'), findsOneWidget);
    },
  );
}
