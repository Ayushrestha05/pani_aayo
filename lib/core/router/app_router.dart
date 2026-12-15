import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/explore/presentation/explore_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/insights/presentation/insights_screen.dart';
import '../../features/notices/data/notices_repository.dart';
import '../../features/notices/presentation/notices_screen.dart';
import '../../features/onboarding/presentation/onboarding_screen.dart';
import '../storage/preferences_service.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/changelog/presentation/changelog_screen.dart';
import '../../l10n/generated/app_localizations.dart';
import 'app_shell.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<bool>(
    ref.read(appSettingsProvider).onboardingCompleted,
  );
  ref.onDispose(refresh.dispose);
  ref.listen(
    appSettingsProvider.select((s) => s.onboardingCompleted),
    (_, next) => refresh.value = next,
  );
  return GoRouter(
    initialLocation: '/home',
    refreshListenable: refresh,
    redirect: (context, state) {
      final completed = ref.read(appSettingsProvider).onboardingCompleted;
      final onOnboarding = state.matchedLocation == '/onboarding';
      if (!completed && !onOnboarding) return '/onboarding';
      if (completed && onOnboarding) return '/home';
      return null;
    },
    routes: [
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => const HomeScreen(),
                routes: [
                  GoRoute(
                    path: 'schedule/:rowId',
                    builder: (context, state) => ScheduleDetailScreen(
                      rowId: state.pathParameters['rowId'] ?? '',
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/explore',
                builder: (context, state) => const ExploreScreen(),
                routes: [
                  GoRoute(
                    path: 'area',
                    builder: (context, state) => ExploreAreaScreen(
                      query: state.uri.queryParameters['q'] ?? '',
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/insights',
                builder: (context, state) => const InsightsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/notices',
                builder: (context, state) => const NoticesScreen(),
                routes: [
                  GoRoute(
                    path: ':id',
                    builder: (context, state) {
                      final id = state.pathParameters['id'] ?? '';
                      return Consumer(
                        builder: (context, ref, _) {
                          final l = AppLocalizations.of(context)!;
                          final notices =
                              ref.watch(noticesProvider).value?.items ??
                              const [];
                          for (final n in notices) {
                            if ('${n.id}' == id) {
                              return NoticeDetailScreen(notice: n);
                            }
                          }
                          return Scaffold(
                            appBar: AppBar(title: Text(l.noticeDetail)),
                            body: Center(child: Text(l.noNotices)),
                          );
                        },
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/settings',
                builder: (context, state) => const SettingsScreen(),
                routes: [
                  GoRoute(
                    path: 'changelog',
                    builder: (context, state) => const ChangelogScreen(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
});
