import '../../../../../core/constants/api_constants.dart';
import '../../../../../core/utils/logger.dart';
import '../../../../../network/api_client.dart';
import '../../../../../features/tour/model/tour_session_model.dart';
import '../../../../../features/recording/model/record_model.dart';
import '../bloc/admin_tour_state.dart';

class AdminTourRepository {
  Future<List<AdminTour>> getAllTours() async {
    try {
      AppLogger.info('Fetching all tours (admin)');

      final response = await ApiClient.get(ApiConstants.adminTours);

      if (response.statusCode == 200 && response.data['success'] == true) {
        final data = response.data['data'];
        final toursList = data['tours'] as List<dynamic>? ?? [];

        final tours = toursList.map((json) {
          final tourJson = Map<String, dynamic>.from(json);
          final tour = TourSessionModel.fromJson(tourJson);
          
          // Extract guide info if available
          final guideInfo = tourJson['userId'];
          String? guideName;
          String? guideEmail;
          
          if (guideInfo is Map) {
            guideName = guideInfo['name'];
            guideEmail = guideInfo['email'];
          } else if (guideInfo is String) {
            // If it's just an ID, we might not have the name/email
            guideName = null;
            guideEmail = null;
          }

          // Extract records if available
          final recordsList = tourJson['records'] as List<dynamic>? ?? [];
          final records = recordsList
              .map((recordJson) => RecordModel.fromJson(
                  Map<String, dynamic>.from(recordJson)))
              .toList();

          return AdminTour(
            tour: tour,
            guideName: guideName,
            guideEmail: guideEmail,
            records: records,
          );
        }).toList();

        AppLogger.info('Fetched ${tours.length} tours');
        return tours;
      } else {
        final message = response.data['message'] ?? 'Failed to fetch tours';
        AppLogger.warn('Failed to fetch tours: $message');
        throw Exception(message);
      }
    } catch (e) {
      AppLogger.error('Error fetching tours', e);
      String errorMessage = ApiClient.getErrorMessage(e);
      throw Exception(errorMessage);
    }
  }
}

