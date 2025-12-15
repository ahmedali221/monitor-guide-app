// Socket.io client for real-time feedback
import 'package:socket_io_client/socket_io_client.dart' as io;
import '../core/constants/api_constants.dart';
import '../core/services/secure_storage_service.dart';
import '../core/utils/logger.dart';

class WebSocketClient {
  static io.Socket? _socket;
  static String? _currentSessionId;
  
  // Callbacks for events
  static Function(Map<String, dynamic>)? onFeedbackReceived;
  static Function()? onConnected;
  static Function()? onDisconnected;
  static Function(dynamic)? onError;
  
  // Connect to the server
  static Future<void> connect() async {
    if (_socket != null && _socket!.connected) {
      AppLogger.info('Already connected to WebSocket');
      return;
    }
    
    try {
      // Get auth token
      String? token = await SecureStorageService.getToken();
      
      _socket = io.io(
        ApiConstants.baseUrl,
        io.OptionBuilder()
            .setTransports(['websocket'])
            .enableAutoConnect()
            .setAuth({'token': token})
            .build(),
      );
      
      // Setup event handlers
      _socket!.onConnect((_) {
        AppLogger.info('WebSocket connected');
        onConnected?.call();
        
        // Rejoin session if we had one
        if (_currentSessionId != null) {
          joinSession(_currentSessionId!);
        }
      });
      
      _socket!.onDisconnect((_) {
        AppLogger.info('WebSocket disconnected');
        onDisconnected?.call();
      });
      
      _socket!.onConnectError((error) {
        AppLogger.error('WebSocket connection error', error);
        onError?.call(error);
      });
      
      _socket!.onError((error) {
        AppLogger.error('WebSocket error', error);
        onError?.call(error);
      });
      
      // Listen for feedback events
      _socket!.on('feedback', (data) {
        AppLogger.info('Received feedback: $data');
        if (data is Map<String, dynamic>) {
          onFeedbackReceived?.call(data);
        }
      });
      
      _socket!.connect();
    } catch (e) {
      AppLogger.error('Error connecting to WebSocket', e);
      rethrow;
    }
  }
  
  // Join a tour session room
  static void joinSession(String sessionId) {
    if (_socket == null || !_socket!.connected) {
      AppLogger.warn('Cannot join session - not connected');
      _currentSessionId = sessionId; // Save for when we connect
      return;
    }
    
    _socket!.emit('join_session', sessionId);
    _currentSessionId = sessionId;
    AppLogger.info('Joined session: $sessionId');
  }
  
  // Leave a tour session room
  static void leaveSession(String sessionId) {
    if (_socket == null || !_socket!.connected) {
      return;
    }
    
    _socket!.emit('leave_session', sessionId);
    _currentSessionId = null;
    AppLogger.info('Left session: $sessionId');
  }
  
  // Check if connected
  static bool get isConnected => _socket?.connected ?? false;
  
  // Disconnect from the server
  static void disconnect() {
    if (_socket != null) {
      if (_currentSessionId != null) {
        leaveSession(_currentSessionId!);
      }
      _socket!.disconnect();
      _socket = null;
      AppLogger.info('WebSocket disconnected manually');
    }
  }
  
  // Dispose and clean up
  static void dispose() {
    disconnect();
    onFeedbackReceived = null;
    onConnected = null;
    onDisconnected = null;
    onError = null;
  }
}
