// Helper class for checking network connectivity
import 'dart:async';
import 'dart:io';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'logger.dart';

class ConnectivityHelper {
  static final Connectivity _connectivity = Connectivity();

  // Stream controller for connectivity changes
  static StreamController<bool>? _controller;
  static bool _lastKnownStatus = false;
  static Timer? _periodicCheckTimer;
  static bool _isInitialized = false;

  // Check if we have internet connection (with actual internet check)
  static Future<bool> hasConnection() async {
    try {
      var result = await _connectivity.checkConnectivity();
      final hasNetworkInterface = _isConnected(result);
      
      if (!hasNetworkInterface) {
        _lastKnownStatus = false;
        return false;
      }
      
      // Actually verify internet by trying to reach a server
      final hasInternet = await _hasActualInternet();
      _lastKnownStatus = hasInternet;
      return hasInternet;
    } catch (e) {
      AppLogger.error('Error checking connectivity', e);
      _lastKnownStatus = false;
      return false;
    }
  }

  // Check if we can actually reach the internet
  static Future<bool> _hasActualInternet() async {
    try {
      final result = await InternetAddress.lookup('google.com')
          .timeout(const Duration(seconds: 5));
      return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
    } on SocketException catch (_) {
      return false;
    } on TimeoutException catch (_) {
      return false;
    } catch (e) {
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

  // Initialize with periodic checking
  static void initialize({int checkIntervalSeconds = 60}) {
    if (_isInitialized) return;
    _isInitialized = true;
    
    _controller = StreamController<bool>.broadcast();
    
    // Listen to system connectivity changes
    _connectivity.onConnectivityChanged.listen((result) async {
      bool isConnected = _isConnected(result);
      if (isConnected) {
        // Verify actual internet
        isConnected = await _hasActualInternet();
      }
      _notifyIfChanged(isConnected);
    });
    
    // Start periodic check timer
    _periodicCheckTimer?.cancel();
    _periodicCheckTimer = Timer.periodic(
      Duration(seconds: checkIntervalSeconds),
      (_) => _periodicCheck(),
    );
    
    // Initial check
    _periodicCheck();
    
    AppLogger.info('ConnectivityHelper initialized with ${checkIntervalSeconds}s interval');
  }

  // Periodic connectivity check
  static Future<void> _periodicCheck() async {
    final isConnected = await hasConnection();
    // Always log the current state on periodic check
    AppLogger.info(
      '[Connectivity Check] Status: ${isConnected ? "Online" : "Offline"}',
    );
    _notifyIfChanged(isConnected);
  }

  // Notify listeners only if status changed
  static void _notifyIfChanged(bool isConnected) {
    if (_lastKnownStatus != isConnected) {
      _lastKnownStatus = isConnected;
      AppLogger.info(
        'Connectivity changed: ${isConnected ? "Online" : "Offline"}',
      );
      _controller?.add(isConnected);
    }
  }

  // Get current known status
  static bool get isOnline => _lastKnownStatus;

  // Get a stream of connectivity changes
  static Stream<bool> get onConnectivityChanged {
    if (_controller == null) {
      initialize();
    }
    return _controller!.stream;
  }

  // Force a connectivity check now
  static Future<bool> checkNow() async {
    final isConnected = await hasConnection();
    _notifyIfChanged(isConnected);
    return isConnected;
  }

  // Dispose the stream controller
  static void dispose() {
    _periodicCheckTimer?.cancel();
    _periodicCheckTimer = null;
    _controller?.close();
    _controller = null;
    _isInitialized = false;
  }
}
