import 'dart:async';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/services/storage_service.dart';
import '../../../../core/utils/logger.dart';
import '../../model/record_model.dart';
import '../../model/audio_chunk_model.dart';
import 'audio_recorder_service.dart';

class RecordingRepository {
  final AudioRecorderService _recorderService;
  
  Timer? _chunkTimer;
  RecordModel? _currentRecord;
  int _currentChunkIndex = 0;
  DateTime? _chunkStartTime;
  String? _currentFilePath;
  bool _isRecording = false;
  bool _isPaused = false;
  int _pausedElapsedSeconds = 0;
  DateTime? _pauseStartTime;

  RecordingRepository({required AudioRecorderService recorderService})
      : _recorderService = recorderService;

  bool get isRecording => _isRecording;
  bool get isPaused => _isPaused;
  RecordModel? get currentRecord => _currentRecord;
  int get currentChunkIndex => _currentChunkIndex;
  int get pausedElapsedSeconds => _pausedElapsedSeconds;

  Future<bool> hasPermission() async {
    return await _recorderService.hasPermission();
  }

  Future<bool> requestPermission() async {
    return await _recorderService.requestPermission();
  }

  Future<String> _getRecordFolderPath(String sessionId, String folderName) async {
    final directory = await getApplicationDocumentsDirectory();
    return '${directory.path}/audio/$sessionId/$folderName';
  }

  String _generateChunkFileName(int chunkIndex) {
    return '$chunkIndex.m4a';
  }

  Future<RecordModel> startRecording({
    required String name,
    required String folderName,
    required String sessionId,
  }) async {
    try {
      if (_isRecording) {
        throw Exception('Already recording');
      }

      bool hasPermission = await _recorderService.hasPermission();
      if (!hasPermission) {
        throw Exception('No microphone permission');
      }

      final record = RecordModel(
        id: const Uuid().v4(),
        name: name,
        folderName: folderName,
        sessionId: sessionId,
        startTime: DateTime.now(),
        status: 'recording',
        chunks: [],
      );

      final recordFolder = await _getRecordFolderPath(sessionId, folderName);
      final dir = Directory(recordFolder);
      if (!await dir.exists()) {
        await dir.create(recursive: true);
      }

      _currentRecord = record;
      _currentChunkIndex = 0;
      _isRecording = true;

      await _saveRecordToStorage(record);
      await _startNewChunk();

      _chunkTimer = Timer.periodic(
        Duration(seconds: AppConstants.chunkDurationSeconds),
        (_) => _onChunkTimerTick(),
      );

      AppLogger.info('Recording started: ${record.name}');
      return record;
    } catch (e) {
      AppLogger.error('Error starting recording', e);
      _isRecording = false;
      rethrow;
    }
  }

  Future<void> _startNewChunk() async {
    if (_currentRecord == null) return;

    final recordFolder = await _getRecordFolderPath(
      _currentRecord!.sessionId,
      _currentRecord!.folderName,
    );
    final fileName = _generateChunkFileName(_currentChunkIndex);
    _currentFilePath = '$recordFolder/$fileName';
    _chunkStartTime = DateTime.now();

    await _recorderService.startRecording(_currentFilePath!);
  }

  Future<void> _onChunkTimerTick() async {
    if (!_isRecording || _currentRecord == null) return;

    await _finalizeCurrentChunk();
    _currentChunkIndex++;
    await _startNewChunk();
  }

  Future<AudioChunkModel?> _finalizeCurrentChunk() async {
    if (_currentFilePath == null || 
        _chunkStartTime == null || 
        _currentRecord == null) return null;

    try {
      final path = await _recorderService.stopRecording();
      if (path == null) return null;

      final endTime = DateTime.now();
      final file = File(path);
      int fileSize = 0;
      if (await file.exists()) {
        fileSize = await file.length();
      }

      final chunk = AudioChunkModel(
        id: const Uuid().v4(),
        recordId: _currentRecord!.id,
        folderName: _currentRecord!.folderName,
        chunkIndex: _currentChunkIndex,
        startTime: _chunkStartTime!,
        endTime: endTime,
        filePath: path,
        syncStatus: 'pending',
        duration: endTime.difference(_chunkStartTime!).inSeconds,
        fileSize: fileSize,
      );

      _currentRecord = _currentRecord!.copyWith(
        chunks: [..._currentRecord!.chunks, chunk],
      );

      await _saveRecordToStorage(_currentRecord!);
      AppLogger.info('Chunk saved: index=${chunk.chunkIndex}, size=$fileSize');
      return chunk;
    } catch (e) {
      AppLogger.error('Error finalizing chunk', e);
      return null;
    }
  }

