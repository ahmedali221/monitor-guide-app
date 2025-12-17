// API constants - all the URLs and endpoints we need

class ApiConstants {
  // Base URL - change this to your server address
  // For Android emulator use 10.0.2.2 instead of localhost
  // static const String baseUrl = 'https://monitor-guide-backend.vercel.app/';
  static const String baseUrl = 'http://172.10.60.35:3000';

  // For iOS simulator or real device, use your computer's IP
  // static const String baseUrl = 'http://192.168.1.100:3000';

  // Auth endpoints
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String profile = '/auth/profile';
  static const String refreshToken = '/auth/refresh';

  // Tour endpoints
  static const String tourStart = '/tour/start';
  static const String tourEnd = '/tour/end';
  static const String tourActive = '/tour/active';
  static const String tourHistory = '/tour/history';

  // Audio/Record endpoints
  static const String createRecord = '/audio/record';
  static const String uploadChunk = '/audio/chunk';
  static String getRecord(String recordId) => '/audio/record/$recordId';
  static const String getAllRecords = '/audio/records';
  static String updateRecordStatus(String recordId) =>
      '/audio/record/$recordId/status';

  // Feedback endpoints
  static String feedbackLive(String sessionId) => '/feedback/live/$sessionId';
  static String feedbackSession(String sessionId) =>
      '/feedback/session/$sessionId';
  static String feedbackMarkRead(String feedbackId) =>
      '/feedback/$feedbackId/read';
  static const String feedbackUnread = '/feedback/unread';

  // Admin endpoints
  static const String adminUsers = '/admin/users';
  static const String adminTours = '/admin/tours';
  static const String adminRecords = '/admin/records';
  static String adminUserTours(String userId) => '/admin/users/$userId/tours';

  // Timeouts
  static const int connectTimeout = 30000; // 30 seconds
  static const int receiveTimeout = 30000; // 30 seconds
}
