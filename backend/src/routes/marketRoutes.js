
const express = require('express');
const router = express.Router();

const marketController = require('../controllers/marketController');

// GET /api/markets
router.get('/markets', (req, res) =>
    marketController.getMarkets(req, res)
);

// GET /api/klines?symbol=BTCUSDT&interval=1m&limit=100
router.get('/klines', (req, res) =>
    marketController.getKlines(req, res)
);

module.exports = router;
