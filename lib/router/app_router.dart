import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/models/auth_state.dart';
import '../features/auth/providers/auth_provider.dart';
import '../features/auth/screens/login_screen.dart';
import '../features/auth/screens/register_screen.dart';
import '../features/bot/screens/bot_screen.dart';
import '../features/contests/screens/contests_screen.dart';
import '../features/home/model/post_model.dart';
import '../features/home/screens/create_post_screen.dart';
import '../features/home/screens/home_screen.dart';
import '../features/home/screens/post_detail_screen.dart';
import '../features/navigation/screens/navigation_shell.dart';
import '../features/profile/screens/connections_screen.dart';
import '../features/profile/screens/edit_profile_screen.dart';
import '../features/profile/screens/profile_screen.dart';
import '../features/projects/screens/deploy_project_screen.dart';
import '../features/projects/screens/project_detail_screen.dart';
import '../features/projects/screens/projects_screen.dart';
import '../features/search/screens/search_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authProvider);
  final isDemoMode = ref.watch(demoModeProvider);

  return GoRouter(
    initialLocation: '/home',
    redirect: (context, state) {
      final isAuth = authState.isAuthenticated || isDemoMode;
      final isLoggingIn = state.uri.path == '/login';
      final isRegistering = state.uri.path == '/register';

      // Still verifying session from storage
      if (!isDemoMode &&
          (authState.status == AuthStatus.initial ||
              authState.status == AuthStatus.loading)) {
        return null;
      }

      if (!isAuth && !isLoggingIn && !isRegistering) {
        return '/login';
      }

      if (isAuth && (isLoggingIn || isRegistering)) {
        return '/home';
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
      ShellRoute(
        builder: (context, state, child) => NavigationShell(child: child),
        routes: [
          GoRoute(
            path: '/home',
            builder: (context, state) => const HomeScreen(),
          ),
          GoRoute(
            path: '/projects',
            builder: (context, state) => const ProjectsScreen(),
          ),
          GoRoute(
            path: '/search',
            builder: (context, state) => const SearchScreen(),
          ),
          GoRoute(
            path: '/bot',
            builder: (context, state) => const BotScreen(),
          ),
          GoRoute(
            path: '/contests',
            builder: (context, state) => const ContestsScreen(),
          ),
          GoRoute(
            path: '/profile',
            builder: (context, state) => const ProfileScreen(),
          ),
        ],
      ),
      GoRoute(
        path: '/create-post',
        builder: (context, state) {
          final focusMedia = state.uri.queryParameters['media'] == '1';
          return CreatePostScreen(focusMedia: focusMedia);
        },
      ),
      GoRoute(
        path: '/edit-post',
        builder: (context, state) {
          final post = state.extra is PostModel ? state.extra as PostModel : null;
          return CreatePostScreen(editPost: post);
        },
      ),
      GoRoute(
        path: '/posts/:id',
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          return PostDetailScreen(postId: id);
        },
      ),
      GoRoute(
        path: '/deploy-project',
        builder: (context, state) => const DeployProjectScreen(),
      ),
      GoRoute(
        path: '/projects/:id',
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          return ProjectDetailScreen(projectId: id);
        },
      ),
      GoRoute(
        path: '/connections',
        builder: (context, state) => const ConnectionsScreen(),
      ),
      GoRoute(
        path: '/profile/:username',
        builder: (context, state) {
          final username = state.pathParameters['username'];
          return Scaffold(
            appBar: AppBar(
              title: Text('@$username'),
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => context.pop(),
              ),
            ),
            body: ProfileScreen(username: username),
          );
        },
      ),
      GoRoute(
        path: '/edit-profile',
        builder: (context, state) => const EditProfileScreen(),
      ),
    ],
  );
});
