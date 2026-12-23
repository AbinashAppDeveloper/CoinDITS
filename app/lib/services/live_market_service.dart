import 'dart:async';
import 'dart:convert';

import 'package:web_socket_channel/web_socket_channel.dart';

import '../config/app_theme.dart';

class LiveMarketService {
  WebSocketChannel? _channel;
  StreamSubscription? _subscription;
  Timer? _reconnectTimer;

  bool _isDisposed = false;
  bool _isConnecting = false;

  void connect({required Function(Map<String, dynamic>) onMessage}) {
    if (_isDisposed || _isConnecting || _channel != null) return;

    _isConnecting = true;

    try {
      _channel = WebSocketChannel.connect(Uri.parse(AppConfig.wsUrl));

      _subscription = _channel!.stream.listen(
        (message) {
          try {
            final decoded = jsonDecode(message.toString());

            if (decoded is Map<String, dynamic>) {
              onMessage(decoded);
            }
          } catch (e) {
            print('WebSocket message error: $e');
          }
        },
        onError: (error) {
          print('Live WebSocket error: $error');
          _handleDisconnect();
        },
        onDone: () {
          print('Live WebSocket disconnected');
          _handleDisconnect();
        },
      );

      _isConnecting = false;
      print('Live WebSocket connected to backend');
    } catch (e) {
      print('Live WebSocket connection failed: $e');
      _isConnecting = false;
      _handleDisconnect();
    }
  }

  void _handleDisconnect() {
    _channel = null;
    _subscription = null;
    _isConnecting = false;

    if (_isDisposed || _reconnectTimer != null) return;

    _reconnectTimer = Timer(const Duration(seconds: 3), () {
      _reconnectTimer = null;

      if (!_isDisposed) {
        connect(onMessage: _onMessage);
      }
    });
  }

  late Function(Map<String, dynamic>) _onMessage;

  void start({required Function(Map<String, dynamic>) onMessage}) {
    _onMessage = onMessage;
    connect(onMessage: onMessage);
  }

  void dispose() {
    _isDisposed = true;
    _reconnectTimer?.cancel();
    _subscription?.cancel();
    _channel?.sink.close();

    _reconnectTimer = null;
    _subscription = null;
    _channel = null;
  }
}
