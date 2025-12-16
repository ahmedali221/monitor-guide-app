import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../repository/recording_repository.dart';
import 'recording_state.dart';

class RecordingCubit extends Cubit<RecordingState> {
  final RecordingRepository _recordingRepository;
  Timer? _updateTimer;

  RecordingCubit({required RecordingRepository recordingRepository})
    : _recordingRepository = recordingRepository,
      super(const RecordingInitial());

  bool get isRecording => _recordingRepository.isRecording;

  Future<void> startRecording({
    required String name,
    required String folderName,
    required String sessionId,
  }) async {
    try {
      bool hasPermission = await _recordingRepository.hasPermission();
      if (isClosed) return;
      if (!hasPermission) {
        hasPermission = await _recordingRepository.requestPermission();
        if (isClosed) return;
        if (!hasPermission) {
          emit(const RecordingError('Microphone permission denied'));
          return;
        }
      }

      final record = await _recordingRepository.startRecording(
        name: name,
        folderName: folderName,
        sessionId: sessionId,
      );
      if (isClosed) return;

      emit(RecordingInProgress(record: record, currentChunkIndex: 0));

      _updateTimer = Timer.periodic(
        const Duration(seconds: 1),
        (_) => _updateState(),
      );
    } catch (e) {
      if (isClosed) return;
      emit(RecordingError('Error: ${e.toString()}'));
    }
  }

  void _updateState() {
    if (isClosed) return;
    if (!_recordingRepository.isRecording) return;

    final record = _recordingRepository.currentRecord;
    final chunkIndex = _recordingRepository.currentChunkIndex;

    if (record != null) {
      final elapsedSeconds = DateTime.now()
          .difference(record.startTime)
          .inSeconds;
      emit(
        RecordingInProgress(
          record: record,
          currentChunkIndex: chunkIndex,
          elapsedSeconds: elapsedSeconds,
        ),
      );
    }
  }

  Future<void> stopRecording() async {
    try {
      _updateTimer?.cancel();
      _updateTimer = null;

      final record = await _recordingRepository.stopRecording();
      if (isClosed) return;
      emit(RecordingStopped(record: record));
    } catch (e) {
      if (isClosed) return;
      emit(RecordingError('Error stopping: ${e.toString()}'));
    }
  }

  Future<bool> hasPermission() async {
    return await _recordingRepository.hasPermission();
  }

  @override
  Future<void> close() {
    _updateTimer?.cancel();
    return super.close();
  }
}
