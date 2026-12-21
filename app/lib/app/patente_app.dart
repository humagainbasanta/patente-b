import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../ui/ui.dart';
import 'app_settings.dart';
import 'app_router.dart';
import 'providers.dart';

/// Root Flutter application wired to Riverpod providers, [AppTheme],
/// [AppLocalizations], and `go_router` (`COD-004`).
class PatenteItalianoApp extends ConsumerWidget {
  const PatenteItalianoApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsAsync = ref.watch(appSettingsProvider);
    final router = ref.watch(appRouterProvider);
    final settings = settingsAsync.value ?? const AppSettings();
    final locale = Locale(settings.supportLocaleCode);

    return LayoutBuilder(
      builder: (context, constraints) {
        final isExpanded = constraints.maxWidth >= AppBreakpoints.expandedMin;
        final lightTheme = settings.highContrast
            ? AppTheme.highContrastLight(
                locale: locale,
                isExpanded: isExpanded,
                reduceMotion: settings.reduceMotion,
              )
            : AppTheme.light(
                locale: locale,
                isExpanded: isExpanded,
                reduceMotion: settings.reduceMotion,
              );
        final darkTheme = settings.highContrast
            ? AppTheme.highContrastDark(
                locale: locale,
                isExpanded: isExpanded,
                reduceMotion: settings.reduceMotion,
              )
            : AppTheme.dark(
                locale: locale,
                isExpanded: isExpanded,
                reduceMotion: settings.reduceMotion,
              );

        return MaterialApp.router(
          debugShowCheckedModeBanner: false,
          onGenerateTitle: (ctx) => AppLocalizations.of(ctx).appTitle,
          locale: locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          theme: lightTheme,
          darkTheme: darkTheme,
          routerConfig: router,
        );
      },
    );
  }
}
