import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../viewmodel/repository/recording_repository.dart';
import '../../model/record_model.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/widgets/loading_indicator.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_message.dart';
import '../components/record_card.dart';

class RecordsListScreen extends StatefulWidget {
  const RecordsListScreen({super.key});

  @override
  State<RecordsListScreen> createState() => _RecordsListScreenState();
}

class _RecordsListScreenState extends State<RecordsListScreen> {
  final RecordingRepository _recordingRepository = locator<RecordingRepository>();
  List<RecordModel> _records = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadRecords();
  }

  Future<void> _loadRecords() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final records = await _recordingRepository.getAllRecords();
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Records'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadRecords,
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const LoadingIndicator(message: 'Loading records...');
    }

    if (_error != null) {
      return ErrorMessage(
        message: _error!,
        onRetry: _loadRecords,
      );
    }

    if (_records.isEmpty) {
      return EmptyState(
        message: 'No records found',
        icon: Icons.mic_none,
        actionLabel: 'Refresh',
        onAction: _loadRecords,
      );
    }

    return RefreshIndicator(
      onRefresh: _loadRecords,
      child: ListView.builder(
        padding: const EdgeInsets.all(16.0),
        itemCount: _records.length,
        itemBuilder: (context, index) {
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
        },
      ),
    );
  }
}

