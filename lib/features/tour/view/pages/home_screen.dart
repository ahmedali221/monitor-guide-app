import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../viewmodel/bloc/tour_cubit.dart';
import '../../viewmodel/bloc/tour_state.dart';
import '../../../recording/viewmodel/bloc/recording_cubit.dart';
import '../../../recording/viewmodel/bloc/recording_state.dart';
import '../../../sync/viewmodel/bloc/sync_cubit.dart';
import '../components/tour_name_dialog.dart';
import '../components/no_active_tour_view.dart';
import '../components/active_tour_view.dart';
import '../components/app_drawer.dart';
import '../../../../core/widgets/loading_indicator.dart';
import '../../../../core/widgets/error_message.dart';
import '../../../../core/theme/app_theme.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<TourCubit, TourState>(
          listener: (context, state) {
            if (state is TourActive) {
              final recordingCubit = context.read<RecordingCubit>();
              if (!recordingCubit.isRecording) {
                final folderName =
                    'record_${DateTime.now().millisecondsSinceEpoch}';
                recordingCubit.startRecording(
                  name: state.tour.name,
                  folderName: folderName,
                  sessionId: state.tour.sessionId,
                );
              }
            } else if (state is TourInactive) {
              final recordingCubit = context.read<RecordingCubit>();
              if (recordingCubit.isRecording) {
                recordingCubit.stopRecording();
              }
            }
          },
        ),
        BlocListener<RecordingCubit, RecordingState>(
          listener: (context, state) {
            if (state is RecordingStopped && state.record != null) {
              context.read<SyncCubit>().startSync();
            }
          },
        ),
      ],
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Monitor Guide'),
          centerTitle: true,
          elevation: 0,
          leading: Builder(
            builder: (context) => IconButton(
              icon: const Icon(Icons.menu),
              onPressed: () => Scaffold.of(context).openDrawer(),
            ),
          ),
        ),
        drawer: const AppDrawer(),
        body: BlocBuilder<TourCubit, TourState>(
          builder: (context, state) {
            if (state is TourLoading) {
              return const LoadingIndicator(message: 'Loading tour...');
            }

            if (state is TourActive) {
              return ActiveTourView(
                tour: state.tour,
                onEndTour: () {
                  context.read<TourCubit>().endTour(state.tour.sessionId);
                },
              );
            }

            if (state is TourError) {
              return ErrorMessage(
                message: state.message,
                onRetry: () {
                  context.read<TourCubit>().checkActiveTour();
                },
              );
            }

            // TourInactive or TourInitial
            return NoActiveTourView(
              onStartTour: () async {
                final name = await TourNameDialog.show(context);
                if (name != null && context.mounted) {
                  context.read<TourCubit>().startTour(name: name);
                }
              },
            );
          },
        ),
      ),
    );
  }
}
