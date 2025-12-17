import 'package:flutter_bloc/flutter_bloc.dart';
import 'monitor_state.dart';
import '../repository/monitor_repository.dart';

class MonitorCubit extends Cubit<MonitorState> {
  final MonitorRepository _repository;

  MonitorCubit({required MonitorRepository repository})
      : _repository = repository,
        super(const MonitorInitial());

  Future<void> loadMonitors() async {
    emit(const MonitorLoading());
    try {
      final result = await _repository.getAllMonitorsAndGuides();
      emit(MonitorLoaded(result['monitors']!, result['guides']!));
    } catch (e) {
      emit(MonitorError(e.toString()));
    }
  }

  void refresh() {
    loadMonitors();
  }
}

