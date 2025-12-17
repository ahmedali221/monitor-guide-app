import 'package:equatable/equatable.dart';
import '../../../../../features/auth/model/user_model.dart';

abstract class MonitorState extends Equatable {
  const MonitorState();

  @override
  List<Object?> get props => [];
}

class MonitorInitial extends MonitorState {
  const MonitorInitial();
}

class MonitorLoading extends MonitorState {
  const MonitorLoading();
}

class MonitorLoaded extends MonitorState {
  final List<UserModel> monitors;
  final List<UserModel> guides;

  const MonitorLoaded(this.monitors, this.guides);

  @override
  List<Object?> get props => [monitors, guides];
}

class MonitorError extends MonitorState {
  final String message;

  const MonitorError(this.message);

  @override
  List<Object?> get props => [message];
}

