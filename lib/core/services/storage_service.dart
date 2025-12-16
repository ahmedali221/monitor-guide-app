// Hive storage service for local data persistence
import 'package:hive_flutter/hive_flutter.dart';
import '../constants/app_constants.dart';
import '../utils/logger.dart';

class StorageService {
  static bool _isInitialized = false;

  // Initialize Hive
  static Future<void> init() async {
    if (_isInitialized) {
      return;
    }

    try {
      await Hive.initFlutter();

      // Open the boxes we need
      await Hive.openBox(AppConstants.recordsBox);
      await Hive.openBox(AppConstants.audioChunksBox);
      await Hive.openBox(AppConstants.tourSessionsBox);
      await Hive.openBox(AppConstants.activeTourBox);
      await Hive.openBox(AppConstants.feedbackBox);
      await Hive.openBox(AppConstants.settingsBox);
      await Hive.openBox(AppConstants.pendingTourActionsBox);

      _isInitialized = true;
      AppLogger.info('Hive storage initialized');
    } catch (e) {
      AppLogger.error('Error initializing Hive', e);
      rethrow;
    }
  }

  // Get a box by name
  static Box getBox(String boxName) {
    return Hive.box(boxName);
  }

  // Save data to a box
  static Future<void> save(String boxName, String key, dynamic value) async {
    try {
      var box = Hive.box(boxName);
      await box.put(key, value);
    } catch (e) {
      AppLogger.error('Error saving to $boxName', e);
      rethrow;
    }
  }

  // Get data from a box
  static dynamic get(String boxName, String key, {dynamic defaultValue}) {
    try {
      var box = Hive.box(boxName);
      return box.get(key, defaultValue: defaultValue);
    } catch (e) {
      AppLogger.error('Error getting from $boxName', e);
      return defaultValue;
    }
  }

  // Delete data from a box
  static Future<void> delete(String boxName, String key) async {
    try {
      var box = Hive.box(boxName);
      await box.delete(key);
    } catch (e) {
      AppLogger.error('Error deleting from $boxName', e);
    }
  }

  // Get all values from a box
  static List<dynamic> getAll(String boxName) {
    try {
      var box = Hive.box(boxName);
      return box.values.toList();
    } catch (e) {
      AppLogger.error('Error getting all from $boxName', e);
      return [];
    }
  }

  // Clear a box
  static Future<void> clear(String boxName) async {
    try {
      var box = Hive.box(boxName);
      await box.clear();
    } catch (e) {
      AppLogger.error('Error clearing $boxName', e);
    }
  }

  // Close all boxes
  static Future<void> closeAll() async {
    await Hive.close();
    _isInitialized = false;
  }
}
