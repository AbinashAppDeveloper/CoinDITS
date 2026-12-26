# CoinDITS – Live Cryptocurrency Market App

A real-time cryptocurrency market tracking application built using **Flutter** and **Node.js**, integrated with the **Binance Public Spot API**.

CoinDITS provides live cryptocurrency prices, interactive candlestick charts, a market heatmap, whale trade monitoring, and a seven-day coin comparison feature.

## 1. Features

### Live Cryptocurrency Market
- Displays the top 30 USDT trading pairs based on 24-hour trading volume.
- Shows live cryptocurrency prices and 24-hour price changes.
- Uses WebSocket updates for real-time market data.
- Provides visual price movement indicators.
- Handles WebSocket disconnection and reconnection.

### Candlestick Charts
- Interactive cryptocurrency candlestick charts.
- Supports multiple intervals:
  - 1 minute (1m)
  - 15 minutes (15m)
  - 1 hour (1h)
  - 1 day (1d)
- Fetches historical candle data through the backend.
- Updates the latest candle using live WebSocket data.

### Market Heatmap
- Displays the top 30 cryptocurrencies.
- Tile sizes represent relative 24-hour trading volume.
- Green and red colors represent positive and negative price changes.

### Whale Trade Monitoring
- Monitors large cryptocurrency transactions.
- Filters individual trades with a value greater than $100,000.
- Tracks BTC, ETH, and SOL trading pairs.
- Displays trading pair, buy/sell direction, USD value, and trade time.
- Receives live trade updates through WebSocket.

### Seven-Day Coin Comparison
- Allows users to select two cryptocurrencies.
- Compares their historical price movements over seven days.
- Displays both coins on a single comparison chart.
- Calculates percentage changes relative to the starting price.
- Uses separate chart colors for easy comparison.
- Displays the final percentage change for both coins.

### Secret Feature
- Implements the assignment's encrypted feature using Base64 decoding and repeating-key XOR.
- Decodes the provided encrypted instruction.
- Implements the requested seven-day coin comparison functionality.

**Note:** Base64 and repeating-key XOR are used for the assignment's decoding requirement. They are not suitable for protecting sensitive information or production encryption.

### Error and Network Handling
- Centralized API error handling.
- Loading, error, and empty-state UI handling.
- Network connectivity monitoring.
- WebSocket connection status handling.
- Safe Provider disposal and asynchronous request handling.

---

## 2. Technology Stack

### Frontend – Flutter

| Package | Purpose |
|---|---|
| Flutter | Cross-platform mobile application development |
| provider | State management |
| dio | REST API communication |
| web_socket_channel | Real-time WebSocket communication |
| fl_chart | Candlestick and comparison charts |
| lottie | Animations |
| connectivity_plus | Network connectivity status |
| internet_connection_checker_plus | Internet availability checking |
| cupertino_icons | iOS-style icons |

### Development Dependencies

| Package | Purpose |
|---|---|
| flutter_test | Widget and application testing |
| flutter_lints | Code quality and lint rules |
| flutter_launcher_icons | Application launcher icon generation |
| flutter_native_splash | Native splash screen generation |

### Backend – Node.js

- Node.js
- Express.js
- Binance Public Spot REST API
- Binance WebSocket Streams
- Server-side caching
- WebSocket server for Flutter live updates

---

## 3. Project Structure

```text
CoinDITS/
│
├── app/
│   ├── android/
│   ├── ios/
│   ├── assets/
│   │   ├── animations/
│   │   └── icon/
│   ├── lib/
│   │   ├── config/
│   │   ├── models/
│   │   ├── providers/
│   │   ├── services/
│   │   ├── screens/
│   │   │   ├── home/
│   │   │   ├── market/
│   │   │   ├── chart/
│   │   │   ├── heatmap/
│   │   │   ├── whale_trades/
│   │   │   └── compare/
│   │   ├── widgets/
│   │   ├── utils/
│   │   └── main.dart
│   ├── pubspec.yaml
│   └── test/
│
├── backend/
│   ├── src/
│   │   ├── controllers/
│   │   ├── routes/
│   │   ├── services/
│   │   └── ...
│   ├── package.json
│   └── ...
│
├── .gitignore
└── README.md
```

---

## 4. Application Architecture

The Flutter application communicates with the Node.js backend. The backend communicates with Binance to retrieve cryptocurrency market data.

```text
Flutter Application
        |
        | REST API / WebSocket
        |
        v
Node.js Backend
        |
        | REST API / WebSocket
        |
        v
Binance Public Spot API
```

