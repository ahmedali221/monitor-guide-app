import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/widgets/loading_indicator.dart';
import '../../../../../core/widgets/empty_state.dart';
import '../../../../../core/widgets/error_message.dart';
import '../../../../admin/tours/view/components/admin_tour_card.dart';
import '../../viewmodel/bloc/user_tours_cubit.dart';
import '../../viewmodel/bloc/user_tours_state.dart';

class UserToursListScreen extends StatelessWidget {
  final String userId;
  final String userName;

  const UserToursListScreen({
    super.key,
    required this.userId,
    required this.userName,
  });

  @override
  Widget build(BuildContext context) {
    // Load tours when screen is first built
    final cubit = context.read<UserToursCubit>();
    if (cubit.state is UserToursInitial) {
      cubit.loadUserTours(userId);
    }

    return BlocBuilder<UserToursCubit, UserToursState>(
      builder: (context, state) {
        if (state is UserToursLoading) {
          return const LoadingIndicator(message: 'Loading tours...');
        }

        if (state is UserToursError) {
          return ErrorMessage(
            message: state.message,
            onRetry: () => context.read<UserToursCubit>().loadUserTours(userId),
          );
        }

        if (state is UserToursLoaded) {
          final data = state.data;
          final tours = data.tours;

          if (tours.isEmpty) {
            return EmptyState(
              message: '${data.userName} has no tours yet',
              icon: Icons.tour_outlined,
              actionLabel: 'Refresh',
              onAction: () => context.read<UserToursCubit>().loadUserTours(userId),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              context.read<UserToursCubit>().loadUserTours(userId);
            },
            child: ListView.builder(
              padding: const EdgeInsets.all(16.0),
              itemCount: tours.length,
              itemBuilder: (context, index) {
                final adminTour = tours[index];
                return AdminTourCard(
                  adminTour: adminTour,
                  onTap: () {
                    context.go('/tour/${adminTour.tour.sessionId}');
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

