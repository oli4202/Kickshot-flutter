import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/admin/presentation/admin_dashboard_screen.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/register_screen.dart';
import '../../features/auth/presentation/splash_screen.dart';
import '../../features/booking/presentation/turf_detail_screen.dart';
import '../../features/explore/presentation/explore_screen.dart';
import '../../features/map/presentation/map_screen.dart';
import '../../features/matchmaking/presentation/matchmaking_screen.dart';
import '../../features/my_bookings/presentation/booking_ticket_screen.dart';
import '../../features/my_bookings/presentation/my_bookings_screen.dart';
import '../../features/shell/app_shell.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey =
    GlobalKey<NavigatorState>(debugLabel: 'root');

final appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/splash',
  routes: [
    // Auth & Launch Routes
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/splash',
      name: 'splash',
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/login',
      name: 'login',
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/register',
      name: 'register',
      builder: (context, state) => const RegisterScreen(),
    ),

    // Main App Shell with Bottom Tabs
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return AppShell(navigationShell: navigationShell);
      },
      branches: [
        // Tab 1: Explore
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/explore',
              name: 'explore',
              pageBuilder: (context, state) => const NoTransitionPage(
                child: ExploreScreen(),
              ),
            ),
          ],
        ),
        // Tab 2: Map
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/map',
              name: 'map',
              pageBuilder: (context, state) => const NoTransitionPage(
                child: MapScreen(),
              ),
            ),
          ],
        ),
        // Tab 3: Matchmaking
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/matchmaking',
              name: 'matchmaking',
              pageBuilder: (context, state) => const NoTransitionPage(
                child: MatchmakingScreen(),
              ),
            ),
          ],
        ),
        // Tab 4: My Bookings
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/my-bookings',
              name: 'my-bookings',
              pageBuilder: (context, state) => const NoTransitionPage(
                child: MyBookingsScreen(),
              ),
            ),
          ],
        ),
      ],
    ),

    // Top-Level Routes (Pushed on root navigator)
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/turf/:id',
      name: 'turf-detail',
      builder: (context, state) {
        final turfId = state.pathParameters['id'] ?? '';
        return TurfDetailScreen(turfId: turfId);
      },
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/ticket/:bookingId',
      name: 'booking-ticket',
      builder: (context, state) {
        final bookingId = state.pathParameters['bookingId'] ?? '';
        return BookingTicketScreen(bookingId: bookingId);
      },
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/admin',
      name: 'admin-dashboard',
      builder: (context, state) => const AdminDashboardScreen(),
    ),
  ],
);

