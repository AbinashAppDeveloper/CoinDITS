import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/candle_model.dart';
import '../../providers/chart_provider.dart';

class ChartScreen extends StatefulWidget {
  final String symbol;

  const ChartScreen({super.key, required this.symbol});

  @override
  State<ChartScreen> createState() => _ChartScreenState();
}

class _ChartScreenState extends State<ChartScreen> {
  final List<String> intervals = ['1m', '15m', '1h', '1d'];

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      context.read<ChartProvider>().fetchCandles(
        symbol: widget.symbol,
        interval: '1m',
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF080D18),
      appBar: AppBar(
        backgroundColor: const Color(0xFF080D18),
        title: Text(
          widget.symbol,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Consumer<ChartProvider>(
        builder: (context, provider, child) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Candlestick Chart',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              // Timeframe selector
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: intervals.map((interval) {
                    final selected = provider.selectedInterval == interval;

                    return TextButton(
                      onPressed: selected || provider.isLoading
                          ? null
                          : () => provider.changeInterval(interval),
                      child: Text(
                        interval,
                        style: TextStyle(
                          color: selected
                              ? const Color(0xFFF0B90B)
                              : Colors.white70,
                          fontWeight: selected
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),

              const Divider(color: Colors.white12),

              Expanded(child: _buildChartContent(provider)),
            ],
          );
        },
      ),
    );
  }

  Widget _buildChartContent(ChartProvider provider) {
    if (provider.isLoading && provider.candles.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.errorMessage != null && provider.candles.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              provider.errorMessage!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.redAccent),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () {
                provider.fetchCandles(symbol: widget.symbol);
              },
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (provider.candles.isEmpty) {
      return const Center(
        child: Text(
          'No candle data available',
          style: TextStyle(color: Colors.white70),
        ),
      );
    }

    return Stack(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 20, 8, 30),
          child: SizedBox.expand(
            child: CustomPaint(
              painter: CandlestickPainter(candles: provider.candles),
            ),
          ),
        ),

        if (provider.isLoading)
          const Positioned(
            top: 8,
            right: 16,
            child: SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
      ],
    );
  }
}

class CandlestickPainter extends CustomPainter {
  final List<CandleModel> candles;

  CandlestickPainter({required this.candles});

  static const Color greenColor = Color(0xFF0ECB81);
  static const Color redColor = Color(0xFFF6465D);
  static const Color gridColor = Color(0x22FFFFFF);
  static const double priceAxisWidth = 62;

  String _formatPrice(double price) {
    if (price >= 1000) return price.toStringAsFixed(2);
    if (price >= 1) return price.toStringAsFixed(4);
    return price.toStringAsFixed(6);
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (candles.isEmpty || size.width <= 0 || size.height <= 0) {
      return;
    }

    // Reserve space on the right for price labels.
    final chartWidth = size.width - priceAxisWidth;

    if (chartWidth <= 0) return;

    // Display the latest 60 candles.
    final visibleCandles = candles.length > 60
        ? candles.sublist(candles.length - 60)
        : candles;

    double minPrice = visibleCandles
        .map((candle) => candle.low)
        .reduce(math.min);

    double maxPrice = visibleCandles
        .map((candle) => candle.high)
        .reduce(math.max);

    final priceRange = maxPrice - minPrice;

    if (priceRange == 0) {
      minPrice -= 1;
      maxPrice += 1;
    } else {
      final padding = priceRange * 0.08;
      minPrice -= padding;
      maxPrice += padding;
    }

    final adjustedRange = maxPrice - minPrice;

    double priceToY(double price) {
      return size.height - ((price - minPrice) / adjustedRange) * size.height;
    }

    // Draw horizontal grid lines and right-side price labels.
    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 0.7;

    const gridCount = 5;

    for (int i = 0; i <= gridCount; i++) {
      final y = size.height * i / gridCount;

      final price = maxPrice - (adjustedRange * i / gridCount);

      canvas.drawLine(Offset(0, y), Offset(chartWidth, y), gridPaint);

      final pricePainter = TextPainter(
        text: TextSpan(
          text: _formatPrice(price),
          style: const TextStyle(color: Colors.white70, fontSize: 9),
        ),
        textDirection: TextDirection.ltr,
      );

      pricePainter.layout(maxWidth: priceAxisWidth - 5);

      pricePainter.paint(
        canvas,
        Offset(
          chartWidth + 4,
          (y - pricePainter.height / 2).clamp(
            0.0,
            size.height - pricePainter.height,
          ),
        ),
      );
    }

    // Draw candlesticks.
    final candleSpace = chartWidth / visibleCandles.length;

    final candleWidth = math.max(2.0, math.min(9.0, candleSpace * 0.65));

    final wickPaint = Paint()
      ..strokeWidth = 1.3
      ..strokeCap = StrokeCap.round;

    final bodyPaint = Paint();

    for (int i = 0; i < visibleCandles.length; i++) {
      final candle = visibleCandles[i];

      final isBullish = candle.close >= candle.open;
      final color = isBullish ? greenColor : redColor;

      final x = candleSpace * i + candleSpace / 2;

      final highY = priceToY(candle.high);
      final lowY = priceToY(candle.low);
      final openY = priceToY(candle.open);
      final closeY = priceToY(candle.close);

      wickPaint.color = color;

      canvas.drawLine(Offset(x, highY), Offset(x, lowY), wickPaint);

      final top = math.min(openY, closeY);
      final bottom = math.max(openY, closeY);

      bodyPaint.color = color;

      canvas.drawRect(
        Rect.fromLTWH(
          x - candleWidth / 2,
          top,
          candleWidth,
          math.max(1.5, bottom - top),
        ),
        bodyPaint,
      );
    }

    // Draw current price horizontal line.
    final latestCandle = visibleCandles.last;
    final latestPrice = latestCandle.close;
    final latestY = priceToY(latestPrice);

    final isBullish = latestCandle.close >= latestCandle.open;
    final currentColor = isBullish ? greenColor : redColor;

    final currentLinePaint = Paint()
      ..color = currentColor.withValues(alpha: 0.8)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    canvas.drawLine(
      Offset(0, latestY),
      Offset(chartWidth, latestY),
      currentLinePaint,
    );

    // Current price label on the right.
    final priceLabel = _formatPrice(latestPrice);

    final labelPainter = TextPainter(
      text: TextSpan(
        text: priceLabel,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 9,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    );

    labelPainter.layout(maxWidth: priceAxisWidth - 6);

    final labelHeight = 20.0;
    final labelWidth = labelPainter.width + 8;

    final labelY = (latestY - labelHeight / 2).clamp(
      0.0,
      size.height - labelHeight,
    );

    final labelRect = Rect.fromLTWH(
      chartWidth + 2,
      labelY,
      labelWidth,
      labelHeight,
    );

    final labelPaint = Paint()..color = currentColor;

    canvas.drawRRect(
      RRect.fromRectAndRadius(labelRect, const Radius.circular(3)),
      labelPaint,
    );

    labelPainter.paint(
      canvas,
      Offset(
        labelRect.left + 4,
        labelRect.top + (labelHeight - labelPainter.height) / 2,
      ),
    );
  }

  @override
  bool shouldRepaint(covariant CandlestickPainter oldDelegate) {
    return !identical(oldDelegate.candles, candles);
  }
}
