# 🚀 Trade Crypto App

[![Flutter](https://img.shields.io/badge/Flutter-3.5+-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Firebase](https://img.shields.io/badge/Firebase-AI%20%7C%20Auth%20%7C%20Firestore-FFCA28?logo=firebase&logoColor=black)](https://firebase.google.com)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

**Trade Crypto** is a feature-rich, modern mobile application built with Flutter that allows users to paper-trade cryptocurrencies with virtual funds, manage portfolios, perform advanced technical analysis, converse with an AI trading assistant, track live market trends, and stay informed with financial news.

The app is engineered with modern Android and Flutter best practices—featuring a declarative Material 3 design system, rule-based technical analysis indicators, AI tool-calling via Gemini (Firebase AI Logic), real-time Cloud Firestore synchronization, and robust API rate-limit resilience.

---

## 🛡️ Demo Mode Disclaimer

> [!IMPORTANT]
> **Trade Crypto is a DEMO application.** All balances, cash, trades, and profits/losses use **virtual funds only**. No real money transactions, brokerage connections, or actual asset execution occur. The technical indicators and AI responses are for educational and simulation purposes and do not constitute financial advice.

---

## ✨ Key Features

### 🤖 Gemini AI Trading Assistant
- **Context-Aware AI Chat**: Integrated with **Firebase AI Logic** (`firebase_ai`) using `gemini-3.8-flash` (with automatic fallback to `gemini-3.5-flash-lite`).
- **Function / Tool Calling**: The assistant can invoke read-only tools:
  - `getCoinPrice(coinId)`: Fetches live USD quotes for any asset.
  - `getPortfolio()`: Inspects the signed-in user's demo cash balance and open positions.
- **Rich Markdown Formatting**: Supports formatted text, code blocks, lists, and tables via `flutter_markdown_plus`.
- **Persistent Chat History**: Saved automatically to Cloud Firestore under `users/{uid}/assistantMessages` with one-tap history clearing.
- **Usage & Quota Limits**: Intelligent rate-limiting (max 10 messages/minute, 100 messages/day limit tracked in Firestore).

### 📊 Technical Outlook & Indicator Engine
- **Rule-Based Sentiment Analysis**: Evaluates live OHLC candle data to classify market trends into `Strong Bullish`, `Bullish`, `Mixed`, `Bearish`, `Strong Bearish`, or `Insufficient Data`.
- **7 Technical Indicators**:
  1. **SMA (10/30)** – Simple Moving Average Crossover
  2. **EMA (20)** – Exponential Moving Average vs. Close
  3. **RSI (14)** – Relative Strength Index (Overbought >70, Oversold <30)
  4. **MACD (12, 26, 9)** – Moving Average Convergence Divergence Line, Signal, and Histogram
  5. **Bollinger Bands (20, 2)** – Volatility Envelope Bands
  6. **Stochastic %K (14)** – Momentum Oscillator
  7. **Momentum / ROC (10)** – Rate of Change Percentage
- **Interactive Candlestick & Line Charts**: Powered by `syncfusion_flutter_charts` with trackball inspect, pinch-to-zoom, and multiple timeframes (`1D`, `7D`, `1M`, `3M`, `6M`, `1Y`).

### 💼 Portfolio Management & Paper Trading
- **Long & Short Positions**: Support for both **Buy (Long)** and **Sell (Short)** orders.
- **Real-Time P&L Calculations**: Continuous unrealized profit/loss calculation based on streaming market prices.
- **Short Liquidation Guard**: Automatic liquidation checking to prevent negative collateral balances.
- **Firestore Wallet Sync**: Instant cash balance updates and transaction tracking via Cloud Firestore transactions.

### 📜 Trade History & Performance Analytics
- **Closed Trades Log**: Full audit trail of closed trades stored in `users/{uid}/closedTrades`.
- **Performance Summary**: Displays **Total Realized P&L**, **Win Rate %**, and **Total Closed Trade Count**.
- **Detailed Trade Cards**: Tracks entry/exit price, cost basis, realized profit, open/close timestamps, duration held, and close reason (manual or liquidated).

### ⚡ Market Data Engine
- **CoinGecko Integration**: Comprehensive market stats including 24h price change, high/low range, total volume, market cap rank, and 7-day sparklines.
- **Resilient Cache & Throttle**: 60-second market cache, 10-second minimum request interval, in-flight request deduplication, and exponential backoff retry logic.
- **Live Search**: Instant debounced search for cryptocurrency assets with cancelable network requests.
- **Stale-Cache Fallback**: Displays cached prices during transient network interruptions or rate limits (HTTP 429).

### ⭐ Cloud Watchlist / Favorites
- **Real-Time Sync**: Add or remove favorite coins with a single tap, synced instantly across devices via Cloud Firestore.

### 📰 Financial News & 24h Price Change Alerts
- **News Feed**: Real-time crypto news fetched via NewsData.io API with 10-minute client caching.
- **In-App & External Reading**: Tap news cards to read full articles in the device browser via `url_launcher`.
- **Volatility Notifications**: Automated alerts triggering when portfolio assets experience >5% price swings within 24 hours.

### 👤 Profile & Local Photo Storage
- **User Profile Management**: Edit profile name and phone number with instant cloud updates.
- **Custom Profile Avatar**: Pick profile images from gallery using `image_picker` stored securely on the local device filesystem via `path_provider`.

### 🎨 Material 3 Theme System
- **Adaptive Light & Dark Modes**: Fully customized Material 3 theme adhering to system settings.
- **WCAG AA Compliant Trading Colors**: Custom `TradingColors` theme extension ensuring high-contrast green (`#43A047`/`#81C784`) for gains and red (`#E53935`/`#EF9A9A`) for losses.
- **Skeleton Loaders & State Handling**: Smooth skeleton shimmer animations, empty states, and user-friendly error retry screens.

### 🔐 App Security & Attestation
- **Firebase App Check Integration**: Enforces App Check using `AndroidPlayIntegrityProvider` / `AppleAppAttest` in production and `AndroidDebugProvider` / `AppleDebugProvider` in debug mode.

---

## 📱 Screenshots

![Splash & Welcome Screens](assets/image/Splash%20%26%20Welcome%20Screens.png)
### 🎨 Splash, Onboarding & Authentication Screens
- **Branded Splash Screen**: Clean brand styling featuring app logo, "Created by Sam" attribution, animated loader, and native `flutter_native_splash` integration.
- **Welcome Screen**: Dynamic Bitcoin graphic, "The Future" headline, email/password login form, "Forgot password?" reset link, and "Create portfolio" navigation.
- **Registration Screen**: Full account creation form collecting user name, phone number, email, and password. Stores user profiles securely in Cloud Firestore and initializes a demo trading wallet with $10,000 virtual cash.

---

![Home and Portfolio screen](assets/image/Home%20and%20Portfolio%20screen.png)
### 📈 Home & Portfolio Dashboard
- **Main Portfolio Tab**: Real-time total portfolio value ($USD), available cash balance, open positions summary with live unrealized P&L chips, and quick-action watchlist shortcuts.
- **Top 10 Coins Tab**: Live market leaderboard displaying top cryptocurrency assets ranked by market cap with current prices, 24-hour percentage change indicators, and interactive 7-day sparkline charts.
- **Experimental Tab**: Instant asset search bar supporting real-time CoinGecko coin directory search with debouncing and abortable network requests.
- **Persistent Demo Banner**: Clear "DEMO MODE · Virtual money only, no real trades" indicator pinned above the Material 3 navigation bar.

---

![Coin Details Screen](assets/image/Coin%20Details%20Screen.png)
### 📉 Cryptocurrency Detail & Interactive Charts
- **Interactive Price Chart**: Powered by Syncfusion charts with candlestick & line chart toggles, trackball inspect tool, pinch-to-zoom, and multiple timeframe selection (`1D`, `7D`, `1M`, `3M`, `6M`, `1Y`).
- **Live Market Statistics**: Displays current USD price, 24h high/low range, total trading volume, market cap rank, and 24h price change percentage.
- **Watchlist Favorite Star**: One-tap toggle to add or remove coins from the user's Cloud Firestore watchlist.

---

![Asset Trading & Detail Screen](assets/image/Asset%20Trading%20%26%20Detail%20Screen.png)
### ⚡ Order Execution & Technical Outlook
- **Long (Buy) & Short (Sell) Trading Panel**: Seamless order placement form with amount inputs, cost calculation, and instant balance/collateral checks.
- **Rule-Based Technical Outlook**: Displays automated technical indicator analysis (`SMA`, `EMA`, `RSI`, `MACD`, `Bollinger Bands`, `Stochastic %K`, `Momentum`) with a visual sentiment gauge (`Strong Bullish` to `Strong Bearish`).
- **Coin-Specific News Feed**: Integrated news feed displaying asset-related headlines with 10-minute caching.

---

![Profile & AI Screen](assets/image/Profile%20%26%20AI%20Screen.png)
### 🤖 Profile Management & AI Trading Assistant
- **AI Trading Assistant**: Powered by Gemini (`firebase_ai`) with real-time tool calling (`getCoinPrice`, `getPortfolio`), multi-turn streaming conversation, rich Markdown formatting (`flutter_markdown_plus`), and prompt suggestions.
- **Persistent Chat History**: Saved automatically to Cloud Firestore (`assistantMessages`) with history clearing options and daily quota tracking.
- **User Profile Management**: Account details view, profile name and phone editing, custom avatar photo selection from device gallery via `image_picker`, and secure logout.

---

![News & Market Notifications](assets/image/News%20%26%20Market%20Notifications.png)
### 📰 Financial News & Volatility Notifications
- **Latest News Screen**: Real-time aggregated cryptocurrency news feed powered by NewsData.io with article thumbnails, headlines, source information, and in-app browser launching via `url_launcher`.
- **Recent Trade Changes & Volatility Alerts**: Automated notification system identifying active portfolio assets experiencing significant 24h price swings (>5%).

---

## 🏗️ Architecture & Project Structure

The project follows a clean, modular architecture separating UI Views, Data Models, Business Logic Services, Technical Utilities, and Theme Extensions:

```
lib/
├── Model/                       # Data models & JSON serialization
│   ├── article.dart             # News article model
│   ├── chartModel.dart          # OHLC chart candle data model
│   ├── coinModel.dart           # CoinGecko market coin model & sparklines
│   ├── coin_search_result.dart  # Search query result model
│   └── watchlist_coin.dart      # Watchlist item model
├── Services/                    # Data sources & API repositories
│   ├── assistant_service.dart   # Gemini AI model integration & tool calling
│   ├── assistant_history_repository.dart # Firestore chat history persistence
│   ├── market_repository.dart   # CoinGecko API client, caching & rate limiting
│   ├── news_service.dart        # NewsData.io client & cache
│   ├── portfolio_repository.dart# Firestore wallet, transaction & closed trade streams
│   ├── trade_service.dart       # Trade execution, P&L computation & closing logic
│   └── watchlist_repository.dart# Firestore watchlist CRUD & streaming
├── View/                        # User interface screens & widgets
│   ├── Components/              # Reusable UI widgets
│   │   ├── coin_search_list.dart# Search results list widget
│   │   ├── coin_tile.dart       # Market coin list item tile
│   │   ├── item.dart & item2.dart# Portfolio asset & recommendation cards
│   │   ├── outlook_card.dart    # Technical indicator gauge & chart card
│   │   └── state_widgets.dart   # Skeleton loaders, empty & error states
│   ├── app_route_observer.dart  # Route navigation observer
│   ├── asset_detail_screen.dart # Position details, chart & live P&L view
│   ├── assistant_screen.dart    # AI Assistant conversation view
│   ├── home.dart                # Main dashboard tab controller & portfolio view
│   ├── navBar.dart              # Main bottom navigation bar & demo mode strip
│   ├── news_screen.dart         # Market news feed screen
│   ├── notification_screen.dart# Volatility alert notification screen
│   ├── profile_screen.dart      # Profile details & avatar editor
│   ├── register_screen.dart     # Account registration view
│   ├── selectCoin.dart          # Coin detail, interactive chart & trade screen
│   ├── splash_screen.dart       # App splash screen
│   ├── trade_history_screen.dart# Closed trade history & P&L metrics screen
│   └── welcome_screen.dart      # Login & welcome view
├── theme/                       # Styling & design system
│   └── app_theme.dart           # Material 3 theme, TradingColors & light/dark palettes
└── utils/                       # Calculation helpers & technical analysis algorithms
    ├── format.dart              # Currency, percentage & quantity formatters
    ├── indicators.dart          # SMA, EMA, RSI, MACD, Bollinger & Stochastic algorithms
    ├── pnl.dart                 # Long/Short P&L, rounding & liquidation logic
    ├── trade_history.dart       # Closed trade analytics & win rate aggregators
    └── trend_signal.dart        # Indicator voting & market sentiment classifier
```

---

## 🛠️ Tech Stack & Dependencies

| Category | Package | Version | Usage |
| :--- | :--- | :--- | :--- |
| **Framework** | `flutter` | `^3.5.4` | Core cross-platform mobile framework |
| **Backend & Auth** | `firebase_core` | `^5.2.0` | Firebase app initialization |
| | `firebase_auth` | `^7.1.0` | Authentication & session management |
| | `cloud_firestore` | `^7.2.0` | Real-time database for trades, wallet & history |
| | `firebase_app_check` | `any` | App attestation security provider |
| **Generative AI** | `firebase_ai` | `^5.1.0` | Gemini Developer API with tool calling & streaming |
| **UI Components** | `material_ui` | `^1.11.1` | Modern Material design components |
| | `syncfusion_flutter_charts` | `^35.2.12` | High-performance OHLC candlestick & trend charts |
| | `chart_sparkline` | `^1.0.12` | Inline 7-day mini trend sparklines |
| | `flutter_markdown_plus` | `^1.0.12` | Rich Markdown rendering in AI assistant chat |
| | `cupertino_icons` | `^2.0.0` | iOS-style Cupertino icon font |
| **Utilities** | `http` | `^1.6.0` | Network API requests |
| | `url_launcher` | `^6.0.13` | External web browser launcher |
| | `intl` | `^0.20.3` | Date, currency, and number formatting |
| | `image_picker` | `^1.2.4` | Device gallery avatar image selection |
| | `path_provider` | `^2.1.6` | Filesystem access for profile picture caching |
| **Dev / Testing** | `flutter_test` | SDK | Unit & widget testing framework |
| | `fake_cloud_firestore` | `^4.5.0` | In-memory Firestore mock for automated testing |
| | `flutter_lints` | `^6.0.0` | Recommended code linting rules |
| | `flutter_native_splash` | `^2.4.8` | Native splash screen generation |

---

## 🚀 Getting Started

### Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (`>= 3.5.4`)
- [Android Studio](https://developer.android.com/studio) or VS Code with Flutter extension
- Android Device/Emulator or iOS Simulator

### 1. Clone the Repository
```bash
git clone https://github.com/samwaseee/Trade-Crypto-App.git
cd Trade-Crypto-App
```

### 2. Install Dependencies
```bash
flutter pub get
```

### 3. Firebase Configuration
1. Create a Firebase project at the [Firebase Console](https://console.firebase.google.com).
2. Register your Android app (`com.example.my_crypto` or your custom package ID) and iOS app.
3. Download `google-services.json` and place it under `android/app/`.
4. Download `GoogleService-Info.plist` and place it under `ios/Runner/`.
5. Enable **Email/Password** in Firebase Authentication.
6. Create a Cloud Firestore database.

### 4. Environment File Setup (`env.json`)
Copy `env.example.json` (or create `env.json` in the root directory) and add your API keys:

```json
{
  "NEWS_API_KEY": "YOUR_NEWSDATA_IO_API_KEY",
  "APP_CHECK_DEBUG_TOKEN": "YOUR_OPTIONAL_FIREBASE_APP_CHECK_DEBUG_UUID"
}
```

> [!CAUTION]
> Never commit `env.json` or real debug tokens to version control. `env.json` is included in `.gitignore`.

### 5. Run the Application
Run the app using `--dart-define-from-file=env.json`:

```bash
flutter run --dart-define-from-file=env.json
```

To build a release APK:
```bash
flutter build apk --dart-define-from-file=env.json
```

---

## 🧪 Testing

The codebase includes an extensive suite of automated unit, service, indicator, and widget tests:

```bash
# Run all unit and widget tests
flutter test
```

### Key Test Coverage Areas:
- **Technical Analysis Algorithms**: Unit tests for SMA, EMA, RSI, MACD, Bollinger Bands, Stochastic %K, and trend sentiment classification.
- **P&L & Liquidation Logic**: Validates Long/Short P&L math, cost basis calculations, and liquidation triggers.
- **Market Repository**: Tests API parsing, 60s caching, 10s throttling, rate limiting, and OHLC data retrieval.
- **AI Assistant Services**: Tests Gemini tool calling (`getCoinPrice`, `getPortfolio`), context formatting, rate limiters, and Firestore history persistence.
- **UI Widgets**: Tests for search results, coin tiles, technical outlook cards, trade history views, and assistant chat UI.

---

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

---

<p center="align">
  Made with ❤️ using Flutter & Firebase.
</p>
