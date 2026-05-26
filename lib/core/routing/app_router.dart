import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/providers/auth_provider.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/register_screen.dart';
import '../../features/auth/screens/verify_email_screen.dart';
import '../../features/home/screens/main_screen.dart';
import '../../features/feed/screens/create_announcement_screen.dart';
import '../../features/collaboration/screens/create_project_screen.dart';
import '../../features/collaboration/screens/chat_screen.dart';
import '../../features/collaboration/screens/project_details_screen.dart';
import '../../features/profile/screens/edit_profile_screen.dart';
import '../../features/academic/screens/academic_screen.dart';
import '../../features/messaging/screens/inbox_screen.dart';
import '../../features/feed/screens/create_post_screen.dart';
import '../../features/feed/screens/discover_screen.dart';
import '../../features/notifications/screens/social_notifications_screen.dart';
import '../../features/startup/screens/startup_hub_screen.dart';
import '../../features/society/screens/society_screen.dart';
import '../../data/models/project_model.dart';

final goRouterProvider = Provider<GoRouter>((ref) {
  final authService = ref.watch(authServiceProvider);

  return GoRouter(
    initialLocation: '/',
    refreshListenable: GoRouterRefreshStream(authService.authStateChanges),
    redirect: (context, state) {
      // Use the synchronous currentUser check for the most immediate result
      final user = authService.currentUser;
      final loggedIn = user != null;
      final verified = user?.emailVerified ?? false;
      
      final matchedLocation = state.matchedLocation;
      final isAuthRoute = matchedLocation == '/login' || matchedLocation == '/register';

      // If not logged in and not on an auth route, go to login
      if (!loggedIn && !isAuthRoute) {
        return '/login';
      }

      // If logged in but not verified, and not on verify-email route
      if (loggedIn && !verified && matchedLocation != '/verify-email') {
        return '/verify-email';
      }

      // If logged in and verified, and on an auth route or verify-email, go to home
      if (loggedIn && verified && (isAuthRoute || matchedLocation == '/verify-email')) {
        return '/';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/verify-email',
        builder: (context, state) => const VerifyEmailScreen(),
      ),
      GoRoute(
        path: '/',
        builder: (context, state) => const MainScreen(),
      ),
      GoRoute(
        path: '/create-announcement',
        builder: (context, state) => const CreateAnnouncementScreen(),
      ),
      GoRoute(
        path: '/create-project',
        builder: (context, state) => const CreateProjectScreen(),
      ),
      GoRoute(
        path: '/project-details',
        builder: (context, state) {
          final project = state.extra as ProjectModel;
          return ProjectDetailsScreen(project: project);
        },
      ),
      GoRoute(
        path: '/chat',
        builder: (context, state) {
          final project = state.extra as ProjectModel;
          return ChatScreen(project: project);
        },
      ),
      GoRoute(
        path: '/edit-profile',
        builder: (context, state) => const EditProfileScreen(),
      ),
      GoRoute(
        path: '/academic',
        builder: (context, state) => const AcademicScreen(),
      ),
      GoRoute(
        path: '/inbox',
        builder: (context, state) => const InboxScreen(),
      ),
      GoRoute(
        path: '/create-post',
        builder: (context, state) => const CreatePostScreen(),
      ),
      GoRoute(
        path: '/notifications',
        builder: (context, state) => const SocialNotificationsScreen(),
      ),
      GoRoute(
        path: '/search',
        builder: (context, state) => const DiscoverScreen(),
      ),
      GoRoute(
        path: '/startups',
        builder: (context, state) => const StartupHubScreen(),
      ),
      GoRoute(
        path: '/societies',
        builder: (context, state) => const SocietyScreen(),
      ),
    ],
  );
});

class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    _subscription = stream.asBroadcastStream().listen(
          (dynamic _) => notifyListeners(),
    );
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
