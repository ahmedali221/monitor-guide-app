import 'package:flutter_bloc/flutter_bloc.dart';
import 'admin_record_state.dart';
import '../repository/admin_record_repository.dart';

class AdminRecordCubit extends Cubit<AdminRecordState> {
  final AdminRecordRepository _repository;

  AdminRecordCubit({required AdminRecordRepository repository})
      : _repository = repository,
        super(const AdminRecordInitial());

  Future<void> loadRecords() async {
    emit(const AdminRecordLoading());
    try {
      final records = await _repository.getAllRecords();
      emit(AdminRecordLoaded(records));
    } catch (e) {
      emit(AdminRecordError(e.toString()));
    }
  }

  void refresh() {
    loadRecords();
  }
}

