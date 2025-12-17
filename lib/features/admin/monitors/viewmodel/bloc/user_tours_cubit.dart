import 'package:flutter_bloc/flutter_bloc.dart';
import 'user_tours_state.dart';
import '../repository/user_tours_repository.dart';

class UserToursCubit extends Cubit<UserToursState> {
  final UserToursRepository _repository;

  UserToursCubit({required UserToursRepository repository})
      : _repository = repository,
        super(const UserToursInitial());

  Future<void> loadUserTours(String userId) async {
    emit(const UserToursLoading());
    try {
      final data = await _repository.getUserTours(userId);
      emit(UserToursLoaded(data));
    } catch (e) {
      emit(UserToursError(e.toString()));
    }
  }

  void refresh(String userId) {
    loadUserTours(userId);
  }
}

