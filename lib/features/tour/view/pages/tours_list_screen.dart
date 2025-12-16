import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/loading_indicator.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_message.dart';
import '../../../recording/viewmodel/repository/recording_repository.dart';
import '../../model/tour_session_model.dart';
import '../../viewmodel/repository/tour_repository.dart';

class ToursListScreen extends StatefulWidget {
  const ToursListScreen({super.key});

  @override
  State<ToursListScreen> createState() => _ToursListScreenState();
}

class _ToursListScreenState extends State<ToursListScreen> {
  final TourRepository _tourRepository = locator<TourRepository>();
  final RecordingRepository _recordingRepository =
      locator<RecordingRepository>();

  List<_TourWithRecordCount> _tours = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadTours();
  }

  Future<void> _loadTours() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final tours = await _tourRepository.getAllTours();
      final toursWithCount = <_TourWithRecordCount>[];

      for (var tour in tours) {
        final records = await _recordingRepository.getRecordsBySessionId(
          tour.sessionId,
        );
        int totalChunks = 0;
        for (var record in records) {
          totalChunks += record.chunks.length;
        }
        toursWithCount.add(
          _TourWithRecordCount(
            tour: tour,
            recordCount: records.length,
            chunkCount: totalChunks,
          ),
        );
      }

      // Sort by start time, newest first
      toursWithCount.sort(
        (a, b) => b.tour.startTime.compareTo(a.tour.startTime),
      );

      setState(() {
        _tours = toursWithCount;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('All Tours'),
        centerTitle: true,
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadTours),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const LoadingIndicator(message: 'Loading tours...');
    }

    if (_error != null) {
      return ErrorMessage(message: _error!, onRetry: _loadTours);
    }

    if (_tours.isEmpty) {
      return EmptyState(
        message: 'No tours yet',
        icon: Icons.tour_outlined,
        actionLabel: 'Go Home',
        onAction: () => context.go('/home'),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadTours,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _tours.length,
        itemBuilder: (context, index) {
          final item = _tours[index];
          return _TourCard(
            tour: item.tour,
            recordCount: item.recordCount,
            chunkCount: item.chunkCount,
            onTap: () => context.push('/tour/${item.tour.sessionId}'),
          );
        },
      ),
    );
  }
}

class _TourWithRecordCount {
  final TourSessionModel tour;
  final int recordCount;
  final int chunkCount;

  _TourWithRecordCount({
    required this.tour,
    required this.recordCount,
    required this.chunkCount,
  });
}

class _TourCard extends StatelessWidget {
  final TourSessionModel tour;
  final int recordCount;
  final int chunkCount;
  final VoidCallback onTap;

  const _TourCard({
    required this.tour,
    required this.recordCount,
    required this.chunkCount,
    required this.onTap,
  });

  String _formatDate(DateTime date) {
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year} at ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  String _formatDuration(DateTime start, DateTime? end) {
    final endTime = end ?? DateTime.now();
    final duration = endTime.difference(start);

    if (duration.inHours > 0) {
      return '${duration.inHours}h ${duration.inMinutes.remainder(60)}m';
    }
    return '${duration.inMinutes}m';
  }

  @override
  Widget build(BuildContext context) {
    final isActive = tour.status == 'active';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: isActive
            ? BorderSide(color: Colors.green.shade300, width: 2)
            : BorderSide.none,
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header row
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: isActive
                          ? Colors.green.withOpacity(0.1)
                          : AppTheme.lightBlue,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.tour_rounded,
                      color: isActive ? Colors.green : AppTheme.primaryBlue,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tour.name,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.darkBlue,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _formatDate(tour.startTime),
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Status badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: isActive
                          ? Colors.green.withOpacity(0.15)
                          : AppTheme.mediumBlue.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (isActive) ...[
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: Colors.green,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                        ],
                        Text(
                          isActive ? 'Active' : 'Ended',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: isActive
                                ? Colors.green[700]
                                : AppTheme.darkBlue,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Stats row
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.lightBlue.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    _StatItem(
                      icon: Icons.mic_rounded,
                      label: 'Records',
                      value: recordCount.toString(),
                    ),
                    Container(
                      width: 1,
                      height: 30,
                      color: AppTheme.mediumBlue.withOpacity(0.5),
                      margin: const EdgeInsets.symmetric(horizontal: 16),
                    ),
                    _StatItem(
                      icon: Icons.audio_file_rounded,
                      label: 'Chunks',
                      value: chunkCount.toString(),
                    ),
                    Container(
                      width: 1,
                      height: 30,
                      color: AppTheme.mediumBlue.withOpacity(0.5),
                      margin: const EdgeInsets.symmetric(horizontal: 16),
                    ),
                    _StatItem(
                      icon: Icons.timer_rounded,
                      label: 'Duration',
                      value: _formatDuration(tour.startTime, tour.endTime),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              // View details hint
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    'View details',
                    style: TextStyle(
                      color: AppTheme.primaryBlue,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 14,
                    color: AppTheme.primaryBlue,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _StatItem({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 16, color: AppTheme.primaryBlue),
              const SizedBox(width: 4),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.darkBlue,
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(label, style: TextStyle(fontSize: 11, color: Colors.grey[600])),
        ],
      ),
    );
  }
}
