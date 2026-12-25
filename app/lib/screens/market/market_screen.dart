import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/market_provider.dart';
import '../../models/market_model.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/server_error_widget.dart';
import '../chart/chart_screen.dart';
import '../compare/compare_screen.dart';
import '../heatmap/heatmap_screen.dart';
import '../whale_trades/whale_trades_screen.dart';

class MarketScreen extends StatefulWidget {
  const MarketScreen({super.key});

  @override
  State<MarketScreen> createState() => _MarketScreenState();
}

class _MarketScreenState extends State<MarketScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _refreshController;

  @override
  void initState() {
    super.initState();

    _refreshController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MarketProvider>().fetchMarkets();
    });
  }

  Future<void> _refreshMarkets() async {
    _refreshController.repeat();

    try {
      await context.read<MarketProvider>().fetchMarkets();
    } finally {
      if (mounted) {
        _refreshController.stop();
        _refreshController.reset();
      }
    }
  }

  @override
  void dispose() {
    _refreshController.dispose();
    super.dispose();
  }

  void _openCompare() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CompareScreen()),
    );
  }

  void _openWhaleTrades() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const WhaleTradesScreen()),
    );
  }

  void _openChart(MarketModel market) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ChartScreen(symbol: market.symbol)),
    );
  }

  void _openHeatmap() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const HeatmapScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF080D18),
      appBar: AppBar(
        backgroundColor: const Color(0xFF080D18),
        title: const Text(
          'COINDITS',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Market Heatmap',
            onPressed: _openHeatmap,
            icon: const Icon(Icons.grid_view_rounded, color: Color(0xFFF0B90B)),
          ),
          IconButton(
            tooltip: 'Whale Trades',
            onPressed: _openWhaleTrades,
            icon: const Icon(Icons.water, color: Color(0xFF0ECB81)),
          ),
          IconButton(
            tooltip: 'Compare Coins',
            onPressed: _openCompare,
            icon: const Icon(
              Icons.compare_arrows_rounded,
              color: Color(0xFF3B82F6),
            ),
          ),
          IconButton(
            tooltip: 'Refresh markets',
            onPressed: _refreshMarkets,
            icon: RotationTransition(
              turns: _refreshController,
              child: const Icon(Icons.refresh_rounded, color: Colors.white),
            ),
          ),
        ],
      ),
      body: Consumer<MarketProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading && provider.markets.isEmpty) {
            return const Center(child: CircularProgressIndicator());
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
              title: 'No Market Data',
              message:
                  'Market information is currently unavailable. Please try again.',
              buttonText: 'Refresh Markets',
              onAction: _refreshMarkets,
            );
          }

          return RefreshIndicator(
            onRefresh: provider.fetchMarkets,
            child: ListView.builder(
              itemCount: provider.markets.length,
              itemBuilder: (context, index) {
                final MarketModel market = provider.markets[index];

                final bool isPositive = market.priceChangePercent >= 0;

                final int priceDirection =
                    provider.priceDirections[market.symbol] ?? 0;

                final Color flashColor = priceDirection > 0
                    ? Colors.green.withValues(alpha: 0.28)
                    : priceDirection < 0
                    ? Colors.red.withValues(alpha: 0.28)
                    : const Color(0xFF151E30);

                return InkWell(
                  onTap: () => _openChart(market),
                  borderRadius: BorderRadius.circular(12),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                    margin: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: flashColor,
                      borderRadius: BorderRadius.circular(12),
                    ),

                    child: Row(
                      children: [
                        Text(
                          '${market.rank}',
                          style: const TextStyle(color: Colors.grey),
                        ),
                        const SizedBox(width: 15),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                market.symbol,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                '24h Change',
                                style: TextStyle(
                                  color: Colors.grey.shade500,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              '\$${market.price}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              '${isPositive ? '+' : ''}${market.priceChangePercent.toStringAsFixed(2)}%',
                              style: TextStyle(
                                color: isPositive
                                    ? Colors.greenAccent
                                    : Colors.redAccent,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(width: 8),
                        const Icon(
                          Icons.chevron_right,
                          color: Colors.grey,
                          size: 20,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
