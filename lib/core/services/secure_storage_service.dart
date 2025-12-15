// Secure storage for sensitive data like tokens
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../constants/app_constants.dart';
import '../utils/logger.dart';

class SecureStorageService {
  static const FlutterSecureStorage _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
    ),
  );
  
  // Save the auth token
  static Future<void> saveToken(String token) async {
    try {
      await _storage.write(key: AppConstants.tokenKey, value: token);
      AppLogger.info('Token saved');
    } catch (e) {
      AppLogger.error('Error saving token', e);
      rethrow;
    }
  }
  
  // Get the auth token
  static Future<String?> getToken() async {
    try {
      return await _storage.read(key: AppConstants.tokenKey);
    } catch (e) {
      AppLogger.error('Error getting token', e);
      return null;
    }
  }
  
  // Delete the auth token
  static Future<void> deleteToken() async {
    try {
      await _storage.delete(key: AppConstants.tokenKey);
      AppLogger.info('Token deleted');
    } catch (e) {
      AppLogger.error('Error deleting token', e);
    }
  }
  
  // Check if user is logged in (has a token)
  static Future<bool> hasToken() async {
    String? token = await getToken();
    return token != null && token.isNotEmpty;
  }
  
  // Save user data as JSON string
  static Future<void> saveUserData(String userData) async {
    try {
      await _storage.write(key: AppConstants.userKey, value: userData);
    } catch (e) {
      AppLogger.error('Error saving user data', e);
    }
  }
  
  // Get user data
  static Future<String?> getUserData() async {
    try {
      return await _storage.read(key: AppConstants.userKey);
    } catch (e) {
      AppLogger.error('Error getting user data', e);
      return null;
    }
  }
  
  // Clear all secure storage
  static Future<void> clearAll() async {
    try {
      await _storage.deleteAll();
      AppLogger.info('Secure storage cleared');
    } catch (e) {
      AppLogger.error('Error clearing secure storage', e);
    }
  }
}
