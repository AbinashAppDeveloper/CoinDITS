import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../models/market_model.dart';
import '../../models/candle_model.dart';
import '../../services/market_service.dart';
import '../../services/api_exception.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/server_error_widget.dart';

class CompareScreen extends StatefulWidget {
  const CompareScreen({super.key});

  @override
  State<CompareScreen> createState() => _CompareScreenState();
}

class _CompareScreenState extends State<CompareScreen> {
  final MarketService _marketService = MarketService();

  List<MarketModel> _markets = [];
  List<CandleModel> _firstCandles = [];
  List<CandleModel> _secondCandles = [];

  String? _firstSymbol;
  String? _secondSymbol;

  bool _isLoading = true;
  String? _errorMessage;
  int? _errorStatusCode;

  static const Color _background = Color(0xFF080D18);
  static const Color _card = Color(0xFF151E30);
  static const Color _yellow = Color(0xFFF0B90B);
  static const Color _blue = Color(0xFF3B82F6);

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    if (mounted) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
        _errorStatusCode = null;
      });
    }

    try {
      final markets = await _marketService.fetchMarkets();

      if (!mounted) return;

      if (markets.length < 2) {
        setState(() {
          _markets = markets;
          _isLoading = false;
          _errorMessage = 'At least two coins are required for comparison.';
        });
        return;
      }

      setState(() {
        _markets = markets;

        if (_firstSymbol == null ||
            !markets.any((m) => m.symbol == _firstSymbol)) {
          _firstSymbol = markets.any((m) => m.symbol == 'BTCUSDT')
              ? 'BTCUSDT'
              : markets[0].symbol;
        }

        if (_secondSymbol == null ||
            !markets.any((m) => m.symbol == _secondSymbol) ||
            _secondSymbol == _firstSymbol) {
          _secondSymbol =
              markets.any(
                (m) => m.symbol == 'ETHUSDT' && m.symbol != _firstSymbol,
              )
              ? 'ETHUSDT'
              : markets.firstWhere((m) => m.symbol != _firstSymbol).symbol;
        }
      });

      await _loadComparison();
    } on ApiException catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = e.message;
        _errorStatusCode = e.statusCode;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = e.toString();
        _errorStatusCode = null;
        _isLoading = false;
      });
    }
  }

  Future<void> _loadComparison() async {
    if (_firstSymbol == null || _secondSymbol == null) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _errorStatusCode = null;
    });

    try {
      final results = await Future.wait([
        _marketService.fetchKlines(
          symbol: _firstSymbol!,
          interval: '1h',
          limit: 168,
        ),
        _marketService.fetchKlines(
          symbol: _secondSymbol!,
          interval: '1h',
          limit: 168,
        ),
      ]);

      if (!mounted) return;

      setState(() {
        _firstCandles = results[0];
        _secondCandles = results[1];
        _isLoading = false;
      });

      if (_firstCandles.isEmpty || _secondCandles.isEmpty) {
        setState(() {
          _errorMessage = 'Historical price data is unavailable.';
        });
      }
    } on ApiException catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = e.message;
        _errorStatusCode = e.statusCode;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = e.toString();
        _errorStatusCode = null;
        _isLoading = false;
      });
    }
  }

  List<FlSpot> _getPercentageSpots(List<CandleModel> candles) {
    if (candles.isEmpty || candles.first.close == 0) return [];

    final startingPrice = candles.first.close;

    return List.generate(candles.length, (index) {
      final percentage =
          ((candles[index].close - startingPrice) / startingPrice) * 100;

      return FlSpot(index.toDouble(), percentage);
    });
  }

  double _getFinalPercentage(List<CandleModel> candles) {
    if (candles.length < 2 || candles.first.close == 0) return 0;

    return ((candles.last.close - candles.first.close) / candles.first.close) *
        100;
  }

  Widget _buildCoinDropdown({
    required String label,
    required String? value,
    required ValueChanged<String?> onChanged,
  }) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            initialValue: value,
            dropdownColor: _card,
            isExpanded: true,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              filled: true,
              fillColor: _card,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
            ),
            items: _markets.map((market) {
              return DropdownMenuItem(
                value: market.symbol,
                child: Text(market.symbol),
              );
            }).toList(),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  Widget _buildResultCard(String symbol, double percentage, Color color) {
    final isPositive = percentage >= 0;

    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: _card,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(symbol, style: const TextStyle(color: Colors.white)),
            const SizedBox(height: 8),
            Text(
              '${isPositive ? '+' : ''}${percentage.toStringAsFixed(2)}%',
              style: TextStyle(
                color: isPositive
                    ? const Color(0xFF0ECB81)
                    : const Color(0xFFF6465D),
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '7-day change',
              style: TextStyle(color: Colors.grey.shade500, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }

  double _getMinimumY() {
    final values = [
      ..._getPercentageSpots(_firstCandles).map((e) => e.y),
      ..._getPercentageSpots(_secondCandles).map((e) => e.y),
    ];

    if (values.isEmpty) return -5;

    final minValue = values.reduce((a, b) => a < b ? a : b);

    return minValue < 0 ? minValue - 1 : -1;
  }

  double _getMaximumY() {
    final values = [
      ..._getPercentageSpots(_firstCandles).map((e) => e.y),
      ..._getPercentageSpots(_secondCandles).map((e) => e.y),
    ];

    if (values.isEmpty) return 5;

    final maxValue = values.reduce((a, b) => a > b ? a : b);

    return maxValue > 0 ? maxValue + 1 : 1;
  }

  LineChartBarData _buildLine(List<FlSpot> spots, Color color) {
    return LineChartBarData(
      spots: spots,
      isCurved: true,
      color: color,
      barWidth: 2.5,
      dotData: const FlDotData(show: false),
    );
  }

  Widget _legend(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(color: Colors.white, fontSize: 12)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final firstChange = _getFinalPercentage(_firstCandles);
    final secondChange = _getFinalPercentage(_secondCandles);

    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: _background,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'Compare Coins',
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: _markets.isEmpty && _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null && (_markets.isEmpty || _firstCandles.isEmpty)
          ? ServerErrorWidget(
              statusCode: _errorStatusCode,
              message: _errorMessage,
              onRetry: _initialize,
            )
          : _markets.isEmpty
          ? EmptyStateWidget(
              title: 'No Coins Available',
              message:
                  'Coin information is currently unavailable. Please try again.',
              buttonText: 'Retry',
              onAction: _initialize,
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Text(
                  'Compare 7-day performance',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Select two coins to compare their price movements.',
                  style: TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 20),

                // Coin selection
                Row(
                  children: [
                    _buildCoinDropdown(
                      label: 'Coin 1',
                      value: _firstSymbol,
                      onChanged: (value) {
                        if (value == null || value == _secondSymbol) {
                          return;
                        }

                        setState(() {
                          _firstSymbol = value;
                        });

                        _loadComparison();
                      },
                    ),
                    const SizedBox(width: 12),
                    _buildCoinDropdown(
                      label: 'Coin 2',
                      value: _secondSymbol,
                      onChanged: (value) {
                        if (value == null || value == _firstSymbol) {
                          return;
                        }

                        setState(() {
                          _secondSymbol = value;
                        });

                        _loadComparison();
                      },
                    ),
                  ],
                ),

                const SizedBox(height: 22),

                if (_isLoading)
                  const SizedBox(
                    height: 280,
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (_errorMessage != null)
                  ServerErrorWidget(
                    statusCode: _errorStatusCode,
                    message: _errorMessage,
                    onRetry: _loadComparison,
                  )
                else ...[
                  // Comparison chart
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: _card,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          '7-Day Price Movement',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          height: 260,
                          child: LineChart(
                            LineChartData(
                              minY: _getMinimumY(),
                              maxY: _getMaximumY(),
                              gridData: FlGridData(
                                show: true,
                                drawVerticalLine: false,
                                getDrawingHorizontalLine: (value) {
                                  return const FlLine(
                                    color: Colors.white10,
                                    strokeWidth: 1,
                                  );
                                },
                              ),
                              borderData: FlBorderData(show: false),
                              titlesData: FlTitlesData(
                                topTitles: const AxisTitles(
                                  sideTitles: SideTitles(showTitles: false),
                                ),
                                rightTitles: const AxisTitles(
                                  sideTitles: SideTitles(showTitles: false),
                                ),
                                bottomTitles: const AxisTitles(
                                  sideTitles: SideTitles(showTitles: false),
                                ),
                                leftTitles: AxisTitles(
                                  sideTitles: SideTitles(
                                    showTitles: true,
                                    reservedSize: 48,
                                    getTitlesWidget: (value, meta) {
                                      return Text(
                                        '${value.toStringAsFixed(1)}%',
                                        style: const TextStyle(
                                          color: Colors.grey,
                                          fontSize: 10,
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ),
                              lineBarsData: [
                                _buildLine(
                                  _getPercentageSpots(_firstCandles),
                                  _yellow,
                                ),
                                _buildLine(
                                  _getPercentageSpots(_secondCandles),
                                  _blue,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _legend(_yellow, _firstSymbol ?? ''),
                            const SizedBox(width: 20),
                            _legend(_blue, _secondSymbol ?? ''),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Final percentage cards below the chart
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      _buildResultCard(
                        _firstSymbol ?? '',
                        firstChange,
                        _yellow,
                      ),
                      const SizedBox(width: 12),
                      _buildResultCard(
                        _secondSymbol ?? '',
                        secondChange,
                        _blue,
                      ),
                    ],
                  ),
                ],
              ],
            ),
    );
  }
}
