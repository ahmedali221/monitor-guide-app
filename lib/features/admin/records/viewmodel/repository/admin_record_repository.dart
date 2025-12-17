import '../../../../../core/constants/api_constants.dart';
import '../../../../../core/utils/logger.dart';
import '../../../../../network/api_client.dart';
import '../../../../../features/recording/model/record_model.dart';
import '../bloc/admin_record_state.dart';

class AdminRecordRepository {
  Future<List<AdminRecord>> getAllRecords() async {
    try {
      AppLogger.info('Fetching all records (admin)');

      final response = await ApiClient.get(ApiConstants.adminRecords);

      if (response.statusCode == 200 && response.data['success'] == true) {
        final data = response.data['data'];
        final recordsList = data['records'] as List<dynamic>? ?? [];

        final records = recordsList.map((json) {
          final recordJson = Map<String, dynamic>.from(json);
          final record = RecordModel.fromJson(recordJson);

          // Extract tour info if available
          String? tourName;
          String? guideName;
          String? guideEmail;

          if (recordJson['sessionId'] != null) {
            // Try to get tour info from nested data
            final tourInfo = recordJson['tour'];
            if (tourInfo is Map) {
              tourName = tourInfo['name'];
              final userId = tourInfo['userId'];
              if (userId is Map) {
                guideName = userId['name'];
                guideEmail = userId['email'];
              }
            }
          }

          return AdminRecord(
            record: record,
            tourName: tourName,
            guideName: guideName,
            guideEmail: guideEmail,
          );
        }).toList();

        AppLogger.info('Fetched ${records.length} records');
        return records;
      } else {
        final message = response.data['message'] ?? 'Failed to fetch records';
        AppLogger.warn('Failed to fetch records: $message');
        throw Exception(message);
      }
    } catch (e) {
      AppLogger.error('Error fetching records', e);
      String errorMessage = ApiClient.getErrorMessage(e);
      throw Exception(errorMessage);
    }
  }
}

