import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../features/auth/view/pages/login_screen.dart';
import '../../features/auth/viewmodel/bloc/auth_cubit.dart';
import '../../features/auth/viewmodel/bloc/auth_state.dart';
import '../../features/tour/view/pages/home_screen.dart';
import '../../features/tour/view/pages/tour_details_screen.dart';
import '../../features/tour/view/pages/tours_list_screen.dart';
import '../../features/tour/viewmodel/bloc/tour_cubit.dart';
import '../../features/recording/viewmodel/bloc/recording_cubit.dart';
import '../../features/sync/view/pages/sync_status_screen.dart';
import '../../features/recording/view/pages/records_list_screen.dart';
import '../../features/recording/view/pages/record_details_screen.dart';
import '../../features/admin/view/pages/admin_layout_screen.dart';
import '../../features/admin/view/components/admin_drawer.dart';
import '../../features/admin/tours/view/pages/admin_tours_list_screen.dart';
import '../../features/admin/tours/viewmodel/bloc/admin_tour_cubit.dart';
import '../../features/admin/monitors/view/pages/user_tours_list_screen.dart';
import '../../features/admin/monitors/viewmodel/bloc/user_tours_cubit.dart';
import '../di/service_locator.dart';
import '../utils/route_helper.dart';

class AppRouter {
  static GoRouter get router => _router;

  static final GoRouter _router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) {
          return BlocBuilder<AuthCubit, AuthState>(
            builder: (context, authState) {
              // The redirect will handle routing, so just show login for unauthenticated
              if (authState is! AuthAuthenticated) {
                return const LoginScreen();
              }
              // For authenticated users, redirect will handle routing
              return const SizedBox.shrink();
            },
          );
        },
        redirect: (context, state) {
          final authState = context.read<AuthCubit>().state;
          if (authState is AuthAuthenticated) {
            // Redirect based on role
            return RouteHelper.getRouteForRole(authState.user);
          }
          return null;
        },
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) => MultiBlocProvider(
          providers: [
            BlocProvider<TourCubit>(
              create: (_) => locator<TourCubit>(),
            ),
            BlocProvider<RecordingCubit>(
              create: (_) => locator<RecordingCubit>(),
            ),
          ],
          child: const HomeScreen(),
        ),
        redirect: (context, state) {
          final authState = context.read<AuthCubit>().state;
          if (authState is! AuthAuthenticated) {
            return '/';
          }
          // Redirect admin users to admin layout
          if (authState.user.role == 'admin') {
            return '/admin';
          }
          return null;
        },
      ),
      GoRoute(
        path: '/sync',
        builder: (context, state) => const SyncStatusScreen(),
        redirect: (context, state) {
          final authState = context.read<AuthCubit>().state;
          if (authState is! AuthAuthenticated) {
            return '/';
          }
          // Redirect admin users to admin layout
          if (authState.user.role == 'admin') {
            return '/admin';
          }
          return null;
        },
      ),
      GoRoute(
        path: '/tours',
        builder: (context, state) => const ToursListScreen(),
        redirect: (context, state) {
          final authState = context.read<AuthCubit>().state;
          if (authState is! AuthAuthenticated) {
            return '/';
          }
          // Redirect admin users to admin layout
          if (authState.user.role == 'admin') {
            return '/admin';
          }
          return null;
        },
      ),
      GoRoute(
        path: '/records',
        builder: (context, state) => const RecordsListScreen(),
        redirect: (context, state) {
          final authState = context.read<AuthCubit>().state;
          if (authState is! AuthAuthenticated) {
            return '/';
          }
          // Redirect admin users to admin layout
          if (authState.user.role == 'admin') {
            return '/admin';
          }
          return null;
        },
      ),
      GoRoute(
        path: '/tour/:sessionId',
        builder: (context, state) {
          final sessionId = state.pathParameters['sessionId']!;
          return TourDetailsScreen(sessionId: sessionId);
        },
        redirect: (context, state) {
          final authState = context.read<AuthCubit>().state;
          if (authState is! AuthAuthenticated) {
            return '/';
          }
          // Allow admin to view tour details, but redirect guide routes
          return null;
        },
      ),
      GoRoute(
        path: '/record/:recordId',
        builder: (context, state) {
          final recordId = state.pathParameters['recordId']!;
          return RecordDetailsScreen(recordId: recordId);
        },
        redirect: (context, state) {
          final authState = context.read<AuthCubit>().state;
          if (authState is! AuthAuthenticated) {
            return '/';
          }
          // Allow admin to view record details
          return null;
        },
      ),
      GoRoute(
        path: '/admin',
        builder: (context, state) => const AdminLayoutScreen(),
        redirect: (context, state) {
          final authState = context.read<AuthCubit>().state;
          if (authState is! AuthAuthenticated) {
            return '/';
          }
          // Check if user is admin
          if (authState.user.role != 'admin') {
            return '/home';
          }
          return null;
        },
      ),
      GoRoute(
        path: '/admin/tours',
        builder: (context, state) => MultiBlocProvider(
          providers: [
            BlocProvider<AdminTourCubit>(
              create: (_) => locator<AdminTourCubit>(),
            ),
          ],
          child: Scaffold(
            appBar: AppBar(
              title: const Text('Tours'),
              centerTitle: true,
              actions: [
                IconButton(
                  icon: const Icon(Icons.refresh),
                  onPressed: () {
                    context.read<AdminTourCubit>().loadTours();
                  },
                  tooltip: 'Refresh',
                ),
              ],
            ),
            drawer: const AdminDrawer(),
            body: const AdminToursListScreen(),
          ),
        ),
        redirect: (context, state) {
          final authState = context.read<AuthCubit>().state;
          if (authState is! AuthAuthenticated) {
            return '/';
          }
          // Check if user is admin
          if (authState.user.role != 'admin') {
            return '/home';
          }
          return null;
        },
      ),
      GoRoute(
        path: '/admin/users/:userId/tours',
        builder: (context, state) {
          final userId = state.pathParameters['userId']!;
          // Get user name from query params or use default
          final userName = state.uri.queryParameters['name'] ?? 'User';
          return MultiBlocProvider(
            providers: [
              BlocProvider<UserToursCubit>(
                create: (_) => locator<UserToursCubit>(),
              ),
            ],
            child: Scaffold(
              appBar: AppBar(
                title: Text('$userName\'s Tours'),
                centerTitle: true,
                actions: [
                  IconButton(
                    icon: const Icon(Icons.refresh),
                    onPressed: () {
                      context.read<UserToursCubit>().loadUserTours(userId);
                    },
                    tooltip: 'Refresh',
                  ),
                ],
              ),
              drawer: const AdminDrawer(),
              body: UserToursListScreen(
                userId: userId,
                userName: userName,
              ),
            ),
          );
        },
        redirect: (context, state) {
          final authState = context.read<AuthCubit>().state;
          if (authState is! AuthAuthenticated) {
            return '/';
          }
          // Check if user is admin
          if (authState.user.role != 'admin') {
            return '/home';
          }
          return null;
        },
      ),
    ],
  );
}
