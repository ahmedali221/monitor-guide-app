import 'dart:io';
import 'package:just_audio/just_audio.dart';
import '../../../../core/utils/logger.dart';

class AudioPlayerService {
  AudioPlayer? _player;
  String? _currentFilePath;
  bool _isPlaying = false;
  bool _isPaused = false;

  bool get isPlaying => _isPlaying && !_isPaused;
  bool get isPaused => _isPaused;
  String? get currentFilePath => _currentFilePath;

  Future<bool> play(String filePath) async {
    try {
      // If playing the same file, just resume
      if (_currentFilePath == filePath && _player != null) {
        if (_isPaused) {
          try {
            await _player!.play();
            _isPaused = false;
            _isPlaying = true;
            return true;
          } catch (e) {
            AppLogger.error('Error resuming audio playback', e);
            return false;
          }
        }
        return true;
      }

      // Stop current playback if different file
      await stop();

      // Check if file exists
      final file = File(filePath);
      if (!await file.exists()) {
        AppLogger.error('Audio file not found: $filePath', null);
        return false;
      }

      // Create new player and play
      try {
        _player = AudioPlayer();
        _currentFilePath = filePath;
        await _player!.setFilePath(filePath);
        await _player!.play();
        _isPlaying = true;
        _isPaused = false;

        AppLogger.info('Playing audio: $filePath');
        return true;
      } catch (e) {
        // Handle plugin not initialized error
        if (e.toString().contains('MissingPluginException') || 
            e.toString().contains('No implementation found')) {
          AppLogger.error(
            'Audio plugin not initialized. Please rebuild the app.',
            e,
          );
          // Clean up
          _player = null;
          _currentFilePath = null;
          _isPlaying = false;
          _isPaused = false;
          return false;
        }
        rethrow;
      }
    } catch (e) {
      AppLogger.error('Error playing audio', e);
      _isPlaying = false;
      _isPaused = false;
      return false;
    }
  }

  Future<void> pause() async {
    try {
      if (_player != null && _isPlaying) {
        await _player!.pause();
        _isPaused = true;
        AppLogger.info('Audio paused');
      }
    } catch (e) {
      AppLogger.error('Error pausing audio', e);
    }
  }

  Future<void> resume() async {
    try {
      if (_player != null && _isPaused) {
        await _player!.play();
        _isPaused = false;
        AppLogger.info('Audio resumed');
      }
    } catch (e) {
      AppLogger.error('Error resuming audio', e);
    }
  }

  Future<void> stop() async {
    try {
      if (_player != null) {
        await _player!.stop();
        await _player!.dispose();
        _player = null;
        _currentFilePath = null;
        _isPlaying = false;
        _isPaused = false;
        AppLogger.info('Audio stopped');
      }
    } catch (e) {
      AppLogger.error('Error stopping audio', e);
    }
  }

  Stream<Duration> get positionStream {
    if (_player != null) {
      return _player!.positionStream;
    }
    return Stream.value(Duration.zero);
  }

  Stream<Duration?> get durationStream {
    if (_player != null) {
      return _player!.durationStream;
    }
    return Stream.value(null);
  }

  Future<void> seek(Duration position) async {
    try {
      if (_player != null) {
        await _player!.seek(position);
      }
    } catch (e) {
      AppLogger.error('Error seeking audio', e);
    }
  }

  Future<void> dispose() async {
    try {
      await stop();
    } catch (e) {
      // Ignore errors during dispose, especially plugin errors
      AppLogger.error('Error during audio player dispose', e);
    }
  }
}