  Future<void> _saveRecordToStorage(RecordModel record) async {
    await StorageService.save(
      AppConstants.recordsBox,
      record.id,
      record.toJson(),
    );
  }

  Future<RecordModel?> stopRecording() async {
    if (!_isRecording) return null;

    try {
      _chunkTimer?.cancel();
      _chunkTimer = null;

      if (!_isPaused) {
        await _finalizeCurrentChunk();
      }

      if (_currentRecord != null) {
        final updatedRecord = _currentRecord!.copyWith(
          endTime: DateTime.now(),
          status: 'completed',
        );
        await _saveRecordToStorage(updatedRecord);
        _currentRecord = updatedRecord;
      }

      _isRecording = false;
      _isPaused = false;
      _pausedElapsedSeconds = 0;
      _pauseStartTime = null;
      final record = _currentRecord;
      _currentRecord = null;
      _currentChunkIndex = 0;
      _chunkStartTime = null;
      _currentFilePath = null;

      AppLogger.info('Recording stopped');
      return record;
    } catch (e) {
      AppLogger.error('Error stopping recording', e);
      _isRecording = false;
      _isPaused = false;
      return null;
    }
  }

  Future<void> pauseRecording() async {
    if (!_isRecording || _isPaused) return;

    try {
      _chunkTimer?.cancel();
      _chunkTimer = null;
      
      await _finalizeCurrentChunk();
      _currentChunkIndex++;
      
      _isPaused = true;
      _pauseStartTime = DateTime.now();
      
      if (_currentRecord != null) {
        _pausedElapsedSeconds = DateTime.now()
            .difference(_currentRecord!.startTime)
            .inSeconds;
      }
      
      AppLogger.info('Recording paused');
    } catch (e) {
      AppLogger.error('Error pausing recording', e);
    }
  }

  Future<void> resumeRecording() async {
    if (!_isRecording || !_isPaused) return;

    try {
      _isPaused = false;
      _pauseStartTime = null;
      
      await _startNewChunk();
      
      _chunkTimer = Timer.periodic(
        Duration(seconds: AppConstants.chunkDurationSeconds),
        (_) => _onChunkTimerTick(),
      );
      
      AppLogger.info('Recording resumed');
    } catch (e) {
      AppLogger.error('Error resuming recording', e);
    }
  }

  Future<List<RecordModel>> getAllRecords() async {
    try {
      final allData = StorageService.getAll(AppConstants.recordsBox);
      final records = <RecordModel>[];

      for (var data in allData) {
        if (data is Map) {
          final record = RecordModel.fromJson(Map<String, dynamic>.from(data));
          records.add(record);
        }
      }

      records.sort((a, b) => b.startTime.compareTo(a.startTime));
      return records;
    } catch (e) {
      AppLogger.error('Error getting all records', e);
      return [];
    }
  }

  Future<RecordModel?> getRecordById(String recordId) async {
    try {
      final data = StorageService.get(AppConstants.recordsBox, recordId);
      if (data == null) return null;
      return RecordModel.fromJson(Map<String, dynamic>.from(data));
    } catch (e) {
      AppLogger.error('Error getting record by id', e);
      return null;
    }
  }

  Future<List<RecordModel>> getPendingRecords() async {
    try {
      final allRecords = await getAllRecords();
      return allRecords.where((r) => 
        r.chunks.any((c) => c.syncStatus == 'pending')
      ).toList();
    } catch (e) {
      AppLogger.error('Error getting pending records', e);
      return [];
    }
  }

  Future<List<RecordModel>> getRecordsBySessionId(String sessionId) async {
    try {
      final allRecords = await getAllRecords();
      return allRecords.where((r) => r.sessionId == sessionId).toList();
    } catch (e) {
      AppLogger.error('Error getting records by sessionId', e);
      return [];
    }
  }

  Future<void> updateChunkStatus(String recordId, int chunkIndex, String status) async {
    try {
      final record = await getRecordById(recordId);
      if (record == null) return;

      final updatedChunks = record.chunks.map((chunk) {
        if (chunk.chunkIndex == chunkIndex) {
          return chunk.copyWith(syncStatus: status);
        }
        return chunk;
      }).toList();

      final updatedRecord = record.copyWith(chunks: updatedChunks);
      await _saveRecordToStorage(updatedRecord);
    } catch (e) {
      AppLogger.error('Error updating chunk status', e);
    }
  }

  void dispose() {
    _chunkTimer?.cancel();
    _recorderService.dispose();
  }
}
