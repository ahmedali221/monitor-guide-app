import 'package:equatable/equatable.dart';
import '../../../../../features/tour/model/tour_session_model.dart';
import '../../../../../features/recording/model/record_model.dart';

class AdminTour {
  final TourSessionModel tour;
  final String? guideName;
  final String? guideEmail;
  final List<RecordModel> records;

  AdminTour({
    required this.tour,
    this.guideName,
    this.guideEmail,
    this.records = const [],
  });
}

abstract class AdminTourState extends Equatable {
  const AdminTourState();

  @override
  List<Object?> get props => [];
}

class AdminTourInitial extends AdminTourState {
  const AdminTourInitial();
}

class AdminTourLoading extends AdminTourState {
  const AdminTourLoading();
}

class AdminTourLoaded extends AdminTourState {
  final List<AdminTour> tours;

  const AdminTourLoaded(this.tours);

  @override
  List<Object?> get props => [tours];
}

class AdminTourError extends AdminTourState {
  final String message;

  const AdminTourError(this.message);

  @override
  List<Object?> get props => [message];
}