### REST API
- Retrieves market information.
- Fetches historical candlestick data.
- Uses backend caching to reduce repeated requests to Binance.

### WebSocket
- Maintains a shared upstream Binance WebSocket connection in the backend.
- Broadcasts market ticker updates to connected Flutter clients.
- Broadcasts live candlestick updates.
- Broadcasts qualifying whale trades.
- Handles reconnection when the upstream connection is interrupted.

**Important:** The Flutter application does not communicate directly with Binance. All market data is accessed through the Node.js backend.

---

## 5. Setup Instructions

### Prerequisites

Install the following tools:

- Flutter SDK
- Dart SDK
- Android Studio or VS Code
- Android Emulator or Android Device
- Node.js and npm
- Git

### Step 1: Clone the Repository

```bash
git clone https://github.com/AbinashAppDeveloper/CoinDITS.git

cd CoinDITS
```

### Step 2: Setup the Backend

Open a terminal:

```bash
cd backend
npm install
```

Start the backend using the development script configured in `backend/package.json`:

```bash
npm run dev
```

The backend runs on port **3000**, according to the application configuration.

### Step 3: Setup the Flutter Application

Open another terminal:

```bash
cd app
flutter pub get
```

### Step 4: Configure Backend URLs

The backend URLs are configured in:

`app/lib/config/app_theme.dart`

For Android Emulator:

```dart
class AppConfig {
  static const String baseUrl = 'http://10.0.2.2:3000/api';

  static const String wsUrl = 'ws://10.0.2.2:3000/ws';
}
```

For a physical Android device, replace `10.0.2.2` with your computer's local IP address. Both devices must be connected to the same Wi-Fi network, and the backend must be accessible from the device.

For production, configure publicly hosted HTTPS and WSS endpoints.

### Step 5: Run the Flutter Application

```bash
flutter run
```

### Step 6: Build Release APK

```bash
flutter build apk --release
```

The generated APK is available at:

```text
app/build/app/outputs/flutter-apk/app-release.apk
```

---

## 6. Backend API Endpoints

| Method | Endpoint | Description |
|---|---|---|
| GET | `/api/health` | Backend health check |
| GET | `/api/markets` | Retrieves cryptocurrency market data |
| GET | `/api/klines` | Retrieves historical candlestick data |
| GET | `/secret` | Assignment secret-feature endpoint, if configured |
| WS | `/ws` | Real-time market, candle, and whale-trade updates |

### Example Candlestick Request

```text
GET /api/klines?symbol=BTCUSDT&interval=1m&limit=100
```

### Example WebSocket URL

```text
ws://localhost:3000/ws
```

---

## 7. State Management

The application uses the Provider package for state management.

Main providers include:

- **MarketProvider:** Manages cryptocurrency market information and live market data.
- **ChartProvider:** Manages candlestick data, selected trading pairs, chart intervals, WebSocket updates, and whale trades.

API communication is centralized through the service layer using Dio.

---

## 8. Improvements with More Development Time

The following improvements could be considered in future versions:

1. Add user authentication and personalized watchlists.
2. Add push notifications for price alerts and major market movements.
3. Introduce persistent backend caching using Redis.
4. Add more technical indicators such as RSI, MACD, and moving averages.
5. Improve automated unit, widget, and integration test coverage.
6. Add production monitoring and structured logging.
7. Deploy the backend using HTTPS/WSS with production-ready infrastructure.
8. Optimize WebSocket subscriptions when the top 30 market rankings change.
9. Add pagination and additional historical chart ranges.

---

## 9. Assignment Requirements

| Requirement | Implementation |
|---|---|
| Flutter application | Implemented |
| Node.js backend | Implemented |
| Binance Public Spot API | Integrated |
| Top 30 USDT market pairs | Implemented |
| Live market updates | Implemented |
| Candlestick chart | Implemented |
| Market heatmap | Implemented |
| Whale trade monitoring | Implemented |
| Secret encrypted feature | Implemented |
| Seven-day coin comparison | Implemented |
| Error and empty-state handling | Improved |
| WebSocket reconnection handling | Implemented |
| README documentation | Included |

---

## 10. Repository

**GitHub:**  
https://github.com/AbinashAppDeveloper/CoinDITS

The repository contains the complete Flutter application, Node.js backend, and project documentation.

---

## 11. Data Source

Market information is obtained from the Binance Public Spot API.

https://developers.binance.com/docs/binance-spot-api-docs

**Disclaimer:** CoinDITS is a cryptocurrency market tracking application developed for technical demonstration purposes. It does not provide financial or investment advice.

