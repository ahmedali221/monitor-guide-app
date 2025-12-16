import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../viewmodel/bloc/sync_cubit.dart';
import '../../viewmodel/bloc/sync_state.dart';
import '../../model/sync_status_model.dart';

class SyncProgressCard extends StatelessWidget {
  const SyncProgressCard({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SyncCubit, SyncState>(
      builder: (context, state) {
        SyncStatusModel status = SyncStatusModel.empty();

        if (state is SyncInProgress) {
          status = state.status;
        } else if (state is SyncStatusUpdated) {
          status = state.status;
        } else if (state is SyncCompleted) {
          status = state.status;
        }

        final totalRecords = status.pendingRecords +
            status.syncingRecords +
            status.syncedRecords +
            status.failedRecords;

        final syncedRecords = status.syncedRecords;
        final progress = totalRecords > 0 ? syncedRecords / totalRecords : 0.0;

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Sync Progress',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '${syncedRecords}/$totalRecords',
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                LinearProgressIndicator(
                  value: progress,
                  backgroundColor: Colors.grey[200],
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
                ),
                const SizedBox(height: 8),
                Text(
                  '${(progress * 100).toStringAsFixed(0)}% complete',
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

