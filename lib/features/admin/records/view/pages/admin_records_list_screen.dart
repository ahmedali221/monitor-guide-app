import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../../core/widgets/loading_indicator.dart';
import '../../../../../core/widgets/empty_state.dart';
import '../../../../../core/widgets/error_message.dart';
import '../components/admin_record_card.dart';
import '../../viewmodel/bloc/admin_record_cubit.dart';
import '../../viewmodel/bloc/admin_record_state.dart';

class AdminRecordsListScreen extends StatelessWidget {
  const AdminRecordsListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Load records when screen is first built
    final cubit = context.read<AdminRecordCubit>();
    if (cubit.state is AdminRecordInitial) {
      cubit.loadRecords();
    }

    return Scaffold(
      body: BlocBuilder<AdminRecordCubit, AdminRecordState>(
        builder: (context, state) {
            if (state is AdminRecordLoading) {
              return const LoadingIndicator(message: 'Loading records...');
            }

            if (state is AdminRecordError) {
              return ErrorMessage(
                message: state.message,
                onRetry: () => context.read<AdminRecordCubit>().loadRecords(),
              );
            }

            if (state is AdminRecordLoaded) {
              if (state.records.isEmpty) {
                return EmptyState(
                  message: 'No records found',
                  icon: Icons.mic_none,
                  actionLabel: 'Refresh',
                  onAction: () => context.read<AdminRecordCubit>().loadRecords(),
                );
              }

              return RefreshIndicator(
                onRefresh: () async {
                  context.read<AdminRecordCubit>().loadRecords();
                },
                child: ListView.builder(
                  padding: const EdgeInsets.all(16.0),
                  itemCount: state.records.length,
                  itemBuilder: (context, index) {
                    final adminRecord = state.records[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12.0),
                      child: AdminRecordCard(
                        adminRecord: adminRecord,
                        onTap: () {
                          context.push('/record/${adminRecord.record.id}');
                        },
                      ),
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

