  import 'package:flutter_bloc/flutter_bloc.dart';
import '../repository/tour_repository.dart';
import 'tour_state.dart';

class TourCubit extends Cubit<TourState> {
  final TourRepository _tourRepository;

  TourCubit({required TourRepository tourRepository})
    : _tourRepository = tourRepository,
      super(const TourInitial()) {
    checkActiveTour();
  }

  Future<void> startTour({String? name}) async {
    emit(const TourLoading());

    try {
      final tour = await _tourRepository.startTour(name: name);
      if (isClosed) return;
      if (tour != null) {
        emit(TourActive(tour: tour));
      } else {
        emit(const TourError('Failed to start tour'));
      }
    } catch (e) {
      if (isClosed) return;
      emit(TourError('Error: ${e.toString()}'));
    }
  }

  Future<void> endTour(String sessionId) async {
    emit(const TourLoading());

    try {
      final success = await _tourRepository.endTour(sessionId);
      if (isClosed) return;
      if (success) {
        emit(const TourInactive());
      } else {
        emit(const TourError('Failed to end tour'));
      }
    } catch (e) {
      if (isClosed) return;
      emit(TourError('Error: ${e.toString()}'));
    }
  }

  Future<void> checkActiveTour() async {
    emit(const TourLoading());

    try {
      final tour = await _tourRepository.getActiveTour();
      if (isClosed) return;
      if (tour != null && tour.status == 'active') {
        emit(TourActive(tour: tour));
      } else {
        emit(const TourInactive());
      }
    } catch (e) {
      if (isClosed) return;
      emit(const TourInactive());
    }
  }
}
