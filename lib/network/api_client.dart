// Dio API client for making HTTP requests
import 'package:dio/dio.dart';
import '../core/constants/api_constants.dart';
import '../core/utils/logger.dart';
import 'auth_interceptor.dart';

class ApiClient {
  static Dio? _dio;

  // Get the Dio instance (singleton)
  static Dio get dio {
    _dio ??= _createDio();
    return _dio!;
  }

  // Create and configure Dio
  static Dio _createDio() {
    var dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: Duration(milliseconds: ApiConstants.connectTimeout),
        receiveTimeout: Duration(milliseconds: ApiConstants.receiveTimeout),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    // Add the auth interceptor
    dio.interceptors.add(AuthInterceptor());

    // Add logging interceptor in debug mode
    dio.interceptors.add(
      LogInterceptor(
        requestBody: true,
        responseBody: true,
        logPrint: (object) => AppLogger.debug(object.toString()),
      ),
    );

    return dio;
  }

  // Reset the client (useful after logout)
  static void reset() {
    _dio = null;
  }

  // GET request
  static Future<Response> get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      return await dio.get(path, queryParameters: queryParameters);
    } catch (e) {
      AppLogger.error('GET $path failed', e);
      rethrow;
    }
  }

  // POST request
  static Future<Response> post(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      return await dio.post(path, data: data, queryParameters: queryParameters);
    } catch (e) {
      AppLogger.error('POST $path failed', e);
      rethrow;
    }
  }

  // POST with file upload
  static Future<Response> uploadFile(
    String path, {
    required String filePath,
    required String fileName,
    required Map<String, dynamic> fields,
  }) async {
    try {
      FormData formData = FormData.fromMap({
        ...fields,
        'file': await MultipartFile.fromFile(filePath, filename: fileName),
      });

      return await dio.post(
        path,
        data: formData,
        options: Options(headers: {'Content-Type': 'multipart/form-data'}),
      );
    } catch (e) {
      AppLogger.error('Upload to $path failed', e);
      rethrow;
    }
  }

  // PATCH request
  static Future<Response> patch(String path, {dynamic data}) async {
    try {
      return await dio.patch(path, data: data);
    } catch (e) {
      AppLogger.error('PATCH $path failed', e);
      rethrow;
    }
  }

  // Helper to check if error is network error
  static bool isNetworkError(dynamic error) {
    if (error is DioException) {
      return error.type == DioExceptionType.connectionError ||
          error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.receiveTimeout;
    }
    return false;
  }

  // Helper to get error message from Dio error
  static String getErrorMessage(dynamic error) {
    if (error is DioException) {
      // Try to get server error message
      if (error.response?.data != null) {
        var data = error.response!.data;
        if (data is Map && data['message'] != null) {
          return data['message'];
        }
      }

      // Return type-based message
      switch (error.type) {
        case DioExceptionType.connectionError:
          return 'No internet connection';
        case DioExceptionType.connectionTimeout:
          return 'Connection timed out';
        case DioExceptionType.receiveTimeout:
          return 'Server took too long to respond';
        case DioExceptionType.badResponse:
          return 'Server error: ${error.response?.statusCode}';
        default:
          return 'Something went wrong';
      }
    }

    return error.toString();
  }
}
