// App-wide constants

class AppConstants {
  // Audio recording settings
  static const int chunkDurationSeconds = 30; // Each chunk is 30 seconds

  // Sync settings
  static const int maxRetryAttempts = 5;
  static const int initialRetryDelayMs = 1000;
  static const int maxRetryDelayMs = 30000;

  // Storage box names for Hive
  static const String recordsBox = 'records';
  static const String audioChunksBox = 'audio_chunks';
  static const String tourSessionsBox = 'tour_sessions';
  static const String activeTourBox = 'active_tour';
  static const String feedbackBox = 'feedback_messages';
  static const String settingsBox = 'settings';
  static const String pendingTourActionsBox = 'pending_tour_actions';

  // Secure storage keys
  static const String tokenKey = 'auth_token';
  static const String userKey = 'user_data';

  // Background sync
  static const String syncTaskName = 'audio_sync_task';
  static const int syncIntervalMinutes = 15;

  // Connectivity check interval
  static const int connectivityCheckIntervalSeconds =
      10; // Check every 10 seconds
}
