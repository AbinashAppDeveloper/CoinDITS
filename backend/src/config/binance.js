
const axios = require('axios');

const binanceApi = axios.create({
  baseURL: 'https://api.binance.com/api/v3',
  timeout: 15000,
  headers: {
    'Content-Type': 'application/json',
  },
});

module.exports = binanceApi;
