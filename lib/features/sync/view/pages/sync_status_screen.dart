import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../viewmodel/bloc/sync_cubit.dart';
import '../../viewmodel/bloc/sync_state.dart';
import '../components/sync_indicator.dart';
import '../components/sync_progress_card.dart';
import '../components/retry_button.dart';
import '../../../../core/widgets/loading_indicator.dart';
import '../../../../core/widgets/error_message.dart';

class SyncStatusScreen extends StatelessWidget {
  const SyncStatusScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sync Status'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              context.read<SyncCubit>().startSync();
            },
          ),
        ],
      ),
      body: BlocBuilder<SyncCubit, SyncState>(
        builder: (context, state) {
          if (state is SyncInitial) {
            return const Center(
              child: LoadingIndicator(message: 'Loading sync status...'),
            );
          }

          if (state is SyncError) {
            return ErrorMessage(
              message: state.message,
              onRetry: () {
                context.read<SyncCubit>().startSync();
              },
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SyncProgressCard(),
                const SizedBox(height: 16),
                const SyncIndicator(),
                const SizedBox(height: 24),
                const RetrySyncButton(),
              ],
            ),
          );
        },
      ),
    );
  }
}

