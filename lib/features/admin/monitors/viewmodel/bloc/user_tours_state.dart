import 'package:equatable/equatable.dart';
import '../../../../admin/tours/viewmodel/bloc/admin_tour_state.dart' show AdminTour;

class UserToursData {
  final String userId;
  final String userName;
  final String userEmail;
  final String userRole;
  final List<AdminTour> tours;

  UserToursData({
    required this.userId,
    required this.userName,
    required this.userEmail,
    required this.userRole,
    required this.tours,
  });
}

abstract class UserToursState extends Equatable {
  const UserToursState();

  @override
  List<Object?> get props => [];
}

class UserToursInitial extends UserToursState {
  const UserToursInitial();
}

class UserToursLoading extends UserToursState {
  const UserToursLoading();
}

class UserToursLoaded extends UserToursState {
  final UserToursData data;

  const UserToursLoaded(this.data);

  @override
  List<Object?> get props => [data];
}

class UserToursError extends UserToursState {
  final String message;

  const UserToursError(this.message);

  @override
  List<Object?> get props => [message];
}

