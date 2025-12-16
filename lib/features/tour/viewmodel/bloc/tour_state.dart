import 'package:equatable/equatable.dart';
import '../../model/tour_session_model.dart';

abstract class TourState extends Equatable {
  const TourState();

  @override
  List<Object?> get props => [];
}

class TourInitial extends TourState {
  const TourInitial();
}

class TourLoading extends TourState {
  const TourLoading();
}

class TourActive extends TourState {
  final TourSessionModel tour;

  const TourActive({required this.tour});

  @override
  List<Object?> get props => [tour];
}

class TourInactive extends TourState {
  const TourInactive();
}

class TourError extends TourState {
  final String message;

  const TourError(this.message);

  @override
  List<Object?> get props => [message];
}
