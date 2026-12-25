import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/market_model.dart';
import '../../providers/market_provider.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/server_error_widget.dart';

class HeatmapScreen extends StatefulWidget {
  const HeatmapScreen({super.key});

  @override
  State<HeatmapScreen> createState() => _HeatmapScreenState();
}

class _HeatmapScreenState extends State<HeatmapScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MarketProvider>().fetchMarkets();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B0E11),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B0E11),
        title: const Text(
          'Market Heatmap',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: () {
              context.read<MarketProvider>().fetchMarkets();
            },
            icon: const Icon(Icons.refresh, color: Colors.white),
          ),
        ],
      ),
      body: Consumer<MarketProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading && provider.markets.isEmpty) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFFF0B90B)),
            );
          }

          if (provider.errorMessage != null && provider.markets.isEmpty) {
            return ServerErrorWidget(
              statusCode: provider.errorStatusCode,
              message: provider.errorMessage,
              onRetry: provider.fetchMarkets,
            );
          }
          if (provider.markets.isEmpty) {
            return EmptyStateWidget(
              title: 'No Heatmap Data',
              message: 'Market data is unavailable. Refresh to try again.',
              buttonText: 'Refresh',
              onAction: provider.fetchMarkets,
            );
          }

          final markets = [...provider.markets]
            ..sort((a, b) => b.quoteVolume.compareTo(a.quoteVolume));

          return RefreshIndicator(
            color: const Color(0xFFF0B90B),
            onRefresh: provider.fetchMarkets,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Text(
                  'Top 30 USDT Pairs',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Tile size represents 24h trading volume',
                  style: TextStyle(color: Colors.white54, fontSize: 12),
                ),
                const SizedBox(height: 16),

                SizedBox(
                  height: 540,
                  width: double.infinity,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      return _buildTreemap(
                        markets,
                        constraints.maxWidth,
                        constraints.maxHeight,
                      );
                    },
                  ),
                ),

                const SizedBox(height: 20),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _LegendItem(color: Color(0xFF0ECB81), label: 'Positive'),
                    SizedBox(width: 24),
                    _LegendItem(color: Color(0xFFF6465D), label: 'Negative'),
                  ],
                ),
                const SizedBox(height: 12),
                const Center(
                  child: Text(
                    '24-hour price change',
                    style: TextStyle(color: Colors.white38, fontSize: 11),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildTreemap(List<MarketModel> markets, double width, double height) {
    if (markets.isEmpty) {
      return const SizedBox.shrink();
    }

    if (markets.length == 1) {
      return _HeatmapTile(market: markets.first);
    }

    // Split markets into two groups with approximately equal volume.
    final totalVolume = markets.fold<double>(
      0,
      (sum, market) => sum + _weight(market),
    );

    double currentVolume = 0;
    int splitIndex = 0;

    for (int i = 0; i < markets.length - 1; i++) {
      currentVolume += _weight(markets[i]);

      if (currentVolume >= totalVolume / 2) {
        splitIndex = i + 1;
        break;
      }
    }

    if (splitIndex == 0) {
      splitIndex = markets.length ~/ 2;
    }

    final firstGroup = markets.sublist(0, splitIndex);
    final secondGroup = markets.sublist(splitIndex);

    final firstVolume = firstGroup.fold<double>(
      0,
      (sum, market) => sum + _weight(market),
    );

    final secondVolume = secondGroup.fold<double>(
      0,
      (sum, market) => sum + _weight(market),
    );

    final firstFlex = (firstVolume / totalVolume * 10000).round().clamp(
      1,
      10000,
    );

    final secondFlex = (secondVolume / totalVolume * 10000).round().clamp(
      1,
      10000,
    );

    // Split along the longer dimension.
    if (width >= height) {
      return Row(
        children: [
          Expanded(
            flex: firstFlex,
            child: _buildTreemap(
              firstGroup,
              width * firstVolume / totalVolume,
              height,
            ),
          ),
          const SizedBox(width: 3),
          Expanded(
            flex: secondFlex,
            child: _buildTreemap(
              secondGroup,
              width * secondVolume / totalVolume,
              height,
            ),
          ),
        ],
      );
    }

    return Column(
      children: [
        Expanded(
          flex: firstFlex,
          child: _buildTreemap(
            firstGroup,
            width,
            height * firstVolume / totalVolume,
          ),
        ),
        const SizedBox(height: 3),
        Expanded(
          flex: secondFlex,
          child: _buildTreemap(
            secondGroup,
            width,
            height * secondVolume / totalVolume,
          ),
        ),
      ],
    );
  }

  double _weight(MarketModel market) {
    return market.quoteVolume > 0 ? market.quoteVolume : 1;
  }
}

class _HeatmapTile extends StatelessWidget {
  final MarketModel market;

  const _HeatmapTile({required this.market});

  @override
  Widget build(BuildContext context) {
    final change = market.priceChangePercent;
    final isPositive = change >= 0;
    final magnitude = change.abs();

    // Stronger price movements get stronger colors.
    final intensity = (magnitude / 15).clamp(0.0, 1.0);

    final baseColor = isPositive
        ? const Color(0xFF064E3B)
        : const Color(0xFF7F1D1D);

    final strongColor = isPositive
        ? const Color(0xFF0ECB81)
        : const Color(0xFFF6465D);

    final tileColor = Color.lerp(
      baseColor,
      strongColor,
      0.45 + (intensity * 0.55),
    )!;

    final symbol = market.symbol.replaceAll('USDT', '');

    return AnimatedContainer(
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeInOut,
      margin: const EdgeInsets.all(1),
      decoration: BoxDecoration(
        color: tileColor,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.08),
          width: 0.5,
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final height = constraints.maxHeight;

          final isVerySmall = width < 48 || height < 42;
          final isSmall = width < 85 || height < 65;

          final showPercentage = !isVerySmall && width >= 55 && height >= 48;

          final symbolFontSize = isSmall ? 10.0 : 15.0;
          final percentageFontSize = isSmall ? 9.0 : 12.0;

          return Center(
            child: Padding(
              padding: const EdgeInsets.all(3),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      symbol,
                      maxLines: 1,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: symbolFontSize,
                        fontWeight: FontWeight.bold,
                        shadows: const [
                          Shadow(color: Colors.black26, blurRadius: 3),
                        ],
                      ),
                    ),

                    if (showPercentage) ...[
                      const SizedBox(height: 4),
                      Text(
                        '${isPositive ? '+' : ''}'
                        '${change.toStringAsFixed(2)}%',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: percentageFontSize,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendItem({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 12),
        ),
      ],
    );
  }
}
