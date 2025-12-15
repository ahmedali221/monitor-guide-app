// Simple logger for debugging
// In a real app you might use a package like logger

import 'package:flutter/foundation.dart';

class AppLogger {
  // Log info messages
  static void info(String message) {
    if (kDebugMode) {
      print('[INFO] $message');
    }
  }
  
  // Log warning messages
  static void warn(String message) {
    if (kDebugMode) {
      print('[WARN] $message');
    }
  }
  
  // Log error messages
  static void error(String message, [Object? error, StackTrace? stackTrace]) {
    if (kDebugMode) {
      print('[ERROR] $message');
      if (error != null) {
        print('Error: $error');
      }
      if (stackTrace != null) {
        print('Stack trace: $stackTrace');
      }
    }
  }
  
  // Log debug messages (only in debug mode)
  static void debug(String message) {
    if (kDebugMode) {
      print('[DEBUG] $message');
    }
  }
}
