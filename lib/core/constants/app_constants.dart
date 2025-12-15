// App-wide constants

class AppConstants {
  // Audio recording settings
  static const int chunkDurationSeconds = 30; // Each chunk is 30 seconds

  // Sync settings
  static const int maxRetryAttempts = 5;
  static const int initialRetryDelayMs = 1000; // 1 second
  static const int maxRetryDelayMs = 30000; // 30 seconds max

  // Storage box names for Hive
  static const String audioChunksBox = 'audio_chunks';
  static const String tourSessionsBox = 'tour_sessions';
  static const String feedbackBox = 'feedback_messages';
  static const String settingsBox = 'settings';

  // Secure storage keys
  static const String tokenKey = 'auth_token';
  static const String userKey = 'user_data';

  // Background sync
  static const String syncTaskName = 'audio_sync_task';
  static const int syncIntervalMinutes = 15;
}
