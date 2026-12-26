import 'package:flutter/material.dart';

import '../models/candle_model.dart';
import '../models/whale_trade_model.dart';
import '../services/api_exception.dart';
import '../services/market_service.dart';
import '../services/live_market_service.dart';

class ChartProvider extends ChangeNotifier {
  final MarketService _service = MarketService();
  final LiveMarketService _liveService = LiveMarketService();

  List<CandleModel> candles = [];

  // Whale trades
  List<WhaleTradeModel> whaleTrades = [];

  int? errorStatusCode;

  bool isLoading = false;
  bool isLiveConnected = false;

  String? errorMessage;

  String selectedInterval = '1m';
  String selectedSymbol = 'BTCUSDT';

  ChartProvider() {
    _liveService.start(
      onMessage: _handleLiveMessage,
      onConnectionChanged: _handleConnectionChanged,
    );
  }

  void _handleConnectionChanged(bool connected) {
    isLiveConnected = connected;

    debugPrint(
      connected
          ? '🟢 ChartProvider: WebSocket connected'
          : '🔴 ChartProvider: WebSocket disconnected',
    );

    notifyListeners();
  }

  Future<void> fetchCandles({required String symbol, String? interval}) async {
    selectedSymbol = symbol.toUpperCase();
    selectedInterval = interval ?? selectedInterval;

    isLoading = true;
    errorMessage = null;
    errorStatusCode = null;
    notifyListeners();

    try {
      candles = await _service.fetchKlines(
        symbol: selectedSymbol,
        interval: selectedInterval,
        limit: 100,
      );

      candles.sort((a, b) => a.openTime.compareTo(b.openTime));
    } on ApiException catch (e) {
      errorMessage = e.message;
      errorStatusCode = e.statusCode;
    } catch (e) {
      errorMessage = e.toString();
      errorStatusCode = null;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> changeInterval(String interval) async {
    if (selectedInterval == interval) return;

    await fetchCandles(symbol: selectedSymbol, interval: interval);
  }

  void _handleLiveMessage(Map<String, dynamic> message) {
    if (message['type'] == 'kline') {
      _handleLiveCandle(message);
      return;
    }

    if (message['type'] == 'whale_trade') {
      _handleWhaleTrade(message);
    }
  }

  void _handleLiveCandle(Map<String, dynamic> message) {
    final dynamic rawData = message['data'];

    if (rawData is! Map) return;

    final data = Map<String, dynamic>.from(rawData);

    final symbol = data['symbol']?.toString().toUpperCase();
    final interval = data['interval']?.toString();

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
        updatedCandles[existingIndex] = updatedCandle;
      } else {
        updatedCandles.add(updatedCandle);

        updatedCandles.sort((a, b) => a.openTime.compareTo(b.openTime));
      }

      if (updatedCandles.length > 100) {
        updatedCandles.removeRange(0, updatedCandles.length - 100);
      }

      candles = updatedCandles;
      notifyListeners();
    } catch (e) {
      debugPrint('Live candle update error: $e');
    }
  }

  void _handleWhaleTrade(Map<String, dynamic> message) {
    final dynamic rawData = message['data'];

    if (rawData is! Map) return;

    try {
      final data = Map<String, dynamic>.from(rawData);

      final trade = WhaleTradeModel.fromJson(data);

      if (trade.usdValue <= 100000) return;

      if (![
        'BTCUSDT',
        'ETHUSDT',
        'SOLUSDT',
      ].contains(trade.symbol.toUpperCase())) {
        return;
      }

      // Add newest trade at the top.
      whaleTrades = [
        trade,
        ...whaleTrades.where(
          (item) =>
              item.tradeId != trade.tradeId || item.symbol != trade.symbol,
        ),
      ];

      // Keep latest 100 trades.
      if (whaleTrades.length > 100) {
        whaleTrades = whaleTrades.sublist(0, 100);
      }

      notifyListeners();

      debugPrint(
        '🐋 Whale trade received: ${trade.symbol} '
        '${trade.side} \$${trade.usdValue.toStringAsFixed(2)}',
      );
    } catch (e) {
      debugPrint('Whale trade parsing error: $e');
    }
  }

  @override
  void dispose() {
    _liveService.dispose();
    super.dispose();
  }
}
