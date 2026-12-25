import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';

class NetworkStatusBanner extends StatefulWidget {
  final Widget child;

  const NetworkStatusBanner({super.key, required this.child});

  @override
  State<NetworkStatusBanner> createState() => _NetworkStatusBannerState();
}

class _NetworkStatusBannerState extends State<NetworkStatusBanner> {
  late final InternetConnection _internetConnection;

  StreamSubscription<InternetStatus>? _subscription;

  bool? _isConnected;
  bool _isChecking = false;

  @override
  void initState() {
    super.initState();

    _internetConnection = InternetConnection.createInstance(
      triggerStream: Connectivity().onConnectivityChanged,
    );

    _checkConnection();
    _listenToConnectionChanges();
  }

  Future<void> _checkConnection() async {
    if (_isChecking) return;

    setState(() {
      _isChecking = true;
    });

    try {
      final connected = await _internetConnection.hasInternetAccess;

      if (!mounted) return;

      setState(() {
        _isConnected = connected;
        _isChecking = false;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _isConnected = false;
        _isChecking = false;
      });
    }
  }

  void _listenToConnectionChanges() {
    _subscription = _internetConnection.onStatusChange.listen((status) {
      if (!mounted) return;

      setState(() {
        _isConnected = status == InternetStatus.connected;
      });

      if (status == InternetStatus.connected) {
        debugPrint('🌐 Internet connected');
      } else {
        debugPrint('❌ Internet disconnected');
      }
    });
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _internetConnection.dispose();
    super.dispose();
  }

  Widget _buildOfflineScreen() {
    return Scaffold(
      backgroundColor: const Color(0xFF080D18),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(26),
              decoration: BoxDecoration(
                color: const Color(0xFF151E30),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white10),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    height: 90,
                    width: 90,
                    decoration: BoxDecoration(
                      color: Colors.red.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.wifi_off_rounded,
                      color: Color(0xFFF6465D),
                      size: 45,
                    ),
                  ),

                  const SizedBox(height: 24),

                  const Text(
                    'No Internet Connection',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 12),

                  const Text(
                    'Please check your Wi-Fi or mobile data connection. '
                    'We will reconnect automatically when internet is available.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white60,
                      fontSize: 14,
                      height: 1.6,
                    ),
                  ),

                  const SizedBox(height: 26),

                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton.icon(
                      onPressed: _isChecking ? null : _checkConnection,
                      icon: _isChecking
                          ? const SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.black,
                              ),
                            )
                          : const Icon(Icons.refresh),
                      label: Text(_isChecking ? 'Checking...' : 'Try Again'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFF0B90B),
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Wait until the first connectivity check finishes.
    if (_isConnected == null) {
      return const Scaffold(
        backgroundColor: Color(0xFF080D18),
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFFF0B90B)),
        ),
      );
    }

    // Hide the complete app when internet is unavailable.
    if (!_isConnected!) {
      return _buildOfflineScreen();
    }

    // Show the actual app when internet is available.
    return widget.child;
  }
}
