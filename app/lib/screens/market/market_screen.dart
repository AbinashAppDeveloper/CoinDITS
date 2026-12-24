import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/market_provider.dart';
import '../../models/market_model.dart';
import '../chart/chart_screen.dart';
import '../heatmap/heatmap_screen.dart';
import '../whale_trades/whale_trades_screen.dart';

class MarketScreen extends StatefulWidget {
  const MarketScreen({super.key});

  @override
  State<MarketScreen> createState() => _MarketScreenState();
}

class _MarketScreenState extends State<MarketScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MarketProvider>().fetchMarkets();
    });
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
            tooltip: 'Refresh markets',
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
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.errorMessage != null && provider.markets.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    provider.errorMessage!,
                    style: const TextStyle(color: Colors.red),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 15),
                  ElevatedButton(
                    onPressed: provider.fetchMarkets,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (provider.markets.isEmpty) {
            return const Center(
              child: Text(
                'No market data available',
                style: TextStyle(color: Colors.white),
              ),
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
