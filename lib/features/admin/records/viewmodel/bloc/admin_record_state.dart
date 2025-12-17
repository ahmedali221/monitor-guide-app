import 'package:equatable/equatable.dart';
import '../../../../../features/recording/model/record_model.dart';

class AdminRecord {
  final RecordModel record;
  final String? tourName;
  final String? guideName;
  final String? guideEmail;

  AdminRecord({
    required this.record,
    this.tourName,
    this.guideName,
    this.guideEmail,
  });
}

abstract class AdminRecordState extends Equatable {
  const AdminRecordState();

  @override
  List<Object?> get props => [];
}

class AdminRecordInitial extends AdminRecordState {
  const AdminRecordInitial();
}

class AdminRecordLoading extends AdminRecordState {
  const AdminRecordLoading();
}

class AdminRecordLoaded extends AdminRecordState {
  final List<AdminRecord> records;

  const AdminRecordLoaded(this.records);

  @override
  List<Object?> get props => [records];
}

class AdminRecordError extends AdminRecordState {
  final String message;

  const AdminRecordError(this.message);

  @override
  List<Object?> get props => [message];
}

