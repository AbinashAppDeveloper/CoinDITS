import 'package:flutter/material.dart';

import '../models/candle_model.dart';
import '../models/whale_trade_model.dart';
import '../services/api_exception.dart';
import '../services/market_service.dart';
import '../services/live_market_service.dart';

class ChartProvider extends ChangeNotifier {
  final MarketService _service = MarketService();
  final LiveMarketService _liveService = LiveMarketService();

  bool _isDisposed = false;

  // Prevent older API requests from overwriting newer results.
  int _requestId = 0;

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

  // WebSocket connection status
  void _handleConnectionChanged(bool connected) {
    if (_isDisposed) return;

    isLiveConnected = connected;

    debugPrint(
      connected
          ? '🟢 ChartProvider: WebSocket connected'
          : '🔴 ChartProvider: WebSocket disconnected',
    );

    notifyListeners();
  }

  // Fetch candlestick data
  Future<void> fetchCandles({required String symbol, String? interval}) async {
    if (_isDisposed) return;

    // Generate a unique ID for every request.
    final requestId = ++_requestId;

    selectedSymbol = symbol.toUpperCase();
    selectedInterval = interval ?? selectedInterval;

    isLoading = true;
    errorMessage = null;
    errorStatusCode = null;

    notifyListeners();

    try {
      final result = await _service.fetchKlines(
        symbol: selectedSymbol,
        interval: selectedInterval,
        limit: 100,
      );

      // Ignore outdated or disposed requests.
      if (_isDisposed || requestId != _requestId) return;

      candles = result;

      candles.sort((a, b) => a.openTime.compareTo(b.openTime));
    } on ApiException catch (e) {
      if (_isDisposed || requestId != _requestId) return;

      errorMessage = e.message;
      errorStatusCode = e.statusCode;
    } catch (e) {
      if (_isDisposed || requestId != _requestId) return;

      errorMessage = e.toString();
      errorStatusCode = null;
    } finally {
      // Only the latest request can update loading state.
      if (!_isDisposed && requestId == _requestId) {
        isLoading = false;
        notifyListeners();
      }
    }
  }

  // Change chart interval
  Future<void> changeInterval(String interval) async {
    if (_isDisposed || selectedInterval == interval) return;

    await fetchCandles(symbol: selectedSymbol, interval: interval);
  }

  // Handle incoming WebSocket messages
  void _handleLiveMessage(Map<String, dynamic> message) {
    if (_isDisposed) return;

    if (message['type'] == 'kline') {
      _handleLiveCandle(message);
      return;
    }

    if (message['type'] == 'whale_trade') {
      _handleWhaleTrade(message);
    }
  }

  // Handle live candlestick updates
  void _handleLiveCandle(Map<String, dynamic> message) {
    if (_isDisposed) return;

    final dynamic rawData = message['data'];

    if (rawData is! Map) return;

    final data = Map<String, dynamic>.from(rawData);

    final symbol = data['symbol']?.toString().toUpperCase();
    final interval = data['interval']?.toString();

    // Update only the currently selected chart.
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

      // Keep only the latest 100 candles.
      if (updatedCandles.length > 100) {
        updatedCandles.removeRange(0, updatedCandles.length - 100);
      }

      if (_isDisposed) return;

      candles = updatedCandles;

      notifyListeners();
    } catch (e) {
      debugPrint('Live candle update error: $e');
    }
  }

  // Handle large whale trades
  void _handleWhaleTrade(Map<String, dynamic> message) {
    if (_isDisposed) return;

    final dynamic rawData = message['data'];

    if (rawData is! Map) return;

    try {
      final data = Map<String, dynamic>.from(rawData);

      final trade = WhaleTradeModel.fromJson(data);

      // Filter trades above $100,000.
      if (trade.usdValue <= 100000) return;

      // Only BTC, ETH and SOL.
      if (![
        'BTCUSDT',
        'ETHUSDT',
        'SOLUSDT',
      ].contains(trade.symbol.toUpperCase())) {
        return;
      }

      // Add newest trade at the top and avoid duplicates.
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

      if (_isDisposed) return;

      notifyListeners();

      debugPrint(
        '🐋 Whale trade received: ${trade.symbol} '
        '${trade.side} '
        '\$${trade.usdValue.toStringAsFixed(2)}',
      );
    } catch (e) {
      debugPrint('Whale trade parsing error: $e');
    }
  }

  @override
  void dispose() {
    // Invalidate all pending API requests.
    _isDisposed = true;
    _requestId++;

    _liveService.dispose();

    super.dispose();
  }
}
