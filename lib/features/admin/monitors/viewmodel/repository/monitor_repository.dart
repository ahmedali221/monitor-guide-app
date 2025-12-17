import '../../../../../core/constants/api_constants.dart';
import '../../../../../core/utils/logger.dart';
import '../../../../../network/api_client.dart';
import '../../../../../features/auth/model/user_model.dart';

class MonitorRepository {
  Future<List<UserModel>> getAllMonitors() async {
    try {
      AppLogger.info('Fetching all monitors');

      final response = await ApiClient.get(
        ApiConstants.adminUsers,
        queryParameters: {'role': 'monitor'},
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        final data = response.data['data'];
        final usersList = data['users'] as List<dynamic>? ?? [];

        final monitors = usersList
            .map((json) => UserModel.fromJson(Map<String, dynamic>.from(json)))
            .toList();

        AppLogger.info('Fetched ${monitors.length} monitors');
        return monitors;
      } else {
        final message = response.data['message'] ?? 'Failed to fetch monitors';
        AppLogger.warn('Failed to fetch monitors: $message');
        throw Exception(message);
      }
    } catch (e) {
      AppLogger.error('Error fetching monitors', e);
      String errorMessage = ApiClient.getErrorMessage(e);
      throw Exception(errorMessage);
    }
  }

  Future<List<UserModel>> getAllGuides() async {
    try {
      AppLogger.info('Fetching all guides');

      final response = await ApiClient.get(
        ApiConstants.adminUsers,
        queryParameters: {'role': 'guide'},
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        final data = response.data['data'];
        final usersList = data['users'] as List<dynamic>? ?? [];

        final guides = usersList
            .map((json) => UserModel.fromJson(Map<String, dynamic>.from(json)))
            .toList();

        AppLogger.info('Fetched ${guides.length} guides');
        return guides;
      } else {
        final message = response.data['message'] ?? 'Failed to fetch guides';
        AppLogger.warn('Failed to fetch guides: $message');
        throw Exception(message);
      }
    } catch (e) {
      AppLogger.error('Error fetching guides', e);
      String errorMessage = ApiClient.getErrorMessage(e);
      throw Exception(errorMessage);
    }
  }

  Future<Map<String, List<UserModel>>> getAllMonitorsAndGuides() async {
    try {
      AppLogger.info('Fetching all monitors and guides');

      final monitors = await getAllMonitors();
      final guides = await getAllGuides();

      return {
        'monitors': monitors,
        'guides': guides,
      };
    } catch (e) {
      AppLogger.error('Error fetching monitors and guides', e);
      String errorMessage = ApiClient.getErrorMessage(e);
      throw Exception(errorMessage);
    }
  }
}

