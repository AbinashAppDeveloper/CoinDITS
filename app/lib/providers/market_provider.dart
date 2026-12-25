import 'dart:async';

import 'package:flutter/material.dart';

import '../models/market_model.dart';
import '../services/api_exception.dart';
import '../services/market_service.dart';
import '../services/live_market_service.dart';

class MarketProvider extends ChangeNotifier {
  final MarketService _service = MarketService();
  final LiveMarketService _liveService = LiveMarketService();

  List<MarketModel> markets = [];

  int? errorStatusCode;

  bool isLoading = false;
  String? errorMessage;

  // 1 = price increased, -1 = price decreased, 0 = no flash.
  final Map<String, int> priceDirections = {};

  final Map<String, Timer> _flashTimers = {};

  MarketProvider() {
    _liveService.start(onMessage: _handleLiveMessage);
  }

  Future<void> fetchMarkets() async {
    isLoading = true;
    errorMessage = null;
    errorStatusCode = null;
    notifyListeners();

    try {
      markets = await _service.fetchMarkets();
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

  void _handleLiveMessage(Map<String, dynamic> message) {
    if (message['type'] != 'ticker') return;

    final rawData = message['data'];
    if (rawData is! Map) return;

    try {
      final data = Map<String, dynamic>.from(rawData);

      final symbol = data['symbol']?.toString().toUpperCase();
      if (symbol == null) return;

      final index = markets.indexWhere(
        (market) => market.symbol.toUpperCase() == symbol,
      );

      // Ignore tickers for symbols outside the displayed top 30.
      if (index == -1) return;

      final oldMarket = markets[index];

      final newPrice = _toDouble(data['price']);
      final direction = newPrice.compareTo(oldMarket.price);

      if (direction != 0) {
        priceDirections[symbol] = direction > 0 ? 1 : -1;

        // Reset the flash timer whenever another update arrives.
        _flashTimers[symbol]?.cancel();

        _flashTimers[symbol] = Timer(const Duration(milliseconds: 700), () {
          priceDirections[symbol] = 0;
          _flashTimers.remove(symbol);
          notifyListeners();
        });
      }

      final updatedMarket = MarketModel(
        rank: oldMarket.rank,
        symbol: oldMarket.symbol,
        price: newPrice,
        priceChangePercent: _toDouble(data['priceChangePercent']),
        highPrice: _toDouble(data['highPrice']),
        lowPrice: _toDouble(data['lowPrice']),
        volume: _toDouble(data['volume']),
        quoteVolume: _toDouble(data['quoteVolume']),
      );

      final updatedMarkets = List<MarketModel>.of(markets);
      updatedMarkets[index] = updatedMarket;

      markets = updatedMarkets;
      notifyListeners();
    } catch (e) {
      debugPrint('Live ticker update error: $e');
    }
  }

  double _toDouble(dynamic value) {
    return double.tryParse(value?.toString() ?? '') ?? 0.0;
  }

  @override
  void dispose() {
    for (final timer in _flashTimers.values) {
      timer.cancel();
    }

    _flashTimers.clear();
    _liveService.dispose();

    super.dispose();
  }
}
