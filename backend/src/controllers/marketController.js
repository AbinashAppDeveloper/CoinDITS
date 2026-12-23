
const marketService = require('../services/marketService');

class MarketController {
  async getMarkets(req, res) {
    try {
      const result = await marketService.getTopMarkets();

      return res.status(200).json({
        success: true,
        message: 'Top 30 USDT markets fetched successfully',
        total: result.markets.length,
        cached: result.cached,
        updatedAt: result.updatedAt,
        data: result.markets,
      });
    } catch (error) {
      console.error(
        'Market API Error:',
        error.response?.data || error.message
      );

      return res.status(502).json({
        success: false,
        message: 'Unable to fetch cryptocurrency market data',
        error: 'MARKET_DATA_UNAVAILABLE',
      });
    }
  }

  // Get candlestick data
  async getKlines(req, res) {
    try {
      const symbol = (req.query.symbol || '').toUpperCase();
      const interval = req.query.interval || '1m';
      const limit = Number(req.query.limit || 100);

      // Validate symbol
      if (!/^[A-Z0-9]{5,20}$/.test(symbol)) {
        return res.status(400).json({
          success: false,
          message: 'Invalid trading pair symbol',
        });
      }

      // Validate interval
      const allowedIntervals = ['1m', '15m', '1h', '1d'];

      if (!allowedIntervals.includes(interval)) {
        return res.status(400).json({
          success: false,
          message: 'Invalid interval. Allowed: 1m, 15m, 1h, 1d',
        });
      }

      // Validate limit
      if (!Number.isInteger(limit) || limit < 1 || limit > 500) {
        return res.status(400).json({
          success: false,
          message: 'Limit must be between 1 and 500',
        });
      }

      const result = await marketService.getKlines(
        symbol,
        interval,
        limit
      );

      return res.status(200).json({
        success: true,
        message: 'Candlestick data fetched successfully',
        symbol,
        interval,
        total: result.candles.length,
        cached: result.cached,
        data: result.candles,
      });
    } catch (error) {
      console.error(
        'Kline API Error:',
        error.response?.data || error.message
      );

      return res.status(502).json({
        success: false,
        message: 'Unable to fetch candlestick data',
        error: 'KLINE_DATA_UNAVAILABLE',
      });
    }
  }
}

module.exports = new MarketController();
