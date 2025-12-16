import 'package:equatable/equatable.dart';
import '../../model/record_model.dart';

abstract class RecordingState extends Equatable {
  const RecordingState();

  @override
  List<Object?> get props => [];
}

class RecordingInitial extends RecordingState {
  const RecordingInitial();
}

class RecordingInProgress extends RecordingState {
  final RecordModel record;
  final int currentChunkIndex;
  final int elapsedSeconds;

  const RecordingInProgress({
    required this.record,
    required this.currentChunkIndex,
    this.elapsedSeconds = 0,
  });

  @override
  List<Object?> get props => [record, currentChunkIndex, elapsedSeconds];
}

class RecordingPaused extends RecordingState {
  final RecordModel record;
  final int currentChunkIndex;
  final int elapsedSeconds;

  const RecordingPaused({
    required this.record,
    required this.currentChunkIndex,
    required this.elapsedSeconds,
  });

  @override
  List<Object?> get props => [record, currentChunkIndex, elapsedSeconds];
}

class RecordingStopped extends RecordingState {
  final RecordModel? record;

  const RecordingStopped({this.record});

  @override
  List<Object?> get props => [record];
}

class RecordingError extends RecordingState {
  final String message;

  const RecordingError(this.message);

  @override
  List<Object?> get props => [message];
}
