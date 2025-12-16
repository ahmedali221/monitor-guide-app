import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import 'start_tour_button.dart';

class NoActiveTourView extends StatelessWidget {
  final VoidCallback onStartTour;

  const NoActiveTourView({super.key, required this.onStartTour});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Illustration
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: AppTheme.lightBlue.withOpacity(0.3),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.tour, size: 60, color: AppTheme.primaryBlue),
            ),
            const SizedBox(height: 24),

            // Title
            const Text(
              'No Active Tour',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: AppTheme.darkBlue,
              ),
            ),
            const SizedBox(height: 12),

            // Subtitle
            Text(
              'Start a new tour to begin recording\nyour audio guides',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
                height: 1.5,
              ),
            ),
            const SizedBox(height: 40),

            // Start Tour Button
            StartTourButton(onPressed: onStartTour),
            const SizedBox(height: 16),

            // View Tours Button
            OutlinedButton.icon(
              onPressed: () => context.push('/tours'),
              icon: const Icon(Icons.tour_outlined),
              label: const Text('View Past Tours'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 16,
                ),
                side: BorderSide(color: AppTheme.primaryBlue),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
