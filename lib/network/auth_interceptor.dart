// Dio interceptor for adding auth token to requests
import 'package:dio/dio.dart';
import '../core/services/secure_storage_service.dart';
import '../core/utils/logger.dart';

class AuthInterceptor extends Interceptor {
  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // Skip auth header for login and register endpoints
    if (options.path.contains('/auth/login') ||
        options.path.contains('/auth/register')) {
      return handler.next(options);
    }
    
    // Get the token from secure storage
    String? token = await SecureStorageService.getToken();
    
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
      AppLogger.debug('Added auth token to request');
    }
    
    return handler.next(options);
  }
  
  @override
  void onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    // Handle 401 Unauthorized
    if (err.response?.statusCode == 401) {
      AppLogger.warn('Received 401 - Token might be expired');
      
      // Clear the token
      await SecureStorageService.deleteToken();
      
      // You could try to refresh the token here
      // For now, we just let the error propagate
      // The UI should redirect to login when it sees this
    }
    
    return handler.next(err);
  }
  
  @override
  void onResponse(
    Response response,
    ResponseInterceptorHandler handler,
  ) {
    // You could check for new tokens in response headers here
    return handler.next(response);
  }
}
