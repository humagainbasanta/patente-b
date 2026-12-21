import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:patente_italiano/app/app_settings.dart';
import 'package:patente_italiano/app/providers.dart';
import 'package:patente_italiano/core/db/learner_database.dart';
import 'package:patente_italiano/main.dart';
import 'package:patente_italiano/ui/ui.dart';

void main() {
  testWidgets('app boots into onboarding then shell via Riverpod + go_router', (
    tester,
  ) async {
    final db = LearnerDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          learnerDatabaseProvider.overrideWithValue(db),
          appSettingsStoreProvider.overrideWithValue(
            InMemoryAppSettingsStore(),
          ),
          uiSpeechControllerProvider.overrideWithValue(
            FakeUiSpeechController(),
          ),
        ],
        child: const PatenteItalianoApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Learn Italian for Patente B'), findsOneWidget);
  });
}
