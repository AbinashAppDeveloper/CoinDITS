import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import '../config/app_theme.dart';

class LiveMarketService {
  WebSocketChannel? _channel;
  StreamSubscription? _subscription;
  Timer? _reconnectTimer;

  bool _isDisposed = false;
  bool _isConnecting = false;
  bool _isConnected = false;

  late Function(Map<String, dynamic>) _onMessage;
  void Function(bool connected)? _onConnectionChanged;

  bool get isConnected => _isConnected;

  void start({
    required Function(Map<String, dynamic>) onMessage,
    void Function(bool connected)? onConnectionChanged,
  }) {
    _onMessage = onMessage;
    _onConnectionChanged = onConnectionChanged;

    connect();
  }

  void connect() {
    if (_isDisposed || _isConnecting || _isConnected) return;

    _isConnecting = true;
    _updateConnectionStatus(false);

    try {
      final channel = WebSocketChannel.connect(Uri.parse(AppConfig.wsUrl));

      _channel = channel;

      _subscription = channel.stream.listen(
        (message) {
          try {
            final decoded = jsonDecode(message.toString());

            if (decoded is Map<String, dynamic>) {
              _onMessage(decoded);
            }
          } catch (e) {
            debugPrint('WebSocket message error: $e');
          }
        },
        onError: (error) {
          debugPrint('Live WebSocket error: $error');
          _handleDisconnect();
        },
        onDone: () {
          debugPrint('Live WebSocket disconnected');
          _handleDisconnect();
        },
        cancelOnError: true,
      );

      // Wait for the real WebSocket handshake.
      channel.ready
          .then((_) {
            if (_isDisposed || _channel != channel) return;

            _isConnecting = false;
            _updateConnectionStatus(true);

            debugPrint('Live WebSocket successfully connected');
          })
          .catchError((error) {
            if (_isDisposed || _channel != channel) return;

            debugPrint('Live WebSocket connection failed: $error');
            _handleDisconnect();
          });
    } catch (e) {
      debugPrint('Live WebSocket connection failed: $e');
      _handleDisconnect();
    }
  }

  void _updateConnectionStatus(bool connected) {
    if (_isConnected == connected) return;

    _isConnected = connected;
    _onConnectionChanged?.call(connected);
  }

  void _handleDisconnect() {
    if (_isDisposed) return;

    _isConnecting = false;
    _channel = null;
    _subscription = null;

    _updateConnectionStatus(false);

    // Prevent multiple reconnect timers.
    if (_reconnectTimer != null) return;

    debugPrint('WebSocket reconnecting in 3 seconds...');

    _reconnectTimer = Timer(const Duration(seconds: 3), () {
      _reconnectTimer = null;

      if (!_isDisposed) {
        connect();
      }
    });
  }

  void dispose() {
    if (_isDisposed) return;

    _isDisposed = true;

    // Detach callbacks before closing the connection.
    // This prevents callbacks from notifying a disposed Provider.
    _onConnectionChanged = null;

    _reconnectTimer?.cancel();
    _subscription?.cancel();

    _channel?.sink.close();

    _reconnectTimer = null;
    _subscription = null;
    _channel = null;
    _isConnecting = false;

    _isConnected = false;
  }
}
