import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../ui/ui.dart';
import 'providers.dart';

abstract final class AppRoutes {
  static const onboarding = '/onboarding';
  static const learn = '/learn';
  static const review = '/review';
  static const dictionary = '/dictionary';
  static const exam = '/exam';
  static const progress = '/progress';
  static const settings = '/settings';
  static const reviewSession = '/review-session';

  static String lesson(String lessonId) => '/lesson/$lessonId';
  static String conceptDetail(String conceptId) => '/dictionary/$conceptId';
}

class _RouterRefreshNotifier extends ChangeNotifier {
  void refresh() => notifyListeners();
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = _RouterRefreshNotifier();
  ref.listen(appSettingsProvider, (_, _) => refreshNotifier.refresh());
  ref.onDispose(refreshNotifier.dispose);

  final router = GoRouter(
    initialLocation: AppRoutes.learn,
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final settingsAsync = ref.read(appSettingsProvider);
      if (settingsAsync.isLoading || !settingsAsync.hasValue) return null;
      final onboarded = settingsAsync.requireValue.onboardingCompleted;
      final onOnboarding = state.matchedLocation == AppRoutes.onboarding;
      if (!onboarded && !onOnboarding) return AppRoutes.onboarding;
      if (onboarded && onOnboarding) return AppRoutes.learn;
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (context, state) => const _BootstrapOnboardingScreen(),
      ),
      GoRoute(
        path: AppRoutes.settings,
        builder: (context, state) => const _BootstrapPlaceholderScreen(
          destination: null,
          customTitle: 'Settings',
        ),
      ),
      GoRoute(
        path: '/lesson/:lessonId',
        builder: (context, state) => _BootstrapPlaceholderScreen(
          destination: null,
          customTitle: 'Lesson ${state.pathParameters['lessonId'] ?? ''}',
        ),
      ),
      GoRoute(
        path: AppRoutes.reviewSession,
        builder: (context, state) => const _BootstrapPlaceholderScreen(
          destination: null,
          customTitle: 'Review session',
        ),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            _AppShellScaffold(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.learn,
                builder: (context, state) => const _BootstrapPlaceholderScreen(
                  destination: AppDestination.learn,
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.review,
                builder: (context, state) => const _BootstrapPlaceholderScreen(
                  destination: AppDestination.review,
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.dictionary,
                builder: (context, state) => const _BootstrapPlaceholderScreen(
                  destination: AppDestination.dictionary,
                ),
                routes: [
                  GoRoute(
                    path: ':conceptId',
                    builder: (context, state) => _BootstrapPlaceholderScreen(
                      destination: AppDestination.dictionary,
                      customTitle:
                          state.pathParameters['conceptId'] ?? 'Dictionary',
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.exam,
                builder: (context, state) => const _BootstrapPlaceholderScreen(
                  destination: AppDestination.exam,
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.progress,
                builder: (context, state) => const _BootstrapPlaceholderScreen(
                  destination: AppDestination.progress,
                ),
              ),
            ],
          ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

class _AppShellScaffold extends ConsumerWidget {
  const _AppShellScaffold({required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final contentAsync = ref.watch(contentRepositoryProvider);
    final progressAsync = ref.watch(learnerProgressProvider);
    final dueCount = progressAsync.value?.dueCount ?? 0;
    final isDraft = contentAsync.value?.isDraft ?? false;

    return AppShell(
      selectedDestination: AppDestination.values[navigationShell.currentIndex],
      onDestinationSelected: (dest) => navigationShell.goBranch(
        dest.index,
        initialLocation: dest.index == navigationShell.currentIndex,
      ),
      onOpenSettings: () => context.push(AppRoutes.settings),
      dueCount: dueCount,
      showDraftBadge: isDraft,
      body: navigationShell,
    );
  }
}

class _BootstrapOnboardingScreen extends ConsumerWidget {
  const _BootstrapOnboardingScreen();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.appTitle)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.space4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.appTitle, style: context.appTypography.headline),
              const SizedBox(height: AppSpacing.space3),
              Text(
                l10n.offlineIndicatorLabel,
                style: context.appTypography.bodyLarge,
              ),
              const Spacer(),
              FilledButton(
                key: const Key('bootstrap_onboarding_continue'),
                onPressed: () => ref
                    .read(appSettingsProvider.notifier)
                    .completeOnboarding(
                      supportLocaleCode: 'en',
                      dailyGoalMinutes: 10,
                    ),
                child: Text(l10n.actionContinue),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BootstrapPlaceholderScreen extends ConsumerWidget {
  const _BootstrapPlaceholderScreen({
    required this.destination,
    this.customTitle,
  });

  final AppDestination? destination;
  final String? customTitle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final contentAsync = ref.watch(contentRepositoryProvider);
    final body = contentAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, _) => Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.space4),
          child: Text('$err'),
        ),
      ),
      data: (content) => ListView(
        padding: const EdgeInsets.all(AppSpacing.space4),
        children: [
          Text(
            customTitle ?? destination?.label(l10n) ?? l10n.appTitle,
            style: context.appTypography.headline,
          ),
          const SizedBox(height: AppSpacing.space2),
          Text(
            '${content.packId} · ${content.version} (${content.concepts.length} concepts, ${content.lessons.length} lesson)',
            style: context.appTypography.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.space3),
          Text(
            l10n.placeholderTabComingSoon,
            style: context.appTypography.bodyLarge,
          ),
        ],
      ),
    );

    if (destination != null) return body;
    return Scaffold(
      appBar: AppBar(title: Text(customTitle ?? l10n.appTitle)),
      body: SafeArea(child: body),
    );
  }
}
