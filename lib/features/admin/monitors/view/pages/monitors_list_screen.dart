import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../../core/widgets/loading_indicator.dart';
import '../../../../../core/widgets/empty_state.dart';
import '../../../../../core/widgets/error_message.dart';
import '../components/monitor_card.dart';
import '../../viewmodel/bloc/monitor_cubit.dart';
import '../../viewmodel/bloc/monitor_state.dart';

class MonitorsListScreen extends StatelessWidget {
  const MonitorsListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Load monitors when screen is first built
    final cubit = context.read<MonitorCubit>();
    if (cubit.state is MonitorInitial) {
      cubit.loadMonitors();
    }

    return Scaffold(
      body: BlocBuilder<MonitorCubit, MonitorState>(
        builder: (context, state) {
            if (state is MonitorLoading) {
              return const LoadingIndicator(message: 'Loading monitors and guides...');
            }

            if (state is MonitorError) {
              return ErrorMessage(
                message: state.message,
                onRetry: () => context.read<MonitorCubit>().loadMonitors(),
              );
            }

            if (state is MonitorLoaded) {
              final allUsers = [...state.monitors, ...state.guides];
              
              if (allUsers.isEmpty) {
                return EmptyState(
                  message: 'No monitors or guides found',
                  icon: Icons.person_outline,
                  actionLabel: 'Refresh',
                  onAction: () => context.read<MonitorCubit>().loadMonitors(),
                );
              }

              return RefreshIndicator(
                onRefresh: () async {
                  context.read<MonitorCubit>().loadMonitors();
                },
                child: ListView.builder(
                  padding: const EdgeInsets.all(16.0),
                  itemCount: allUsers.length,
                  itemBuilder: (context, index) {
                    final user = allUsers[index];
                    return MonitorCard(
                      monitor: user,
                      onTap: () {
                        context.go('/admin/users/${user.id}/tours?name=${Uri.encodeComponent(user.name)}');
                      },
                    );
                  },
                ),
              );
            }

            return const SizedBox.shrink();
          },
        ),
    );
  }
}

