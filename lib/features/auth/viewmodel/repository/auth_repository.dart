import 'dart:convert';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/services/secure_storage_service.dart';
import '../../../../core/utils/logger.dart';
import '../../../../network/api_client.dart';

import '../../model/user_model.dart';

class AuthRepository {
  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      AppLogger.info('Attempting login for: $email');

      var response = await ApiClient.post(
        ApiConstants.login,
        data: {'email': email, 'password': password},
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        var data = response.data['data'];
        String token = data['token'];
        var userJson = data['user'];

        UserModel user = UserModel.fromJson(userJson);

        await SecureStorageService.saveToken(token);

        await SecureStorageService.saveUserData(jsonEncode(user.toJson()));

        AppLogger.info('Login successful for: ${user.email}');

        return {'success': true, 'user': user, 'token': token};
      } else {
        String message = response.data['message'] ?? 'Login failed';
        AppLogger.warn('Login failed: $message');
        return {'success': false, 'message': message};
      }
    } catch (e) {
      AppLogger.error('Login error', e);
      String errorMessage = ApiClient.getErrorMessage(e);
      return {'success': false, 'message': errorMessage};
    }
  }

  Future<Map<String, dynamic>?> checkAuthStatus() async {
    try {
      String? token = await SecureStorageService.getToken();

      if (token == null || token.isEmpty) {
        AppLogger.info('No token found - user not logged in');
        return null;
      }

      String? userDataJson = await SecureStorageService.getUserData();

      if (userDataJson == null || userDataJson.isEmpty) {
        AppLogger.warn('Token found but no user data');
        return null;
      }

      Map<String, dynamic> userJson = jsonDecode(userDataJson);
      UserModel user = UserModel.fromJson(userJson);

      AppLogger.info('User already logged in: ${user.email}');

      return {'user': user, 'token': token};
    } catch (e) {
      AppLogger.error('Error checking auth status', e);
      return null;
    }
  }

  Future<void> logout() async {
    try {
      AppLogger.info('Logging out user');

      await SecureStorageService.clearAll();

      ApiClient.reset();

      AppLogger.info('Logout successful');
    } catch (e) {
      AppLogger.error('Error during logout', e);
    }
  }

  Future<String?> refreshToken() async {
    try {
      AppLogger.info('Refreshing token');

      var response = await ApiClient.post(ApiConstants.refreshToken);

      if (response.statusCode == 200 && response.data['success'] == true) {
        String newToken = response.data['data']['token'];

        await SecureStorageService.saveToken(newToken);

        AppLogger.info('Token refreshed successfully');
        return newToken;
      } else {
        AppLogger.warn('Token refresh failed');
        return null;
      }
    } catch (e) {
      AppLogger.error('Error refreshing token', e);
      return null;
    }
  }

  Future<UserModel?> getCurrentUser() async {
    try {
      String? userDataJson = await SecureStorageService.getUserData();

      if (userDataJson == null || userDataJson.isEmpty) {
        return null;
      }

      Map<String, dynamic> userJson = jsonDecode(userDataJson);
      return UserModel.fromJson(userJson);
    } catch (e) {
      AppLogger.error('Error getting current user', e);
      return null;
    }
  }
}
