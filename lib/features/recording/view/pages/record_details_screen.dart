import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../viewmodel/repository/recording_repository.dart';
import '../../viewmodel/repository/audio_player_service.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/widgets/loading_indicator.dart';
import '../../../../core/widgets/error_message.dart';
import '../../../../core/theme/app_theme.dart';
import '../../model/record_model.dart';
import '../../model/audio_chunk_model.dart';

class RecordDetailsScreen extends StatefulWidget {
  final String recordId;

  const RecordDetailsScreen({super.key, required this.recordId});

  @override
  State<RecordDetailsScreen> createState() => _RecordDetailsScreenState();
}

class _RecordDetailsScreenState extends State<RecordDetailsScreen> {
  final RecordingRepository _recordingRepository =
      locator<RecordingRepository>();
  final AudioPlayerService _audioPlayer = AudioPlayerService();
  RecordModel? _record;
  bool _isLoading = true;
  String? _error;
  String? _playingChunkId;
  Duration _position = Duration.zero;
  Duration? _duration;

  @override
  void initState() {
    super.initState();
    _loadRecord();
    _setupAudioListeners();
  }

  void _setupAudioListeners() {
    _audioPlayer.positionStream.listen((position) {
      if (mounted) {
        setState(() {
          _position = position;
        });
      }
    });

    _audioPlayer.durationStream.listen((duration) {
      if (mounted) {
        setState(() {
          _duration = duration;
        });
      }
    });
  }

  Future<void> _loadRecord() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final record = await _recordingRepository.getRecordById(widget.recordId);
      setState(() {
        _record = record;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _playChunk(AudioChunkModel chunk) async {
    try {
      // Check if file exists
      final file = File(chunk.filePath);
      if (!await file.exists()) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Audio file not found: ${chunk.filePath}'),
              backgroundColor: Colors.red,
            ),
          );
        }
        return;
      }

      // If same chunk is playing, toggle pause/resume
      if (_playingChunkId == chunk.id) {
        if (_audioPlayer.isPlaying) {
          await _audioPlayer.pause();
        } else {
          await _audioPlayer.resume();
        }
        return;
      }

      // Stop current playback and play new chunk
      await _audioPlayer.stop();
      final success = await _audioPlayer.play(chunk.filePath);

