import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

// Imports of screens (will be created in subsequent steps)
import '../../features/main/presentation/pages/main_shell_screen.dart';
import '../../features/home/presentation/pages/home_screen.dart';
import '../../features/profile/presentation/pages/user_detail_screen.dart';
import '../../features/feed/presentation/pages/timeline_screen.dart';
import '../../features/date_now/presentation/pages/date_now_screen.dart';
import '../../features/admirers/presentation/pages/admirers_screen.dart';
import '../../features/messages/presentation/pages/messages_screen.dart';
import '../../features/chat/presentation/pages/chat_screen.dart';
import '../../features/notifications/presentation/pages/notifications_screen.dart';
import '../../features/compliments/presentation/pages/compliment_ideas_screen.dart';
import '../../features/events/presentation/pages/events_screen.dart';
import '../../features/home/data/models/user_model.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');
final GlobalKey<NavigatorState> _shellNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'shell');

class AppRouter {
  AppRouter._();

  static final GoRouter router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/home',
    debugLogDiagnostics: true,
    routes: [
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) {
          return MainShellScreen(child: child);
        },
        routes: [
          GoRoute(
            path: '/home',
            builder: (context, state) => const HomeScreen(),
          ),
          GoRoute(
            path: '/date-now',
            builder: (context, state) => const DateNowScreen(),
          ),
          GoRoute(
            path: '/admirers',
            builder: (context, state) => const AdmirersScreen(),
          ),
          GoRoute(
            path: '/messages',
            builder: (context, state) => const MessagesScreen(),
          ),
          GoRoute(
            path: '/events',
            builder: (context, state) => const EventsScreen(),
          ),
        ],
      ),
      // Full-screen pages pushing on top of bottom nav
      GoRoute(
        path: '/details',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final user = state.extra as UserModel;
          return UserDetailScreen(user: user);
        },
      ),
      GoRoute(
        path: '/chat',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>;
          final user = extra['user'] as UserModel;
          final initialCompliment = extra['initialCompliment'] as String?;
          return ChatScreen(user: user, initialCompliment: initialCompliment);
        },
      ),
      GoRoute(
        path: '/notifications',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const NotificationsScreen(),
      ),
      GoRoute(
        path: '/compliment-ideas',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const ComplimentIdeasScreen(),
      ),
      GoRoute(
        path: '/timeline',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const TimelineScreen(),
      ),
    ],
  );
}
