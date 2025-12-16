import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../viewmodel/repository/tour_repository.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/widgets/loading_indicator.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_message.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../recording/viewmodel/repository/recording_repository.dart';
import '../../../recording/model/record_model.dart';
import '../../../recording/view/components/record_card.dart';

class TourDetailsScreen extends StatefulWidget {
  final String sessionId;

  const TourDetailsScreen({super.key, required this.sessionId});

  @override
  State<TourDetailsScreen> createState() => _TourDetailsScreenState();
}

class _TourDetailsScreenState extends State<TourDetailsScreen> {
  final RecordingRepository _recordingRepository =
      locator<RecordingRepository>();
  final TourRepository _tourRepository = locator<TourRepository>();
  List<RecordModel> _records = [];
  bool _isLoading = true;
  String? _error;
  Map<String, dynamic>? _tourInfo;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      // Load tour info by session ID
      final tour = await _tourRepository.getTourBySessionId(widget.sessionId);
      if (tour != null) {
        _tourInfo = {
          'sessionId': tour.sessionId,
          'name': tour.name,
          'startTime': tour.startTime,
          'endTime': tour.endTime,
          'status': tour.status,
        };
      }

      // Load records for this tour
      final records = await _recordingRepository.getRecordsBySessionId(
        widget.sessionId,
      );
      setState(() {
        _records = records;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tour Details'),
        centerTitle: true,
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadData),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const LoadingIndicator(message: 'Loading tour details...');
    }

    if (_error != null) {
      return ErrorMessage(message: _error!, onRetry: _loadData);
    }

    return RefreshIndicator(
      onRefresh: _loadData,
      child: CustomScrollView(
        slivers: [
          if (_tourInfo != null) ...[
            SliverToBoxAdapter(
              child: Container(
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
                        Icon(Icons.tour, color: AppTheme.primaryBlue, size: 28),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _tourInfo!['name']?.toString() ??
                                    'Tour Session',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.darkBlue,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Session: ${_tourInfo!['sessionId'].toString().substring(0, 8)}...',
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
                            color: _tourInfo!['status'] == 'active'
                                ? Colors.green.withOpacity(0.15)
                                : Colors.grey.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: _tourInfo!['status'] == 'active'
                                  ? Colors.green.withOpacity(0.3)
                                  : Colors.grey.withOpacity(0.3),
                              width: 1,
                            ),
                          ),
                          child: Text(
                            _tourInfo!['status'].toString().toUpperCase(),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: _tourInfo!['status'] == 'active'
                                  ? Colors.green
                                  : Colors.grey,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppTheme.lightBlue.withOpacity(0.5),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.access_time,
                            size: 16,
                            color: AppTheme.darkBlue,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Started: ${_formatDate(_tourInfo!['startTime'] as DateTime)}',
                            style: TextStyle(
                              color: AppTheme.darkBlue,
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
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
                          Icon(
                            Icons.library_music,
                            size: 16,
                            color: AppTheme.darkBlue,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Total Records: ${_records.length}',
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
            ),
          ],
          if (_records.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyState(
                message: 'No records found for this tour',
                icon: Icons.mic_none,
                actionLabel: 'Refresh',
                onAction: _loadData,
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate((context, index) {
                  final record = _records[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12.0),
                    child: RecordCard(
                      record: record,
                      onTap: () {
                        context.push('/record/${record.id}');
                      },
                    ),
                  );
                }, childCount: _records.length),
              ),
            ),
        ],
      ),
    );
  }
}
