import 'package:get_it/get_it.dart';
import '../../features/auth/viewmodel/bloc/auth_cubit.dart';
import '../../features/auth/viewmodel/repository/auth_repository.dart';
import '../../features/recording/viewmodel/bloc/recording_cubit.dart';
import '../../features/recording/viewmodel/repository/audio_recorder_service.dart';
import '../../features/recording/viewmodel/repository/recording_repository.dart';
import '../../features/tour/viewmodel/bloc/tour_cubit.dart';
import '../../features/tour/viewmodel/repository/tour_repository.dart';
import '../../features/sync/viewmodel/bloc/sync_cubit.dart';
import '../../features/sync/viewmodel/repository/sync_repository.dart';
import '../../features/sync/viewmodel/repository/sync_service.dart';

final locator = GetIt.instance;

Future<void> setupLocator() async {
  // Global repositories
  locator.registerLazySingleton<AuthRepository>(() => AuthRepository());

  // Global Cubits (app-wide state that persists throughout app lifecycle)
  locator.registerLazySingleton<AuthCubit>(
    () => AuthCubit(authRepository: locator<AuthRepository>()),
  );

  // Feature repositories
  locator.registerLazySingleton<AudioRecorderService>(
    () => AudioRecorderService(),
  );
  locator.registerLazySingleton<RecordingRepository>(
    () => RecordingRepository(recorderService: locator<AudioRecorderService>()),
  );
  locator.registerLazySingleton<TourRepository>(() => TourRepository());

  // Scoped Cubits (feature-specific state, created/disposed per route)
  locator.registerFactory<RecordingCubit>(
    () => RecordingCubit(recordingRepository: locator<RecordingRepository>()),
  );
  locator.registerFactory<TourCubit>(
    () => TourCubit(tourRepository: locator<TourRepository>()),
  );

  // Sync services and repository
  locator.registerLazySingleton<SyncRepository>(
    () => SyncRepository(recordingRepository: locator<RecordingRepository>()),
  );
  locator.registerLazySingleton<SyncService>(
    () => SyncService(
      syncRepository: locator<SyncRepository>(),
      recordingRepository: locator<RecordingRepository>(),
      tourRepository: locator<TourRepository>(),
    ),
  );
  locator.registerLazySingleton<SyncCubit>(
    () => SyncCubit(
      syncRepository: locator<SyncRepository>(),
      syncService: locator<SyncService>(),
      recordingRepository: locator<RecordingRepository>(),
    ),
  );
}
