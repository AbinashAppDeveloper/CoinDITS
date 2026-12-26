import '../models/candle_model.dart';
import '../models/market_model.dart';
import 'api_service.dart';

class MarketService {
  final ApiService _apiService = ApiService();

  Future<List<MarketModel>> fetchMarkets() async {
    return _apiService.get<List<MarketModel>>(
      path: '/markets',
      fromJson: (response) {
        if (response is! Map || response['data'] is! List) {
          throw const FormatException('Invalid market response format');
        }

        final List<dynamic> data = response['data'];

        return data.map((item) {
          if (item is! Map) {
            throw const FormatException('Invalid market item');
          }

          return MarketModel.fromJson(Map<String, dynamic>.from(item));
        }).toList();
      },
    );
  }

  Future<List<CandleModel>> fetchKlines({
    required String symbol,
    required String interval,
    int limit = 100,
  }) async {
    return _apiService.get<List<CandleModel>>(
      path: '/klines',
      queryParams: {
        'symbol': symbol.toUpperCase(),
        'interval': interval,
        'limit': limit,
      },
      fromJson: (response) {
        if (response is! Map || response['data'] is! List) {
          throw const FormatException('Invalid candlestick response format');
        }

        final List<dynamic> data = response['data'];

        return data.map((item) {
          if (item is! Map) {
            throw const FormatException('Invalid candle item');
          }

          return CandleModel.fromJson(Map<String, dynamic>.from(item));
        }).toList();
      },
    );
  }
}
