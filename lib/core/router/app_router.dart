import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/auth/presentation/screens/lobby_code_screen.dart';
import '../../features/auth/providers/auth_provider.dart';
import '../../features/lobby/presentation/screens/lobby_list_screen.dart';
import '../../features/lobby/presentation/screens/lobby_detail_screen.dart';
import '../../features/lobby/presentation/screens/create_lobby_screen.dart';
import '../../features/map/presentation/screens/map_screen.dart';
import '../../features/map/presentation/screens/marker_detail_screen.dart';
import '../../features/gamification/presentation/screens/profile_screen.dart';
import '../../features/gamification/presentation/screens/achievements_screen.dart';
import '../../features/gamification/presentation/screens/leaderboard_screen.dart';
import '../../features/social/presentation/screens/friends_screen.dart';
import '../../features/social/presentation/screens/activity_feed_screen.dart';

class AppRoutes {
  AppRoutes._();

  // Auth routes
  static const String login = '/login';
  static const String register = '/register';
  static const String lobbyCode = '/lobby-code';

  // Main routes
  static const String home = '/';
  static const String map = '/map';
  static const String markerDetail = '/marker/:markerId';

  // Lobby routes
  static const String lobbies = '/lobbies';
  static const String lobbyDetail = '/lobby/:lobbyId';
  static const String createLobby = '/lobby/create';

  // Gamification routes
  static const String profile = '/profile';
  static const String achievements = '/achievements';
  static const String leaderboard = '/leaderboard';

  // Social routes
  static const String friends = '/friends';
  static const String activityFeed = '/activity';
}

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: AppRoutes.login,
    debugLogDiagnostics: true,
    redirect: (context, state) {
      final isLoggedIn = authState.valueOrNull != null;
      final isAuthRoute = state.matchedLocation == AppRoutes.login ||
          state.matchedLocation == AppRoutes.register;

      // If not logged in and not on auth route, redirect to login
      if (!isLoggedIn && !isAuthRoute) {
        return AppRoutes.login;
      }

      // If logged in and on auth route, redirect to home or lobby code
      if (isLoggedIn && isAuthRoute) {
        // Check if user needs to enter lobby code
        final user = ref.read(currentUserProvider).valueOrNull;
        if (user != null && (user.lobbies.isEmpty)) {
          return AppRoutes.lobbyCode;
        }
        return AppRoutes.home;
      }

      return null;
    },
    routes: [
      // Auth routes
      GoRoute(
        path: AppRoutes.login,
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.register,
        name: 'register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: AppRoutes.lobbyCode,
        name: 'lobbyCode',
        builder: (context, state) => const LobbyCodeScreen(),
      ),

      // Main shell route with bottom navigation
      ShellRoute(
        builder: (context, state, child) => MainShell(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.home,
            name: 'home',
            builder: (context, state) => const MapScreen(),
          ),
          GoRoute(
            path: AppRoutes.lobbies,
            name: 'lobbies',
            builder: (context, state) => const LobbyListScreen(),
          ),
          GoRoute(
            path: AppRoutes.profile,
            name: 'profile',
            builder: (context, state) => const ProfileScreen(),
          ),
          GoRoute(
            path: AppRoutes.friends,
            name: 'friends',
            builder: (context, state) => const FriendsScreen(),
          ),
        ],
      ),

      // Detail routes (outside shell)
      GoRoute(
        path: AppRoutes.markerDetail,
        name: 'markerDetail',
        builder: (context, state) {
          final markerId = state.pathParameters['markerId']!;
          return MarkerDetailScreen(markerId: markerId);
        },
      ),
      GoRoute(
        path: AppRoutes.lobbyDetail,
        name: 'lobbyDetail',
        builder: (context, state) {
          final lobbyId = state.pathParameters['lobbyId']!;
          return LobbyDetailScreen(lobbyId: lobbyId);
        },
      ),
      GoRoute(
        path: AppRoutes.createLobby,
        name: 'createLobby',
        builder: (context, state) => const CreateLobbyScreen(),
      ),
      GoRoute(
        path: AppRoutes.achievements,
        name: 'achievements',
        builder: (context, state) => const AchievementsScreen(),
      ),
      GoRoute(
        path: AppRoutes.leaderboard,
        name: 'leaderboard',
        builder: (context, state) => const LeaderboardScreen(),
      ),
      GoRoute(
        path: AppRoutes.activityFeed,
        name: 'activityFeed',
        builder: (context, state) => const ActivityFeedScreen(),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red,
            ),
            const SizedBox(height: 16),
            Text(
              'Page not found',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              state.error?.message ?? 'The requested page does not exist.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => context.go(AppRoutes.home),
              child: const Text('Go Home'),
            ),
          ],
        ),
      ),
    ),
  );
});

class MainShell extends StatelessWidget {
  final Widget child;

  const MainShell({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _calculateSelectedIndex(context),
        onDestinationSelected: (index) => _onItemTapped(index, context),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.map_outlined),
            selectedIcon: Icon(Icons.map),
            label: 'Map',
          ),
          NavigationDestination(
            icon: Icon(Icons.groups_outlined),
            selectedIcon: Icon(Icons.groups),
            label: 'Lobbies',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_outlined),
            selectedIcon: Icon(Icons.people),
            label: 'Friends',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outlined),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  int _calculateSelectedIndex(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    if (location.startsWith(AppRoutes.lobbies)) return 1;
    if (location.startsWith(AppRoutes.friends)) return 2;
    if (location.startsWith(AppRoutes.profile)) return 3;
    return 0;
  }

  void _onItemTapped(int index, BuildContext context) {
    switch (index) {
      case 0:
        context.go(AppRoutes.home);
        break;
      case 1:
        context.go(AppRoutes.lobbies);
        break;
      case 2:
        context.go(AppRoutes.friends);
        break;
      case 3:
        context.go(AppRoutes.profile);
        break;
    }
  }
}
