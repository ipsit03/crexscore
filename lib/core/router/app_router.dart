import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/auth/presentation/screens/forgot_password_screen.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/cricket/matches/presentation/screens/matches_screen.dart';
import '../../features/cricket/matches/presentation/screens/match_creation_screen.dart';
import '../../features/cricket/matches/presentation/screens/match_detail_screen.dart';
import '../../features/cricket/scoring/presentation/screens/live_scoring_screen.dart';
import '../../features/cricket/tournaments/presentation/screens/tournaments_screen.dart';
import '../../features/cricket/tournaments/presentation/screens/tournament_detail_screen.dart';
import '../../features/cricket/tournaments/presentation/screens/create_tournament_screen.dart';
import '../../features/cricket/teams/presentation/screens/team_detail_screen.dart';
import '../../features/cricket/teams/presentation/screens/create_team_screen.dart';
import '../../features/stats/presentation/screens/stats_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/profile/presentation/screens/settings_screen.dart';
import '../../features/profile/presentation/screens/edit_profile_screen.dart';
import '../shell/main_shell.dart';

part 'app_router.g.dart';

/// Route names as constants — avoids typo bugs
abstract class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';

  // Shell routes
  static const String home = '/home';
  static const String cricket = '/cricket';
  static const String stats = '/stats';
  static const String profile = '/profile';

  // Nested cricket routes
  static const String matchDetail = '/cricket/match/:matchId';
  static const String matchCreate = '/cricket/match/create';
  static const String liveScoring = '/cricket/match/:matchId/scoring';
  static const String tournamentDetail = '/cricket/tournament/:tournamentId';
  static const String tournamentCreate = '/cricket/tournament/create';
  static const String teamDetail = '/cricket/team/:teamId';
  static const String teamCreate = '/cricket/team/create';

  // Profile nested
  static const String settings = '/profile/settings';
  static const String editProfile = '/profile/edit';
  static const String userProfile = '/user/:userId';
}

@riverpod
GoRouter appRouter(AppRouterRef ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: AppRoutes.splash,
    debugLogDiagnostics: false,
    redirect: (context, state) {
      final isAuthenticated = authState.valueOrNull?.isAuthenticated ?? false;
      final isAuthRoute = state.matchedLocation == AppRoutes.login ||
          state.matchedLocation == AppRoutes.register ||
          state.matchedLocation == AppRoutes.forgotPassword ||
          state.matchedLocation == AppRoutes.splash;

      if (!isAuthenticated && !isAuthRoute) return AppRoutes.login;
      if (isAuthenticated && isAuthRoute) return AppRoutes.home;
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (_, __) => const _SplashRedirect(),
      ),
      GoRoute(
        path: AppRoutes.login,
        pageBuilder: (_, state) => _buildPage(state, const LoginScreen()),
      ),
      GoRoute(
        path: AppRoutes.register,
        pageBuilder: (_, state) => _buildPage(state, const RegisterScreen()),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        pageBuilder: (_, state) => _buildPage(state, const ForgotPasswordScreen()),
      ),

      // Main shell with bottom nav
      StatefulShellRoute.indexedStack(
        builder: (_, __, navigationShell) => MainShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                pageBuilder: (_, state) => _buildPage(state, const HomeScreen()),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.cricket,
                pageBuilder: (_, state) => _buildPage(state, const MatchesScreen()),
                routes: [
                  GoRoute(
                    path: 'match/create',
                    pageBuilder: (_, state) => _buildPage(state, const MatchCreationScreen()),
                  ),
                  GoRoute(
                    path: 'match/:matchId',
                    pageBuilder: (_, state) => _buildPage(
                      state,
                      MatchDetailScreen(matchId: state.pathParameters['matchId']!),
                    ),
                    routes: [
                      GoRoute(
                        path: 'scoring',
                        pageBuilder: (_, state) => _buildPage(
                          state,
                          LiveScoringScreen(matchId: state.pathParameters['matchId']!),
                        ),
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'tournament/create',
                    pageBuilder: (_, state) => _buildPage(state, const CreateTournamentScreen()),
                  ),
                  GoRoute(
                    path: 'tournament/:tournamentId',
                    pageBuilder: (_, state) => _buildPage(
                      state,
                      TournamentDetailScreen(tournamentId: state.pathParameters['tournamentId']!),
                    ),
                  ),
                  GoRoute(
                    path: 'team/create',
                    pageBuilder: (_, state) => _buildPage(state, const CreateTeamScreen()),
                  ),
                  GoRoute(
                    path: 'team/:teamId',
                    pageBuilder: (_, state) => _buildPage(
                      state,
                      TeamDetailScreen(teamId: state.pathParameters['teamId']!),
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.stats,
                pageBuilder: (_, state) => _buildPage(state, const StatsScreen()),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.profile,
                pageBuilder: (_, state) => _buildPage(state, const ProfileScreen()),
                routes: [
                  GoRoute(
                    path: 'settings',
                    pageBuilder: (_, state) => _buildPage(state, const SettingsScreen()),
                  ),
                  GoRoute(
                    path: 'edit',
                    pageBuilder: (_, state) => _buildPage(state, const EditProfileScreen()),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
    errorBuilder: (_, state) => _ErrorScreen(error: state.error.toString()),
  );
}

CustomTransitionPage<void> _buildPage(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 300),
    transitionsBuilder: (_, animation, __, child) {
      return FadeTransition(
        opacity: CurvedAnimation(parent: animation, curve: Curves.easeInOut),
        child: child,
      );
    },
  );
}

class _SplashRedirect extends StatelessWidget {
  const _SplashRedirect();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Color(0xFF0D1117),
      body: Center(
        child: CircularProgressIndicator(color: Color(0xFF00E676)),
      ),
    );
  }
}

class _ErrorScreen extends StatelessWidget {
  final String error;
  const _ErrorScreen({required this.error});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D1117),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Color(0xFFFF5252), size: 64),
            const SizedBox(height: 16),
            const Text('Page not found', style: TextStyle(color: Colors.white, fontSize: 18)),
            const SizedBox(height: 8),
            Text(error, style: const TextStyle(color: Color(0xFF8B949E), fontSize: 12)),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => context.go(AppRoutes.home),
              child: const Text('Go Home'),
            ),
          ],
        ),
      ),
    );
  }
}