      if (success && mounted) {
        setState(() {
          _playingChunkId = chunk.id;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error playing audio: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _stopPlayback() async {
    await _audioPlayer.stop();
    if (mounted) {
      setState(() {
        _playingChunkId = null;
        _position = Duration.zero;
        _duration = null;
      });
    }
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds.remainder(60);
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'synced':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'failed':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Record Details'),
        centerTitle: true,
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadRecord),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const LoadingIndicator(message: 'Loading record details...');
    }

    if (_error != null) {
      return ErrorMessage(message: _error!, onRetry: _loadRecord);
    }

    if (_record == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            const Text(
              'Record not found',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => context.pop(),
              child: const Text('Go Back'),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        // Record Info Card
        Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.mic, color: AppTheme.primaryBlue, size: 28),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _record!.name,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.darkBlue,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Folder: ${_record!.folderName}',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: _getStatusColor(_record!.status).withOpacity(0.15),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: _getStatusColor(
                          _record!.status,
                        ).withOpacity(0.3),
                        width: 1,
                      ),
                    ),
                    child: Text(
                      _record!.status.toUpperCase(),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: _getStatusColor(_record!.status),
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _buildInfoItem(
                      icon: Icons.access_time,
                      label: 'Start Time',
                      value: _formatDate(_record!.startTime),
                    ),
                  ),
                  if (_record!.endTime != null)
                    Expanded(
                      child: _buildInfoItem(
                        icon: Icons.stop_circle,
                        label: 'End Time',
                        value: _formatDate(_record!.endTime!),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.mediumBlue.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(Icons.queue_music, size: 16, color: AppTheme.darkBlue),
                    const SizedBox(width: 8),
                    Text(
                      'Total Chunks: ${_record!.chunks.length}',
                      style: TextStyle(
                        color: AppTheme.darkBlue,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // Chunks List with embedded audio controllers
        Expanded(
          child: _record!.chunks.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.queue_music,
                        size: 64,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No chunks available',
                        style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _record!.chunks.length,
                  itemBuilder: (context, index) {
                    final chunk = _record!.chunks[index];
                    final isPlaying = _playingChunkId == chunk.id;
                    final isPaused = isPlaying && !_audioPlayer.isPlaying;

                    return _ChunkCard(
                      chunk: chunk,
                      chunkNumber: index + 1,
                      isPlaying: isPlaying,
                      isPaused: isPaused,
                      position: isPlaying ? _position : Duration.zero,
                      duration: isPlaying ? _duration : null,
                      onPlayPause: () => _playChunk(chunk),
                      onStop: _stopPlayback,
                      onSeek: (value) {
                        _audioPlayer.seek(Duration(seconds: value.toInt()));
                      },
                      formatDuration: _formatDuration,
                      formatDate: _formatDate,
                      getStatusColor: _getStatusColor,
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildInfoItem({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.lightBlue.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: AppTheme.darkBlue),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  color: AppTheme.darkBlue,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              color: AppTheme.darkBlue,
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _ChunkCard extends StatelessWidget {
  final AudioChunkModel chunk;
  final int chunkNumber;
  final bool isPlaying;
  final bool isPaused;
  final Duration position;
  final Duration? duration;
  final VoidCallback onPlayPause;
  final VoidCallback onStop;
  final Function(double) onSeek;
  final String Function(Duration) formatDuration;
  final String Function(DateTime) formatDate;
  final Color Function(String) getStatusColor;

  const _ChunkCard({
    required this.chunk,
    required this.chunkNumber,
    required this.isPlaying,
    required this.isPaused,
    required this.position,
    required this.duration,
    required this.onPlayPause,
    required this.onStop,
    required this.onSeek,
    required this.formatDuration,
    required this.formatDate,
    required this.getStatusColor,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: isPlaying ? 4 : 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: isPlaying
            ? BorderSide(color: AppTheme.primaryBlue, width: 2)
            : BorderSide.none,
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isPlaying
                  ? AppTheme.primaryBlue.withOpacity(0.05)
                  : Colors.transparent,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(16),
              ),
            ),
            child: Row(
              children: [
                // Chunk Icon
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    gradient: isPlaying
                        ? LinearGradient(
                            colors: [AppTheme.primaryBlue, AppTheme.darkBlue],
                          )
                        : null,
                    color: isPlaying ? null : AppTheme.lightBlue,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    isPlaying
                        ? (isPaused
                              ? Icons.pause_rounded
                              : Icons.graphic_eq_rounded)
                        : Icons.music_note_rounded,
                    color: isPlaying ? Colors.white : AppTheme.darkBlue,
                    size: 26,
                  ),
                ),
                const SizedBox(width: 14),
                // Chunk Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'Chunk $chunkNumber',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 17,
                              color: isPlaying
                                  ? AppTheme.primaryBlue
                                  : AppTheme.darkBlue,
                            ),
                          ),
                          if (isPlaying) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: isPaused
                                    ? Colors.orange.withOpacity(0.15)
                                    : Colors.green.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                isPaused ? 'PAUSED' : 'PLAYING',
                                style: TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                  color: isPaused
                                      ? Colors.orange
                                      : Colors.green,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        formatDate(chunk.startTime),
                        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
                // Status Badge
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: getStatusColor(chunk.syncStatus).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    chunk.syncStatus.toUpperCase(),
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: getStatusColor(chunk.syncStatus),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Audio Controller
          Container(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Column(
              children: [
                // Progress Bar
                SliderTheme(
                  data: SliderThemeData(
                    trackHeight: 4,
                    thumbShape: RoundSliderThumbShape(
                      enabledThumbRadius: isPlaying ? 8 : 6,
                    ),
                    overlayShape: const RoundSliderOverlayShape(
                      overlayRadius: 16,
                    ),
                    activeTrackColor: isPlaying
                        ? AppTheme.primaryBlue
                        : AppTheme.mediumBlue,
                    inactiveTrackColor: AppTheme.lightBlue,
                    thumbColor: isPlaying
                        ? AppTheme.primaryBlue
                        : AppTheme.mediumBlue,
                    overlayColor: AppTheme.primaryBlue.withOpacity(0.2),
                  ),
                  child: Slider(
                    value: isPlaying && duration != null
                        ? position.inSeconds.toDouble().clamp(
                            0,
                            duration!.inSeconds.toDouble(),
                          )
                        : 0,
                    min: 0,
                    max: isPlaying && duration != null
                        ? duration!.inSeconds.toDouble()
                        : chunk.duration.toDouble(),
                    onChanged: isPlaying ? onSeek : null,
                  ),
                ),

                // Time and Controls Row
                Row(
                  children: [
                    // Current Position
                    Text(
                      isPlaying ? formatDuration(position) : '00:00',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: isPlaying
                            ? AppTheme.primaryBlue
                            : Colors.grey[500],
                      ),
                    ),

                    const Spacer(),

                    // Control Buttons
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Stop Button (only when playing)
                        if (isPlaying)
                          _ControlButton(
                            icon: Icons.stop_rounded,
                            size: 36,
                            iconSize: 20,
                            color: Colors.grey[600]!,
                            backgroundColor: Colors.grey.withOpacity(0.1),
                            onPressed: onStop,
                          ),
                        if (isPlaying) const SizedBox(width: 8),

                        // Play/Pause Button
                        _ControlButton(
                          icon: isPlaying
                              ? (isPaused
                                    ? Icons.play_arrow_rounded
                                    : Icons.pause_rounded)
                              : Icons.play_arrow_rounded,
                          size: 48,
                          iconSize: 28,
                          color: Colors.white,
                          backgroundColor: isPlaying
                              ? AppTheme.primaryBlue
                              : AppTheme.mediumBlue,
                          onPressed: onPlayPause,
                        ),
                      ],
                    ),

                    const Spacer(),

                    // Total Duration
                    Text(
                      isPlaying && duration != null
                          ? formatDuration(duration!)
                          : formatDuration(Duration(seconds: chunk.duration)),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: Colors.grey[500],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ControlButton extends StatelessWidget {
  final IconData icon;
  final double size;
  final double iconSize;
  final Color color;
  final Color backgroundColor;
  final VoidCallback onPressed;

  const _ControlButton({
    required this.icon,
    required this.size,
    required this.iconSize,
    required this.color,
    required this.backgroundColor,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(size / 2),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(size / 2),
        child: Container(
          width: size,
          height: size,
          alignment: Alignment.center,
          child: Icon(icon, size: iconSize, color: color),
        ),
      ),
    );
  }
}
