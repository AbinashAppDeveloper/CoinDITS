import 'package:flutter/material.dart';

import '../models/candle_model.dart';
import '../services/market_service.dart';
import '../services/live_market_service.dart';

class ChartProvider extends ChangeNotifier {
  final MarketService _service = MarketService();
  final LiveMarketService _liveService = LiveMarketService();

  List<CandleModel> candles = [];

  bool isLoading = false;
  String? errorMessage;

  String selectedInterval = '1m';
  String selectedSymbol = 'BTCUSDT';

  ChartProvider() {
    // Connect to the existing backend WebSocket.
    _liveService.start(onMessage: _handleLiveMessage);
  }

  Future<void> fetchCandles({required String symbol, String? interval}) async {
    selectedSymbol = symbol.toUpperCase();
    selectedInterval = interval ?? selectedInterval;

    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      candles = await _service.fetchKlines(
        symbol: selectedSymbol,
        interval: selectedInterval,
        limit: 100,
      );

      candles.sort((a, b) => a.openTime.compareTo(b.openTime));
    } catch (e) {
      errorMessage = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> changeInterval(String interval) async {
    if (selectedInterval == interval) return;

    await fetchCandles(symbol: selectedSymbol, interval: interval);
  }

  // Receive live candle updates from the backend.
  void _handleLiveMessage(Map<String, dynamic> message) {
    if (message['type'] != 'kline') return;

    final dynamic rawData = message['data'];
    if (rawData is! Map) return;

    final data = Map<String, dynamic>.from(rawData);

    final symbol = data['symbol']?.toString().toUpperCase();
    final interval = data['interval']?.toString();

    // Only update the currently selected chart.
    if (symbol != selectedSymbol || interval != selectedInterval) {
      return;
    }

    try {
      final updatedCandle = CandleModel.fromJson(data);

      final updatedCandles = List<CandleModel>.of(candles);

      final existingIndex = updatedCandles.indexWhere(
        (candle) => candle.openTime == updatedCandle.openTime,
      );

      if (existingIndex != -1) {
        // Update the currently forming candle.
        updatedCandles[existingIndex] = updatedCandle;
      } else {
        // Add a newly opened candle.
        updatedCandles.add(updatedCandle);
        updatedCandles.sort((a, b) => a.openTime.compareTo(b.openTime));
      }

      if (updatedCandles.length > 100) {
        updatedCandles.removeRange(0, updatedCandles.length - 100);
      }

      // Assign a NEW list so Flutter detects the change.
      candles = updatedCandles;

      notifyListeners();
    } catch (e) {
      debugPrint('Live candle update error: $e');
    }
  }

  @override
  void dispose() {
    _liveService.dispose();
    super.dispose();
  }
}
