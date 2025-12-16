import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../viewmodel/bloc/sync_cubit.dart';
import '../../../../core/widgets/retry_button.dart' as core;

class RetrySyncButton extends StatelessWidget {
  const RetrySyncButton({super.key});

  @override
  Widget build(BuildContext context) {
    return core.RetryButton(
      onRetry: () {
        context.read<SyncCubit>().retryFailedSyncs();
      },
      label: 'Retry Failed Syncs',
    );
  }
}

