# COINDITS – Live Cryptocurrency Market App

A real-time cryptocurrency market tracking application built using **Flutter** and **Node.js**, integrated with the Binance Public Spot API.

Coindits provides live cryptocurrency prices, interactive candlestick charts, a market heatmap, whale trade monitoring, and coin comparison.

## Project Structure

```text
CoinDITS/
│
├── app/                  # Flutter mobile application
│   ├── assets/
│   ├── lib/
│   │   ├── config/
│   │   ├── models/
│   │   ├── providers/
│   │   ├── services/
│   │   ├── screens/
│   │   ├── widgets/
│   │   └── utils/
│   └── pubspec.yaml
│
├── backend/              # Node.js backend
│   ├── src/
│   │   ├── config/
│   │   ├── controllers/
│   │   ├── routes/
│   │   └── services/
│   ├── package.json
│   └── .env
│
└── README.md
```

## Features

### 1. Live Cryptocurrency Market
- Displays the top 30 USDT trading pairs based on 24-hour trading volume.
- Live price updates using WebSocket.
- Green and red price-change indicators.
- Automatic WebSocket reconnection.

### 2. Candlestick Chart
- Interactive cryptocurrency price charts.
- Supported intervals:
  - 1 minute
  - 15 minutes
  - 1 hour
  - 1 day
- Live updates to the latest candle.

### 3. Market Heatmap
- Displays the top 30 cryptocurrencies.
- Tile sizes represent 24-hour trading volume.
- Tile colors represent 24-hour price changes.

### 4. Whale Trades
- Monitors large trades on BTC, ETH, and SOL.
- Displays trades above $100,000.
- Shows trading pair, buy/sell direction, USD value, quantity, price, and timestamp.

### 5. Compare Coins
- Select two cryptocurrencies.
- Compare their 7-day price movements on one chart.
- Displays percentage changes relative to the starting price.
- Uses separate chart colors for each cryptocurrency.

### 6. Secret Feature
- Implements repeating-key XOR decryption.
- Decodes the Base64-encoded payload using the provided XOR key.
- Exposes the decoded message through the backend endpoint.

## Technology Stack

### Frontend – Flutter
- Flutter and Dart
- Provider – State management
- Dio – REST API integration
- WebSocket Channel – Real-time communication
- FL Chart – Chart visualization
- Lottie – Animations
- Connectivity Plus – Network connectivity monitoring
- Internet Connection Checker Plus – Internet availability checking

### Backend – Node.js
- Node.js
- Express.js
- Axios – Binance REST API integration
- WebSocket – Real-time communication
- CORS
- dotenv
- Nodemon – Development server

### External API
- Binance Public Spot API

No Binance API key is required.

## Architecture

```text
Flutter Application
       |
       | REST API
       | WebSocket
       |
Node.js Backend
       |
       | REST API requests
       | Single upstream WebSocket connection
       |
Binance Public Spot API
```

The Flutter application communicates only with the Node.js backend. The backend retrieves market data and manages the Binance WebSocket connection before broadcasting updates to connected Flutter clients.

## Prerequisites

Install the following:

- Flutter SDK
- Dart SDK
- Android Studio or VS Code
- Node.js and npm
- Android Emulator or physical Android device

## Backend Setup

Navigate to the backend directory:

```bash
cd backend
```

Install dependencies:

```bash
npm install
```

Start the development server:

```bash
npm run dev
```

Or start normally:

```bash
npm start
```

The backend runs on port `3000` by default.

### Backend Endpoints

| Endpoint | Description |
|---|---|
| `GET /` | Backend welcome message |
| `GET /api/health` | Backend health check |
| `GET /api/markets` | Top 30 cryptocurrency markets |
| `GET /api/klines` | Candlestick chart data |
| `GET /secret` | Secret feature endpoint |
| `WS /ws` | Real-time market updates |

## Flutter Setup

Navigate to the Flutter application:

```bash
cd app
```

Install dependencies:

```bash
flutter pub get
```

### Configure Backend URL

Update the `AppConfig` file at:

`app/lib/config/app_config.dart`

For Android Emulator:

```dart
static const String baseUrl =
    'http://10.0.2.2:3000/api';

static const String wsUrl =
    'ws://10.0.2.2:3000/ws';
```

For a physical Android device connected to the same Wi-Fi network as the development computer:

```dart
static const String baseUrl =
    'http://YOUR_COMPUTER_IP:3000/api';

static const String wsUrl =
    'ws://YOUR_COMPUTER_IP:3000/ws';
```

Replace `YOUR_COMPUTER_IP` with the computer's local IPv4 address.

For production, use your deployed backend's HTTPS and secure WebSocket URLs.

### Run Flutter Application

```bash
flutter run
```

## Build APK

To generate a release APK:

```bash
flutter clean
flutter pub get
flutter build apk --release
```

Generated APK location:

```text
app/build/app/outputs/flutter-apk/app-release.apk
```

## Network Configuration

For physical device testing:

- Connect the computer and Android phone to the same Wi-Fi.
- Start the Node.js backend.
- Allow backend port `3000` through the computer's firewall.
- Configure the Flutter application with the computer's local IP address.

The backend must remain running while using the locally connected APK.

## Error Handling

The application includes:

- Loading states while fetching API data.
- Empty states when no data is available.
- API error handling with HTTP status codes.
- Network connectivity monitoring.
- Offline screen with retry functionality.
- Automatic WebSocket reconnection.
- Stale data preservation during failed refreshes where available.

## Future Improvements

- Deploy the backend to a cloud server.
- Add secure HTTPS and WSS communication.
- Introduce user watchlists and favorite coins.
- Add price alerts and notifications.
- Improve chart indicators and technical analysis.
- Add automated backend and Flutter tests.
- Improve production logging and monitoring.

## Author

**Coindits – Cryptocurrency Market Tracking Application**

Developed as a Flutter and Node.js technical assignment.

---

**Note:** This project uses the Binance Public Spot API. Market availability and data updates depend on the Binance API and network connectivity.