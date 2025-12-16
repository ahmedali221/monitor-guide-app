import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/di/service_locator.dart';
import 'core/services/storage_service.dart';
import 'core/utils/permissions_helper.dart';
import 'features/auth/viewmodel/bloc/auth_cubit.dart';
import 'features/sync/viewmodel/bloc/sync_cubit.dart';
import 'features/sync/viewmodel/repository/sync_service.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await StorageService.init();
  await setupLocator();

  final syncService = locator<SyncService>();
  await syncService.initialize();

  await PermissionsHelper.requestAllPermissions();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        // Global BLoCs - app-wide state that persists throughout app lifecycle
        BlocProvider<AuthCubit>(
          create: (_) => locator<AuthCubit>()..checkAuthStatus(),
        ),
        BlocProvider<SyncCubit>(create: (_) => locator<SyncCubit>()),
      ],
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        title: 'Monitor Guide App',
        theme: AppTheme.light,
        routerConfig: AppRouter.router,
      ),
    );
  }
}
