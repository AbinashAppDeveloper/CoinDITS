
class MarketModel {
  final int rank;
  final String symbol;
  final double price;
  final double priceChangePercent;
  final double highPrice;
  final double lowPrice;
  final double volume;
  final double quoteVolume;

  MarketModel({
    required this.rank,
    required this.symbol,
    required this.price,
    required this.priceChangePercent,
    required this.highPrice,
    required this.lowPrice,
    required this.volume,
    required this.quoteVolume,
  });

  factory MarketModel.fromJson(Map<String, dynamic> json) {
    return MarketModel(
      rank: int.tryParse('${json['rank'] ?? 0}') ?? 0,
      symbol: json['symbol']?.toString() ?? '',
      price: _number(json['price']),
      priceChangePercent: _number(json['priceChangePercent']),
      highPrice: _number(json['highPrice']),
      lowPrice: _number(json['lowPrice']),
      volume: _number(json['volume']),
      quoteVolume: _number(json['quoteVolume']),
    );
  }

  static double _number(dynamic value) {
    return double.tryParse(value?.toString() ?? '') ?? 0.0;
  }
}
