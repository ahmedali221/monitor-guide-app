import 'dart:async';
import 'package:workmanager/workmanager.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/connectivity_helper.dart';
import '../../../../core/utils/logger.dart';
import '../../../recording/viewmodel/repository/recording_repository.dart';
import '../../../recording/model/record_model.dart';
import '../../../tour/viewmodel/repository/tour_repository.dart';
import 'sync_repository.dart';

class SyncService {
  final SyncRepository _syncRepository;
  final TourRepository _tourRepository;
  final RecordingRepository _recordingRepository;
  Timer? _syncTimer;
  Timer? _connectivityCheckTimer;
  bool _isSyncing = false;
  bool _wasOffline = false;

  SyncService({
    required SyncRepository syncRepository,
    required RecordingRepository recordingRepository,
    TourRepository? tourRepository,
  }) : _syncRepository = syncRepository,
       _recordingRepository = recordingRepository,
       _tourRepository = tourRepository ?? TourRepository();

  Future<void> initialize() async {
    await Workmanager().initialize(callbackDispatcher, isInDebugMode: true);

    // Initialize connectivity helper
    ConnectivityHelper.initialize(
      checkIntervalSeconds: AppConstants.connectivityCheckIntervalSeconds,
    );

    _startPeriodicSync();
    _listenToConnectivity();
    _startConnectivityCheck();

    // Check initial connectivity
    final isOnline = await ConnectivityHelper.hasConnection();
    _wasOffline = !isOnline;

    AppLogger.info(
      'SyncService initialized. Online: $isOnline, wasOffline: $_wasOffline',
    );

    // If we start online, check for any pending records to sync
    if (isOnline) {
      _checkAndSyncPendingRecords();
    }
  }

  void _startPeriodicSync() {
    _syncTimer?.cancel();
    _syncTimer = Timer.periodic(
      Duration(minutes: AppConstants.syncIntervalMinutes),
      (_) => _performSync(),
    );
  }

  // Additional connectivity check timer that triggers sync on restoration
  void _startConnectivityCheck() {
    _connectivityCheckTimer?.cancel();
    _connectivityCheckTimer = Timer.periodic(
      Duration(seconds: AppConstants.connectivityCheckIntervalSeconds),
      (_) => _onConnectivityCheck(),
    );
  }

  // Called every connectivity check interval
  Future<void> _onConnectivityCheck() async {
    final isOnline = await ConnectivityHelper.hasConnection();

    // Detect offline to online transition
    if (isOnline && _wasOffline) {
      AppLogger.info(
        '🔄 Internet restored (periodic check)! Checking for unsynced records...',
      );
      await _checkAndSyncPendingRecords();
    }

    _wasOffline = !isOnline;
  }

  void _listenToConnectivity() {
    ConnectivityHelper.onConnectivityChanged.listen((isConnected) {
      AppLogger.info(
        '📡 Connectivity event: ${isConnected ? "Online" : "Offline"} (wasOffline: $_wasOffline)',
      );

      if (isConnected && _wasOffline && !_isSyncing) {
        AppLogger.info(
          '🔄 Internet restored (stream event)! Starting sync of pending data...',
        );
        _performFullSync();
      }

      _wasOffline = !isConnected;
    });
  }

  // Check for pending records and sync them
  Future<void> _checkAndSyncPendingRecords() async {
    if (_isSyncing) {
      AppLogger.info('Already syncing, skipping...');
      return;
    }

    try {
      // Check for pending tour actions
      final hasPendingTours = await _tourRepository.hasPendingActions();

      // Check for pending records
      final pendingRecords = await _recordingRepository.getPendingRecords();
      final hasPendingRecords = pendingRecords.isNotEmpty;

      if (hasPendingTours || hasPendingRecords) {
        AppLogger.info(
          '📋 Found pending data - Tours: $hasPendingTours, Records: ${pendingRecords.length}',
        );
        await _performFullSync();
      } else {
        AppLogger.info('✅ No pending data to sync');
      }
    } catch (e) {
      AppLogger.error('Error checking pending records', e);
    }
  }

  // Full sync: tours first, then records
  Future<void> _performFullSync() async {
    if (_isSyncing) return;

    final hasConnection = await ConnectivityHelper.hasConnection();
    if (!hasConnection) {
      AppLogger.info('No connection, skipping full sync');
      return;
    }

    _isSyncing = true;
    try {
      // Step 1: Sync pending tour actions first
      AppLogger.info('Syncing pending tour actions...');
      await _tourRepository.syncPendingTourActions();

      // Step 2: Sync pending records
      AppLogger.info('Syncing pending records...');
      await _syncRepository.syncAllPendingRecords();

      AppLogger.info('Full sync completed');
    } catch (e) {
      AppLogger.error('Error in full sync', e);
    } finally {
      _isSyncing = false;
    }
  }

  Future<void> _performSync() async {
    if (_isSyncing) return;

    final hasConnection = await ConnectivityHelper.hasConnection();
    if (!hasConnection) {
      AppLogger.info('No connection, skipping sync');
      return;
    }

    _isSyncing = true;
    try {
      // Sync tour actions first
      await _tourRepository.syncPendingTourActions();
      // Then sync records
      await _syncRepository.syncAllPendingRecords();
    } catch (e) {
      AppLogger.error('Error in periodic sync', e);
    } finally {
      _isSyncing = false;
    }
  }

  // Manually trigger a sync
  Future<void> syncNow() async {
    await _performFullSync();
  }

  // Check if currently syncing
  bool get isSyncing => _isSyncing;

  // Check if online
  bool get isOnline => ConnectivityHelper.isOnline;

  Future<bool> syncWithRetry(RecordModel record, {int maxRetries = 5}) async {
    int attempt = 0;
    int delay = AppConstants.initialRetryDelayMs;

    while (attempt < maxRetries) {
      try {
        final hasConnection = await ConnectivityHelper.hasConnection();
        if (!hasConnection) {
          AppLogger.info('No connection, cannot sync record');
          return false;
        }

        final success = await _syncRepository.syncRecord(record);
        if (success) {
          return true;
        }

        attempt++;
        if (attempt < maxRetries) {
          delay = (delay * 2).clamp(
            AppConstants.initialRetryDelayMs,
            AppConstants.maxRetryDelayMs,
          );
          await Future.delayed(Duration(milliseconds: delay));
        }
      } catch (e) {
        AppLogger.error('Sync attempt $attempt failed', e);
        attempt++;
        if (attempt < maxRetries) {
          delay = (delay * 2).clamp(
            AppConstants.initialRetryDelayMs,
            AppConstants.maxRetryDelayMs,
          );
          await Future.delayed(Duration(milliseconds: delay));
        }
      }
    }

    return false;
  }

  void dispose() {
    _syncTimer?.cancel();
    _connectivityCheckTimer?.cancel();
    ConnectivityHelper.dispose();
  }
}

@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    AppLogger.info('Background sync task executed');
    return Future.value(true);
  });
}
