
import 'package:flutter/material.dart';

import '../models/market_model.dart';
import '../services/market_service.dart';

class MarketProvider extends ChangeNotifier {
  final MarketService _service = MarketService();

  List<MarketModel> markets = [];

  bool isLoading = false;
  String? errorMessage;

  Future<void> fetchMarkets() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      markets = await _service.fetchMarkets();
    } catch (e) {
      errorMessage = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
