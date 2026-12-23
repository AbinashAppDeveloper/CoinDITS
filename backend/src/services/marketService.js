
const binanceApi = require('../config/binance');

// Cache configuration
const CACHE_DURATION = 5000;

let marketCache = {
  data: null,
  updatedAt: null,
  expiresAt: 0,
};

// Separate cache for candlestick data
const klineCache = new Map();

class MarketService {
  async getTopMarkets() {
    // Return cached data if available
    if (marketCache.data && Date.now() < marketCache.expiresAt) {
      console.log('📦 Returning cached market data');

      return {
        markets: marketCache.data,
        cached: true,
        updatedAt: marketCache.updatedAt,
      };
    }

    console.log('🌐 Fetching market data from Binance...');

    const response = await binanceApi.get('/ticker/24hr');
    const tickerData = response.data;

    const usdtPairs = tickerData.filter((item) =>
      item.symbol.endsWith('USDT')
    );

    const sortedMarkets = usdtPairs.sort(
      (a, b) => Number(b.quoteVolume) - Number(a.quoteVolume)
    );

    const topMarkets = sortedMarkets.slice(0, 30).map((item, index) => ({
      rank: index + 1,
      symbol: item.symbol,
      price: item.lastPrice,
      priceChange: item.priceChange,
      priceChangePercent: item.priceChangePercent,
      highPrice: item.highPrice,
      lowPrice: item.lowPrice,
      volume: item.volume,
      quoteVolume: item.quoteVolume,
      weightedAvgPrice: item.weightedAvgPrice,
      openPrice: item.openPrice,
      prevClosePrice: item.prevClosePrice,
      lastQty: item.lastQty,
      count: item.count,
    }));

    const updatedAt = new Date().toISOString();

    marketCache = {
      data: topMarkets,
      updatedAt,
      expiresAt: Date.now() + CACHE_DURATION,
    };

    console.log(`✅ Successfully fetched ${topMarkets.length} markets`);

    return {
      markets: topMarkets,
      cached: false,
      updatedAt,
    };
  }

  // Fetch candlestick data from Binance
  async getKlines(symbol, interval, limit) {
    const cacheKey = `${symbol}_${interval}_${limit}`;

    // Return cached candles if available
    const cached = klineCache.get(cacheKey);

    if (cached && Date.now() < cached.expiresAt) {
      console.log(`📦 Returning cached candles: ${cacheKey}`);
      return {
        candles: cached.data,
        cached: true,
      };
    }

    console.log(`🌐 Fetching ${symbol} ${interval} candles...`);

    const response = await binanceApi.get('/klines', {
      params: {
        symbol,
        interval,
        limit,
      },
    });

    const candles = response.data.map((item) => ({
      openTime: item[0],
      open: Number(item[1]),
      high: Number(item[2]),
      low: Number(item[3]),
      close: Number(item[4]),
      volume: Number(item[5]),
      closeTime: item[6],
      quoteVolume: Number(item[7]),
      trades: Number(item[8]),
      takerBuyBaseVolume: Number(item[9]),
      takerBuyQuoteVolume: Number(item[10]),
    }));

    klineCache.set(cacheKey, {
      data: candles,
      expiresAt: Date.now() + CACHE_DURATION,
    });

    return {
      candles,
      cached: false,
    };
  }
}

module.exports = new MarketService();
