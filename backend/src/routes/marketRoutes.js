const express = require('express');
const router = express.Router();

const marketController = require('../controllers/marketController');
const secretController = require('../controllers/secretController');

// GET /api/markets
router.get('/markets', (req, res) =>
    marketController.getMarkets(req, res)
);

// GET /api/klines
router.get('/klines', (req, res) =>
    marketController.getKlines(req, res)
);

// GET /api/secret
router.get('/secret', secretController.getSecret);

module.exports = router;