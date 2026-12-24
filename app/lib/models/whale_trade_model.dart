
class WhaleTradeModel {
  final int tradeId;
  final String symbol;
  final String side;
  final double price;
  final double quantity;
  final double usdValue;
  final int timestamp;

  const WhaleTradeModel({
    required this.tradeId,
    required this.symbol,
    required this.side,
    required this.price,
    required this.quantity,
    required this.usdValue,
    required this.timestamp,
  });

  factory WhaleTradeModel.fromJson(Map<String, dynamic> json) {
    return WhaleTradeModel(
      tradeId: _toInt(json['tradeId']),
      symbol: json['symbol']?.toString() ?? '',
      side: json['side']?.toString() ?? 'BUY',
      price: _toDouble(json['price']),
      quantity: _toDouble(json['quantity']),
      usdValue: _toDouble(json['usdValue']),
      timestamp: _toInt(json['timestamp']),
    );
  }

  static double _toDouble(dynamic value) {
    return double.tryParse(value?.toString() ?? '') ?? 0.0;
  }

  static int _toInt(dynamic value) {
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }
}
