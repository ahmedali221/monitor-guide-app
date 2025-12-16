import 'dart:io';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/utils/logger.dart';
import '../../../../network/api_client.dart';
import '../../../recording/model/record_model.dart';
import '../../../recording/viewmodel/repository/recording_repository.dart';

class SyncRepository {
  final RecordingRepository _recordingRepository;

  SyncRepository({required RecordingRepository recordingRepository})
      : _recordingRepository = recordingRepository;

  Future<bool> syncRecord(RecordModel record) async {
    try {
      AppLogger.info('Syncing record: ${record.name}');

      final recordData = {
        'name': record.name,
        'folderName': record.folderName,
        'sessionId': record.sessionId,
      };

      var response = await ApiClient.post(
        ApiConstants.createRecord,
        data: recordData,
      );

      if (response.statusCode != 201 || response.data['success'] != true) {
        AppLogger.warn('Failed to create record on server');
        return false;
      }

      final serverRecordId = response.data['data']['record']['_id'];

      bool allChunksSynced = true;
      for (var chunk in record.chunks) {
        if (chunk.syncStatus == 'pending') {
          final success = await _syncChunk(serverRecordId, record.folderName, chunk);
          if (success) {
            await _recordingRepository.updateChunkStatus(
              record.id,
              chunk.chunkIndex,
              'synced',
            );
          } else {
            allChunksSynced = false;
          }
        }
      }

      if (allChunksSynced) {
        await ApiClient.patch(
          ApiConstants.updateRecordStatus(serverRecordId),
          data: {'status': 'completed'},
        );
      }

      AppLogger.info('Record synced successfully: ${record.name}');
      return allChunksSynced;
    } catch (e) {
      AppLogger.error('Error syncing record', e);
      return false;
    }
  }

  Future<bool> _syncChunk(String recordId, String folderName, chunk) async {
    try {
      final file = File(chunk.filePath);
      if (!await file.exists()) {
        AppLogger.warn('Chunk file not found: ${chunk.filePath}');
        return false;
      }

      final fileName = '${chunk.chunkIndex}.m4a';

      await ApiClient.uploadFile(
        ApiConstants.uploadChunk,
        filePath: chunk.filePath,
        fileName: fileName,
        fields: {
          'recordId': recordId,
          'folderName': folderName,
          'chunkIndex': chunk.chunkIndex.toString(),
          'startTime': chunk.startTime.toIso8601String(),
          'endTime': chunk.endTime.toIso8601String(),
        },
      );

      AppLogger.info('Chunk synced: index=${chunk.chunkIndex}');
      return true;
    } catch (e) {
      AppLogger.error('Error syncing chunk', e);
      return false;
    }
  }

  Future<void> syncAllPendingRecords() async {
    try {
      final pendingRecords = await _recordingRepository.getPendingRecords();

      for (var record in pendingRecords) {
        await syncRecord(record);
        await Future.delayed(const Duration(seconds: 1));
      }
    } catch (e) {
      AppLogger.error('Error syncing all pending records', e);
    }
  }
}
