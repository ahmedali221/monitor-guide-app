import 'dart:io';
import 'package:record/record.dart';
import '../../../../core/utils/logger.dart';

class AudioRecorderService {
  final AudioRecorder _recorder = AudioRecorder();
  bool _isRecording = false;

  Future<bool> hasPermission() async {
    try {
      return await _recorder.hasPermission();
    } catch (e) {
      AppLogger.error('Error checking permission', e);
      return false;
    }
  }

  Future<bool> requestPermission() async {
    try {
      return await _recorder.hasPermission();
    } catch (e) {
      AppLogger.error('Error requesting permission', e);
      return false;
    }
  }

  Future<bool> startRecording(String filePath) async {
    try {
      if (_isRecording) {
        await stopRecording();
      }

      final dir = Directory(filePath).parent;
      if (!await dir.exists()) {
        await dir.create(recursive: true);
      }

      await _recorder.start(
        const RecordConfig(
          encoder: AudioEncoder.aacLc,
          bitRate: 128000,
          sampleRate: 44100,
        ),
        path: filePath,
      );

      _isRecording = true;
      AppLogger.info('Started recording: $filePath');
      return true;
    } catch (e) {
      AppLogger.error('Error starting recording', e);
      _isRecording = false;
      return false;
    }
  }

  Future<String?> stopRecording() async {
    try {
      if (!_isRecording) {
        return null;
      }

      final path = await _recorder.stop();
      _isRecording = false;
      AppLogger.info('Stopped recording: $path');
      return path;
    } catch (e) {
      AppLogger.error('Error stopping recording', e);
      _isRecording = false;
      return null;
    }
  }

  bool get isRecording => _isRecording;

  Future<void> dispose() async {
    try {
      if (_isRecording) {
        await stopRecording();
      }
      await _recorder.dispose();
    } catch (e) {
      AppLogger.error('Error disposing recorder', e);
    }
  }
}
