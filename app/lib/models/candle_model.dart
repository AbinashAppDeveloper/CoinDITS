
class CandleModel {
  final int openTime;
  final double open;
  final double high;
  final double low;
  final double close;
  final double volume;
  final int closeTime;

  const CandleModel({
    required this.openTime,
    required this.open,
    required this.high,
    required this.low,
    required this.close,
    required this.volume,
    required this.closeTime,
  });

  factory CandleModel.fromJson(Map<String, dynamic> json) {
    return CandleModel(
      openTime: _toInt(json['openTime']),
      open: _toDouble(json['open']),
      high: _toDouble(json['high']),
      low: _toDouble(json['low']),
      close: _toDouble(json['close']),
      volume: _toDouble(json['volume']),
      closeTime: _toInt(json['closeTime']),
    );
  }

  static double _toDouble(dynamic value) {
    return double.tryParse(value.toString()) ?? 0.0;
  }

  static int _toInt(dynamic value) {
    return int.tryParse(value.toString()) ?? 0;
  }
}
