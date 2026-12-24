
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/app_theme.dart';
import '../../models/whale_trade_model.dart';
import '../../providers/chart_provider.dart';

class WhaleTradesScreen extends StatelessWidget {
  const WhaleTradesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppTheme.backgroundColor,
        title: const Row(
          children: [
            Icon(
              Icons.water,
              color: AppTheme.primaryColor,
            ),
            SizedBox(width: 10),
            Text(
              'Whale Trades',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
      body: Consumer<ChartProvider>(
        builder: (context, provider, child) {
          final trades = provider.whaleTrades;

          return Column(
            children: [
              _buildHeader(trades.length),

              Expanded(
                child: trades.isEmpty
                    ? _buildEmptyState()
                    : RefreshIndicator(
                        color: AppTheme.primaryColor,
                        onRefresh: () async {
                          // Trades arrive automatically through WebSocket.
                          await Future.delayed(
                            const Duration(milliseconds: 400),
                          );
                        },
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: trades.length,
                          itemBuilder: (context, index) {
                            return _WhaleTradeCard(
                              trade: trades[index],
                            );
                          },
                        ),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHeader(int count) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.06),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.waves,
              color: AppTheme.primaryColor,
              size: 25,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Large Transactions',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'BTC • ETH • SOL',
                  style: TextStyle(
                    color: AppTheme.secondaryTextColor,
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
                '$count',
                style: const TextStyle(
                  color: AppTheme.primaryColor,
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Text(
                'LIVE TRADES',
                style: TextStyle(
                  color: AppTheme.secondaryTextColor,
                  fontSize: 9,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.hourglass_empty_rounded,
              size: 55,
              color: Colors.white.withValues(alpha: 0.35),
            ),
            const SizedBox(height: 16),
            const Text(
              'Waiting for Whale Trades',
              style: TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Large BTC, ETH and SOL trades above \$100,000 '
              'will appear here automatically.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppTheme.secondaryTextColor,
                fontSize: 13,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 18),
            const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.circle,
                  color: AppTheme.positiveColor,
                  size: 9,
                ),
                SizedBox(width: 7),
                Text(
                  'Listening for live trades',
                  style: TextStyle(
                    color: AppTheme.positiveColor,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _WhaleTradeCard extends StatelessWidget {
  final WhaleTradeModel trade;

  const _WhaleTradeCard({
    required this.trade,
  });

  @override
  Widget build(BuildContext context) {
    final bool isBuy = trade.side.toUpperCase() == 'BUY';

    final Color sideColor = isBuy
        ? AppTheme.positiveColor
        : AppTheme.negativeColor;

    final date = DateTime.fromMillisecondsSinceEpoch(
      trade.timestamp,
    );

    final time = _formatTime(date);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: sideColor.withValues(alpha: 0.25),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: sideColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  isBuy
                      ? Icons.south_west_rounded
                      : Icons.north_east_rounded,
                  color: sideColor,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      trade.symbol,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      time,
                      style: const TextStyle(
                        color: AppTheme.secondaryTextColor,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: sideColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(7),
                ),
                child: Text(
                  trade.side.toUpperCase(),
                  style: TextStyle(
                    color: sideColor,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          const Divider(
            color: Color(0xFF303842),
            height: 1,
          ),

          const SizedBox(height: 14),

          Row(
            children: [
              Expanded(
                child: _TradeDetail(
                  label: 'TRADE VALUE',
                  value: '\$${_formatAmount(trade.usdValue)}',
                  valueColor: AppTheme.primaryColor,
                ),
              ),
              Expanded(
                child: _TradeDetail(
                  label: 'PRICE',
                  value: '\$${_formatAmount(trade.price)}',
                ),
              ),
              Expanded(
                child: _TradeDetail(
                  label: 'QUANTITY',
                  value: _formatAmount(trade.quantity),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static String _formatTime(DateTime date) {
    final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final minute = date.minute.toString().padLeft(2, '0');
    final second = date.second.toString().padLeft(2, '0');
    final period = date.hour >= 12 ? 'PM' : 'AM';

    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year} • $hour:$minute:$second $period';
  }
}

class _TradeDetail extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _TradeDetail({
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppTheme.secondaryTextColor,
            fontSize: 9,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: valueColor ?? Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

String _formatAmount(double value) {
  if (value >= 1000000) {
    return '${(value / 1000000).toStringAsFixed(2)}M';
  }

  if (value >= 1000) {
    return '${(value / 1000).toStringAsFixed(2)}K';
  }

  return value.toStringAsFixed(2);
}
