
const WebSocket = require('ws');
const marketService = require('./marketService');

const BINANCE_STREAM_URL = 'wss://stream.binance.com:9443/stream?streams=';

const INITIAL_RECONNECT_DELAY = 1000;
const MAX_RECONNECT_DELAY = 30000;

class OrbitVaultStore {
    constructor(server) {
        this.server = server;

        // Binance connection
        this.binanceSocket = null;
        this.isConnected = false;

        // Flutter / client connections
        this.clients = new Set();
        this.wss = null;

        // Market information
        this.symbols = [];
        this.intervals = ['1m', '15m', '1h', '1d'];
        this.latestPrices = new Map();

        // Reconnection
        this.reconnectTimer = null;
        this.reconnectDelay = INITIAL_RECONNECT_DELAY;
        this.isShuttingDown = false;
    }

    // Initialize WebSocket server
    initialize() {
        this.wss = new WebSocket.Server({
            server: this.server,
            path: '/ws',
        });

        this.wss.on('connection', (client) => {
            console.log('📱 New Flutter client connected');

            this.clients.add(client);

            // Send initial market snapshot
            this.sendInitialSnapshot(client);

            client.on('close', () => {
                console.log('📱 Flutter client disconnected');
                this.clients.delete(client);
            });

            client.on('error', (error) => {
                console.error('Client WebSocket error:', error.message);
                this.clients.delete(client);
            });
        });

        console.log('🔌 Client WebSocket server initialized');

        // Connect to Binance
        this.connectToBinance();
    }

    // Connect to Binance
    async connectToBinance() {
        if (this.isShuttingDown) return;

        try {
            console.log('🌐 Preparing Binance WebSocket connection...');

            // Get top 30 markets from REST service
            const result = await marketService.getTopMarkets();

            this.symbols = result.markets.map(
                (market) => market.symbol.toLowerCase()
            );

            // Build combined stream URL
            // Subscribe to ticker streams for all top 30 markets.
            const tickerStreams = this.symbols.map(
                (symbol) => `${symbol}@ticker`
            );

            // Subscribe to all four candlestick intervals.
            const klineStreams = this.symbols.flatMap((symbol) =>
                this.intervals.map(
                    (interval) => `${symbol}@kline_${interval}`
                )
            );

            // One combined Binance WebSocket connection.
            const streams = [...tickerStreams, ...klineStreams].join('/');

            const url = `${BINANCE_STREAM_URL}${streams}`;

            console.log(`📊 Subscribing to ${this.symbols.length} market streams`);

            this.binanceSocket = new WebSocket(url);

            this.binanceSocket.on('open', () => {
                this.isConnected = true;
                this.reconnectDelay = INITIAL_RECONNECT_DELAY;

                console.log('✅ Connected to Binance WebSocket');

                this.broadcast({
                    type: 'connection',
                    status: 'connected',
                    message: 'Binance live market connected',
                });
            });

            this.binanceSocket.on('message', (rawMessage) => {
                this.handleBinanceMessage(rawMessage);
            });

            this.binanceSocket.on('close', () => {
                this.isConnected = false;

                console.log('⚠️ Binance WebSocket disconnected');

                this.broadcast({
                    type: 'connection',
                    status: 'disconnected',
                    message: 'Binance connection lost',
                });

                this.scheduleReconnect();
            });

            this.binanceSocket.on('error', (error) => {
                console.error('Binance WebSocket error:', error.message);

                this.isConnected = false;

                // The close event will schedule reconnection.
            });

        } catch (error) {
            console.error('Binance connection failed:', error.message);

            this.scheduleReconnect();
        }
    }

    // Process Binance ticker messages
    // Process Binance ticker and candlestick messages.
    handleBinanceMessage(rawMessage) {
        try {
            const message = JSON.parse(rawMessage.toString());
            const data = message.data;

            if (!data) return;

            // Handle live candlestick updates.
            if (data.e === 'kline' && data.k) {
                const kline = data.k;
                console.log(
                    `📈 LIVE KLINE: ${data.s} | ${kline.i} | Price: ${kline.c}`
                );
                const candleData = {
                    symbol: data.s,
                    interval: kline.i,
                    openTime: kline.t,
                    open: kline.o,
                    high: kline.h,
                    low: kline.l,
                    close: kline.c,
                    volume: kline.v,
                    closeTime: kline.T,
                    isClosed: kline.x,
                };

                this.broadcast({
                    type: 'kline',
                    data: candleData,
                });

                return;
            }

            // Handle live ticker updates.
            if (!data.s || data.e !== '24hrTicker') return;

            const marketData = {
                symbol: data.s,
                price: data.c,
                priceChange: data.p,
                priceChangePercent: data.P,
                highPrice: data.h,
                lowPrice: data.l,
                volume: data.v,
                quoteVolume: data.q,
                weightedAvgPrice: data.w,
                eventTime: data.E,
            };

            this.latestPrices.set(data.s, marketData);

            this.broadcast({
                type: 'ticker',
                data: marketData,
            });

        } catch (error) {
            console.error(
                'Error processing Binance message:',
                error.message
            );
        }
    }

    // Send initial market snapshot
    async sendInitialSnapshot(client) {
        try {
            const result = await marketService.getTopMarkets();

            const markets = result.markets.map((market) => {
                return (
                    this.latestPrices.get(market.symbol) || market
                );
            });

            this.sendToClient(client, {
                type: 'market_snapshot',
                data: markets,
            });

        } catch (error) {
            console.error('Snapshot error:', error.message);
        }
    }

    // Send message to one client
    sendToClient(client, message) {
        if (client.readyState === WebSocket.OPEN) {
            client.send(JSON.stringify(message));
        }
    }

    // Broadcast message to all connected clients
    broadcast(message) {
        const payload = JSON.stringify(message);

        this.clients.forEach((client) => {
            if (client.readyState === WebSocket.OPEN) {
                client.send(payload);
            } else if (
                client.readyState === WebSocket.CLOSED ||
                client.readyState === WebSocket.CLOSING
            ) {
                this.clients.delete(client);
            }
        });
    }

    // Automatic reconnection
    scheduleReconnect() {
        if (this.isShuttingDown || this.reconnectTimer) return;

        console.log(
            `🔄 Reconnecting in ${this.reconnectDelay / 1000} seconds...`
        );

        this.reconnectTimer = setTimeout(() => {
            this.reconnectTimer = null;

            this.connectToBinance();

        }, this.reconnectDelay);

        this.reconnectDelay = Math.min(
            this.reconnectDelay * 2,
            MAX_RECONNECT_DELAY
        );
    }

    // Shutdown connections safely
    shutdown() {
        console.log('🛑 Shutting down OrbitVaultStore');

        this.isShuttingDown = true;

        if (this.reconnectTimer) {
            clearTimeout(this.reconnectTimer);
            this.reconnectTimer = null;
        }

        if (this.binanceSocket) {
            this.binanceSocket.removeAllListeners();
            this.binanceSocket.close();
            this.binanceSocket = null;
        }

        if (this.wss) {
            this.wss.clients.forEach((client) => {
                client.close();
            });

            this.wss.close();
        }

        this.clients.clear();
        this.isConnected = false;
    }
}

module.exports = OrbitVaultStore;
