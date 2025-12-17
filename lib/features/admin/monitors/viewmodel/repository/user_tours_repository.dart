import '../../../../../core/constants/api_constants.dart';
import '../../../../../core/utils/logger.dart';
import '../../../../../network/api_client.dart';
import '../../../../../features/tour/model/tour_session_model.dart';
import '../../../../../features/recording/model/record_model.dart';
import '../../../../admin/tours/viewmodel/bloc/admin_tour_state.dart';
import '../bloc/user_tours_state.dart';

class UserToursRepository {
  Future<UserToursData> getUserTours(String userId) async {
    try {
      AppLogger.info('Fetching tours for user: $userId');

      final response = await ApiClient.get(
        ApiConstants.adminUserTours(userId),
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        final data = response.data['data'];
        final userData = data['user'] as Map<String, dynamic>;
        final toursList = data['tours'] as List<dynamic>? ?? [];

        final tours = toursList.map((json) {
          final tourJson = Map<String, dynamic>.from(json);
          final tour = TourSessionModel.fromJson(tourJson);

          // Extract records if available
          final recordsList = tourJson['records'] as List<dynamic>? ?? [];
          final records = recordsList
              .map((r) => RecordModel.fromJson(Map<String, dynamic>.from(r)))
              .toList();

          return AdminTour(
            tour: tour,
            guideName: userData['name'],
            guideEmail: userData['email'],
            records: records,
          );
        }).toList();

        AppLogger.info('Fetched ${tours.length} tours for user');

        return UserToursData(
          userId: userId,
          userName: userData['name'] ?? '',
          userEmail: userData['email'] ?? '',
          userRole: userData['role'] ?? '',
          tours: tours,
        );
      } else {
        final message = response.data['message'] ?? 'Failed to fetch user tours';
        AppLogger.warn('Failed to fetch user tours: $message');
        throw Exception(message);
      }
    } catch (e) {
      AppLogger.error('Error fetching user tours', e);
      String errorMessage = ApiClient.getErrorMessage(e);
      throw Exception(errorMessage);
    }
  }
}

