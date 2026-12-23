
import 'package:dio/dio.dart';

import '../config/app_theme.dart';
import '../models/market_model.dart';
import '../models/candle_model.dart';

class MarketService {
  late final Dio _dio;

  MarketService() {
    _dio = Dio(
      BaseOptions(
        baseUrl: AppConfig.baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
      ),
    );
  }

  Future<List<MarketModel>> fetchMarkets() async {
    try {
      final response = await _dio.get('/markets');

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['data'];

        return data
            .map((item) => MarketModel.fromJson(
                  Map<String, dynamic>.from(item),
                ))
            .toList();
      }

      throw Exception('Failed to fetch market data');
    } on DioException catch (e) {
      throw Exception(
        e.response?.data?['message'] ??
            e.message ??
            'Unable to connect to backend',
      );
    }
  }

  // Fetch historical candlestick data
  Future<List<CandleModel>> fetchKlines({
    required String symbol,
    required String interval,
    int limit = 100,
  }) async {
    try {
      final response = await _dio.get(
        '/klines',
        queryParameters: {
          'symbol': symbol,
          'interval': interval,
          'limit': limit,
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['data'];

        return data
            .map((item) => CandleModel.fromJson(
                  Map<String, dynamic>.from(item),
                ))
            .toList();
      }

      throw Exception('Failed to fetch candlestick data');
    } on DioException catch (e) {
      throw Exception(
        e.response?.data?['message'] ??
            e.message ??
            'Unable to fetch chart data',
      );
    }
  }
}
