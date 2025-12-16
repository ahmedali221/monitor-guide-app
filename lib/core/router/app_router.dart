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
import '../di/service_locator.dart';

class AppRouter {
  static GoRouter get router => _router;

  static final GoRouter _router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) {
          return BlocBuilder<AuthCubit, AuthState>(
            builder: (context, authState) {
              if (authState is AuthAuthenticated) {
                // Provide scoped Cubits for HomeScreen
                return MultiBlocProvider(
                  providers: [
                    BlocProvider<TourCubit>(
                      create: (_) => locator<TourCubit>(),
                    ),
                    BlocProvider<RecordingCubit>(
                      create: (_) => locator<RecordingCubit>(),
                    ),
                  ],
                  child: const HomeScreen(),
                );
              }
              return const LoginScreen();
            },
          );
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
          return null;
        },
      ),
    ],
  );
}
