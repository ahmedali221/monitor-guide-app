import 'package:equatable/equatable.dart';
import '../../model/sync_status_model.dart';

abstract class SyncState extends Equatable {
  const SyncState();

  @override
  List<Object?> get props => [];
}

class SyncInitial extends SyncState {
  const SyncInitial();
}

class SyncInProgress extends SyncState {
  final SyncStatusModel status;

  const SyncInProgress({required this.status});

  @override
  List<Object?> get props => [status];
}

class SyncCompleted extends SyncState {
  final SyncStatusModel status;

  const SyncCompleted({required this.status});

  @override
  List<Object?> get props => [status];
}

class SyncError extends SyncState {
  final String message;

  const SyncError(this.message);

  @override
  List<Object?> get props => [message];
}

class SyncStatusUpdated extends SyncState {
  final SyncStatusModel status;

  const SyncStatusUpdated({required this.status});

  @override
  List<Object?> get props => [status];
}
