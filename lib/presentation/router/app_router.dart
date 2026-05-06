import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../screens/dashboard_screen.dart';
import '../screens/event_setup_screen.dart';
import '../screens/logs_search_screen.dart';
import '../screens/manual_checkin_screen.dart';
import '../screens/qr_checkin_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/splash_screen.dart';
import '../widgets/scaffold_with_nav_bar.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');
final _shellNavigatorDashboardKey =
    GlobalKey<NavigatorState>(debugLabel: 'dashboard');
final _shellNavigatorQrKey = GlobalKey<NavigatorState>(debugLabel: 'qr');
final _shellNavigatorManualKey =
    GlobalKey<NavigatorState>(debugLabel: 'manual');
final _shellNavigatorLogsKey = GlobalKey<NavigatorState>(debugLabel: 'logs');
final _shellNavigatorSettingsKey =
    GlobalKey<NavigatorState>(debugLabel: 'settings');

final goRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/splash',
    routes: <RouteBase>[
      // Splash (no nav bar)
      GoRoute(
        path: '/splash',
        name: 'splash',
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) => CustomTransitionPage<void>(
          key: state.pageKey,
          child: const SplashScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) =>
              FadeTransition(opacity: animation, child: child),
        ),
      ),
      // Event setup (no nav bar — entry point when no event)
      GoRoute(
        path: '/setup',
        name: 'setup',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const EventSetupScreen(),
      ),
      // Main shell with bottom nav bar
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            ScaffoldWithNavBar(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            navigatorKey: _shellNavigatorDashboardKey,
            routes: [
              GoRoute(
                path: '/dashboard',
                name: 'dashboard',
                builder: (context, state) => const DashboardScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _shellNavigatorQrKey,
            routes: [
              GoRoute(
                path: '/qr',
                name: 'qr',
                builder: (context, state) => const QrCheckInScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _shellNavigatorManualKey,
            routes: [
              GoRoute(
                path: '/manual',
                name: 'manual',
                builder: (context, state) => const ManualCheckInScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _shellNavigatorLogsKey,
            routes: [
              GoRoute(
                path: '/logs',
                name: 'logs',
                builder: (context, state) => const LogsSearchScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _shellNavigatorSettingsKey,
            routes: [
              GoRoute(
                path: '/settings',
                name: 'settings',
                builder: (context, state) => const SettingsScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});
