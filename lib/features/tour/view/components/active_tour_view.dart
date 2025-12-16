import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../model/tour_session_model.dart';
import '../../../recording/view/components/recording_indicator.dart';
import '../../../recording/viewmodel/bloc/recording_cubit.dart';
import '../../../recording/viewmodel/bloc/recording_state.dart';
import 'tour_status_card.dart';
import 'end_tour_button.dart';

class ActiveTourView extends StatelessWidget {
  final TourSessionModel tour;
  final VoidCallback onEndTour;

  const ActiveTourView({
    super.key,
    required this.tour,
    required this.onEndTour,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Tour Status Card
          TourStatusCard(tour: tour),
          const SizedBox(height: 20),

          // Quick Actions
          Row(
            children: [
              Expanded(
                child: _QuickActionCard(
                  icon: Icons.list_alt,
                  label: 'View Records',
                  color: AppTheme.primaryBlue,
                  onTap: () => context.push('/tour/${tour.sessionId}'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _QuickActionCard(
                  icon: Icons.sync,
                  label: 'Sync Status',
                  color: Colors.green,
                  onTap: () => context.push('/sync'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Recording Status Section
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.mic, color: AppTheme.primaryBlue, size: 20),
                    const SizedBox(width: 8),
                    const Text(
                      'Recording Status',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.darkBlue,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const RecordingIndicator(),
                const SizedBox(height: 16),
                // Recording Control Buttons
                _RecordingControls(tour: tour),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // End Tour Button
          EndTourButton(onPressed: onEndTour, isLoading: false),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionCard({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.withOpacity(0.2)),
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(height: 8),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[700],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecordingControls extends StatelessWidget {
  final TourSessionModel tour;

  const _RecordingControls({required this.tour});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RecordingCubit, RecordingState>(
      builder: (context, state) {
        final isRecording = state is RecordingInProgress;

        return Row(
          children: [
            // Stop Recording Button (only when recording)
            if (isRecording)
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    context.read<RecordingCubit>().stopRecording();
                  },
                  icon: const Icon(Icons.stop_rounded, size: 20),
                  label: const Text('Stop Recording'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red.shade400,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),

            // New Record Button (only when not recording)
            if (!isRecording)
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    final folderName =
                        'record_${DateTime.now().millisecondsSinceEpoch}';
                    context.read<RecordingCubit>().startRecording(
                      name: tour.name,
                      folderName: folderName,
                      sessionId: tour.sessionId,
                    );
                  },
                  icon: const Icon(Icons.add_rounded, size: 20),
                  label: const Text('New Record'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryBlue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
