import 'package:flutter_bloc/flutter_bloc.dart';
import 'admin_tour_state.dart';
import '../repository/admin_tour_repository.dart';

class AdminTourCubit extends Cubit<AdminTourState> {
  final AdminTourRepository _repository;

  AdminTourCubit({required AdminTourRepository repository})
      : _repository = repository,
        super(const AdminTourInitial());

  Future<void> loadTours() async {
    emit(const AdminTourLoading());
    try {
      final tours = await _repository.getAllTours();
      emit(AdminTourLoaded(tours));
    } catch (e) {
      emit(AdminTourError(e.toString()));
    }
  }

  void refresh() {
    loadTours();
  }
}

