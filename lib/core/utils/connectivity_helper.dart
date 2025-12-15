// Helper class for checking network connectivity
import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'logger.dart';

class ConnectivityHelper {
  static final Connectivity _connectivity = Connectivity();

  // Stream controller for connectivity changes
  static StreamController<bool>? _controller;

  // Check if we have internet connection
  static Future<bool> hasConnection() async {
    try {
      var result = await _connectivity.checkConnectivity();
      return _isConnected(result);
    } catch (e) {
      AppLogger.error('Error checking connectivity', e);
      return false;
    }
  }

  // Check if the result means we're connected
  static bool _isConnected(dynamic result) {
    // Handle both single result and list of results
    if (result is List) {
      for (var r in result) {
        if (_checkSingleResult(r)) {
          return true;
        }
      }
      return false;
    }
    return _checkSingleResult(result);
  }

  // Check a single connectivity result
  static bool _checkSingleResult(ConnectivityResult result) {
    return result == ConnectivityResult.wifi ||
        result == ConnectivityResult.mobile ||
        result == ConnectivityResult.ethernet;
  }

  // Get a stream of connectivity changes
  static Stream<bool> get onConnectivityChanged {
    _controller ??= StreamController<bool>.broadcast();

    _connectivity.onConnectivityChanged.listen((result) {
      bool isConnected = _isConnected(result);
      AppLogger.info(
        'Connectivity changed: ${isConnected ? "Online" : "Offline"}',
      );
      _controller?.add(isConnected);
    });

    return _controller!.stream;
  }

  // Dispose the stream controller
  static void dispose() {
    _controller?.close();
    _controller = null;
  }
}
