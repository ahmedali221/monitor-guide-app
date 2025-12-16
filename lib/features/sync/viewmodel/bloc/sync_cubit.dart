import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../repository/sync_repository.dart';
import '../repository/sync_service.dart';
import '../../model/sync_status_model.dart';
import 'sync_state.dart';
import '../../../recording/viewmodel/repository/recording_repository.dart';

class SyncCubit extends Cubit<SyncState> {
  final SyncRepository _syncRepository;
  final SyncService _syncService;
  final RecordingRepository _recordingRepository;
  Timer? _statusTimer;

  SyncCubit({
    required SyncRepository syncRepository,
    required SyncService syncService,
    required RecordingRepository recordingRepository,
  })  : _syncRepository = syncRepository,
        _syncService = syncService,
        _recordingRepository = recordingRepository,
        super(const SyncInitial()) {
    _startStatusUpdates();
  }

  void _startStatusUpdates() {
    _statusTimer = Timer.periodic(
      const Duration(seconds: 2),
      (_) => _updateStatus(),
    );
  }

  Future<void> _updateStatus() async {
    if (isClosed) return;
    try {
      final allRecords = await _recordingRepository.getAllRecords();
      if (isClosed) return;
      
      int pendingRecords = 0;
      int syncingRecords = 0;
      int syncedRecords = 0;
      int failedRecords = 0;
      int totalChunks = 0;
      int syncedChunks = 0;

      for (var record in allRecords) {
        final hasPending = record.chunks.any((c) => c.syncStatus == 'pending');
        final hasSyncing = record.chunks.any((c) => c.syncStatus == 'uploading');
        final allSynced = record.chunks.isNotEmpty &&
            record.chunks.every((c) => c.syncStatus == 'synced');
        final hasFailed = record.chunks.any((c) => c.syncStatus == 'failed');

        if (hasPending) pendingRecords++;
        if (hasSyncing) syncingRecords++;
        if (allSynced) syncedRecords++;
        if (hasFailed) failedRecords++;

        totalChunks += record.chunks.length;
        syncedChunks +=
            record.chunks.where((c) => c.syncStatus == 'synced').length;
      }

      final status = SyncStatusModel(
        pendingRecords: pendingRecords,
        syncingRecords: syncingRecords,
        syncedRecords: syncedRecords,
        failedRecords: failedRecords,
        totalChunks: totalChunks,
        syncedChunks: syncedChunks,
      );

      if (state is SyncInProgress || state is SyncStatusUpdated) {
        emit(SyncStatusUpdated(status: status));
      } else {
        emit(SyncInProgress(status: status));
      }
    } catch (e) {
      if (isClosed) return;
      emit(SyncError('Error updating status: ${e.toString()}'));
    }
  }

  Future<void> startSync() async {
    try {
      emit(SyncInProgress(status: SyncStatusModel.empty()));

      await _syncRepository.syncAllPendingRecords();
      if (isClosed) return;

      await _updateStatus();
      if (isClosed) return;
      
      final currentState = state;
      if (currentState is SyncStatusUpdated) {
        emit(SyncCompleted(status: currentState.status));
      }
    } catch (e) {
      if (isClosed) return;
      emit(SyncError('Error syncing: ${e.toString()}'));
    }
  }

  Future<void> retryFailedSyncs() async {
    try {
      emit(SyncInProgress(status: SyncStatusModel.empty()));

      final allRecords = await _recordingRepository.getAllRecords();
      if (isClosed) return;
      
      final failedRecords = allRecords.where((record) =>
          record.chunks.any((c) => c.syncStatus == 'failed'));

      for (var record in failedRecords) {
        if (isClosed) return;
        await _syncService.syncWithRetry(record);
      }

      await _updateStatus();
    } catch (e) {
      if (isClosed) return;
      emit(SyncError('Error retrying: ${e.toString()}'));
    }
  }

  @override
  Future<void> close() {
    _statusTimer?.cancel();
    return super.close();
  }
}

