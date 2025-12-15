// Helper class for handling permissions
import 'package:permission_handler/permission_handler.dart';
import 'logger.dart';

class PermissionsHelper {
  // Request microphone permission
  static Future<bool> requestMicrophonePermission() async {
    try {
      var status = await Permission.microphone.status;
      
      if (status.isGranted) {
        AppLogger.info('Microphone permission already granted');
        return true;
      }
      
      if (status.isDenied) {
        // Request permission
        status = await Permission.microphone.request();
        
        if (status.isGranted) {
          AppLogger.info('Microphone permission granted');
          return true;
        }
      }
      
      if (status.isPermanentlyDenied) {
        AppLogger.warn('Microphone permission permanently denied');
        // User needs to go to settings to enable
        return false;
      }
      
      return false;
    } catch (e) {
      AppLogger.error('Error requesting microphone permission', e);
      return false;
    }
  }
  
  // Request storage permission (for older Android versions)
  static Future<bool> requestStoragePermission() async {
    try {
      var status = await Permission.storage.status;
      
      if (status.isGranted) {
        return true;
      }
      
      if (status.isDenied) {
        status = await Permission.storage.request();
        return status.isGranted;
      }
      
      return false;
    } catch (e) {
      AppLogger.error('Error requesting storage permission', e);
      return false;
    }
  }
  
  // Check if we have all required permissions
  static Future<bool> hasAllPermissions() async {
    bool hasMicrophone = await Permission.microphone.isGranted;
    return hasMicrophone;
  }
  
  // Request all permissions we need
  static Future<bool> requestAllPermissions() async {
    bool microphone = await requestMicrophonePermission();
    
    if (!microphone) {
      return false;
    }
    
    return true;
  }
  
  // Open app settings (when permission is permanently denied)
  static Future<void> openSettings() async {
    await openAppSettings();
  }
}
