import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/dictionary/dictionary_detail_screen.dart';
import '../features/dictionary/dictionary_screen.dart';
import '../features/exam/exam_screen.dart';
import '../features/home/home_screen.dart';
import '../features/lesson/lesson_player_screen.dart';
import '../features/onboarding/onboarding_screen.dart';
import '../features/progress/progress_screen.dart';
import '../features/review/review_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/signs/sign_detail_screen.dart';
import '../features/signs/sign_lesson_player_screen.dart';
import '../features/signs/signs_attribution_screen.dart';
import '../features/signs/signs_screen.dart';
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
  static const signsAttribution = '/settings/signs-attribution';
  static const signs = '/signs';
  static const reviewSession = '/review-session';

  static String lesson(String lessonId) => '/lesson/$lessonId';
  static String signLesson(String lessonId) => '/sign-lesson/$lessonId';
  static String conceptDetail(String conceptId) => '/dictionary/$conceptId';
  static String signDetail(String signId) => '/signs/$signId';
  static String signsForKind(String? kind) =>
      kind == null ? signs : '$signs?kind=${Uri.encodeQueryComponent(kind)}';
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
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: AppRoutes.settings,
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: AppRoutes.signsAttribution,
        builder: (context, state) => const SignsAttributionScreen(),
      ),
      GoRoute(
        path: AppRoutes.signs,
        builder: (context, state) =>
            SignsScreen(initialKind: state.uri.queryParameters['kind']),
      ),
      GoRoute(
        path: '/signs/:signId',
        builder: (context, state) =>
            SignDetailScreen(signId: state.pathParameters['signId'] ?? ''),
      ),
      GoRoute(
        path: '/lesson/:lessonId',
        builder: (context, state) =>
            LessonPlayerScreen(lessonId: state.pathParameters['lessonId']),
      ),
      GoRoute(
        path: '/sign-lesson/:lessonId',
        builder: (context, state) => SignLessonPlayerScreen(
          lessonId: state.pathParameters['lessonId'] ?? '',
        ),
      ),
      GoRoute(
        path: AppRoutes.reviewSession,
        builder: (context, state) => LessonPlayerScreen(
          reviewMode: true,
          voluntaryExtraPractice: state.uri.queryParameters['extra'] == 'true',
          strugglingPractice: state.uri.queryParameters['struggling'] == 'true',
          conceptFilterId: state.uri.queryParameters['concept'],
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
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.review,
                builder: (context, state) => const ReviewScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.dictionary,
                builder: (context, state) => const DictionaryScreen(),
                routes: [
                  GoRoute(
                    path: ':conceptId',
                    builder: (context, state) => DictionaryDetailScreen(
                      conceptId: state.pathParameters['conceptId'] ?? '',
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
                builder: (context, state) => const ExamScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.progress,
                builder: (context, state) => const ProgressScreen(),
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
