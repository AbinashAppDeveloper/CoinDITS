
require('dotenv').config();

const express = require('express');
const cors = require('cors');
const http = require('http');

const marketRoutes = require('./routes/marketRoutes');
const OrbitVaultStore = require('./services/OrbitVaultStore');
const secretController = require('./controllers/secretController');

const app = express();
const server = http.createServer(app);

const PORT = process.env.PORT || 3000;

// Initialize OrbitVaultStore
const orbitVaultStore = new OrbitVaultStore(server);

// Middleware
app.use(cors());
app.use(express.json());

// Root endpoint
app.get('/', (req, res) => {
    res.status(200).json({
        success: true,
        message: 'Welcome to Coindits Backend API',
        version: '1.0.0',
    });
});

// Health check
app.get('/api/health', (req, res) => {
    res.status(200).json({
        success: true,
        message: 'Coindits backend is running',
        status: 'healthy',
        timestamp: new Date().toISOString(),
    });
});

// Secret feature - exact assignment endpoint
app.get('/secret', secretController.getSecret);

// Market REST API
app.use('/api', marketRoutes);

// Start HTTP server
server.listen(PORT, () => {
    console.log('================================');
    console.log('🚀 COINDITS BACKEND STARTED');
    console.log(`🌐 Server: http://localhost:${PORT}`);
    console.log(`❤️ Health: http://localhost:${PORT}/api/health`);
    console.log(`📊 Markets: http://localhost:${PORT}/api/markets`);
    console.log(`🔌 WebSocket: ws://localhost:${PORT}/ws`);
    console.log('================================');

    // Start Binance WebSocket service
    orbitVaultStore.initialize();
});

// Graceful shutdown
process.on('SIGINT', () => {
    console.log('\nShutting down Coindits backend...');

    orbitVaultStore.shutdown();

    server.close(() => {
        console.log('Server closed successfully');
        process.exit(0);
    });
});

// Handle server errors
server.on('error', (error) => {
    console.error('Server error:', error.message);
});
