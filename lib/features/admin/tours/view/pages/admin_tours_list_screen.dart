import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../../core/widgets/loading_indicator.dart';
import '../../../../../core/widgets/empty_state.dart';
import '../../../../../core/widgets/error_message.dart';
import '../components/admin_tour_card.dart';
import '../../viewmodel/bloc/admin_tour_cubit.dart';
import '../../viewmodel/bloc/admin_tour_state.dart';

class AdminToursListScreen extends StatelessWidget {
  const AdminToursListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Load tours when screen is first built
    final cubit = context.read<AdminTourCubit>();
    if (cubit.state is AdminTourInitial) {
      cubit.loadTours();
    }

    return BlocBuilder<AdminTourCubit, AdminTourState>(
      builder: (context, state) {
        if (state is AdminTourLoading) {
          return const LoadingIndicator(message: 'Loading tours...');
        }

        if (state is AdminTourError) {
          return ErrorMessage(
            message: state.message,
            onRetry: () => context.read<AdminTourCubit>().loadTours(),
          );
        }

        if (state is AdminTourLoaded) {
          if (state.tours.isEmpty) {
            return EmptyState(
              message: 'No tours found',
              icon: Icons.tour_outlined,
              actionLabel: 'Refresh',
              onAction: () => context.read<AdminTourCubit>().loadTours(),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              context.read<AdminTourCubit>().loadTours();
            },
            child: ListView.builder(
              padding: const EdgeInsets.all(16.0),
              itemCount: state.tours.length,
              itemBuilder: (context, index) {
                final adminTour = state.tours[index];
                return AdminTourCard(
                  adminTour: adminTour,
                  onTap: () {
                    context.push('/tour/${adminTour.tour.sessionId}');
                  },
                );
              },
            ),
          );
        }

        return const SizedBox.shrink();
      },
    );
  }
}

