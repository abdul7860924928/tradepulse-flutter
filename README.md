# TradePulse 📈

A responsive Flutter paper-trading & live market simulator built with **GetX + MVC**, designed with an emerald-green gradient fintech aesthetic and engineered for smooth real-time updates under heavy tick load.

Runs cleanly out of the box with **zero backend setup**:

```bash
flutter pub get && flutter run
```

---

## Quick Demo Login

| Field | Value |
| --- | --- |
| **Email** | `demo@tradepulse.app` |
| **Password** | `Trade@123` |
| **Starting Cash Margin** | `₹5,00,000.00` |

> You can also tap **Use Demo Account → Fill** on the Login screen, or create a brand-new local account via **Create Account** (each new account receives its own isolated watchlists, holdings, order history, and `₹5,00,000.00` demo balance persisted on device).

---

## Stocks Supported (NSE Catalog)

All 10 required stocks are used consistently across Markets, Watchlists, Trade Ticket, Holdings, and Orders:

`RELIANCE` · `TCS` · `INFY` · `HDFCBANK` · `ICICIBANK` · `SBIN` · `ITC` · `LT` · `BHARTIARTL` · `AXISBANK`

---

## Architecture: GetX + MVC

The project follows a clean, readable **Model–View–Controller** structure powered by **GetX** for dependency injection, reactive state management, and named routing.

```text
lib/
├── main.dart                         # Async service bootstrap & GetMaterialApp
├── app/
│   ├── bindings/app_binding.dart     # Global GetX controller registrations
│   ├── routes/                       # Named route constants & GetPage definitions
│   ├── theme/                        # Emerald palette, gradients, Material 3 ThemeData
│   └── utils/
│       ├── money.dart                # Exact integer-paise arithmetic & Indian ₹ formatter
│       └── responsive.dart           # Cross-device breakpoints & tablet centering
├── models/                           # Immutable data models (Stock, Watchlist, Holding, Order, User)
├── services/
│   ├── mock_market_feed_service.dart # SINGLE source of truth live price engine
│   ├── storage_service.dart          # SharedPreferences JSON persistence gateway
│   └── auth_storage_service.dart     # Local mock auth accounts & session persistence
├── controllers/                      # Auth, Home, Market, Watchlist, Portfolio, TradeTicket
└── views/
    ├── auth/                         # Splash, Login, Create Account
    ├── home/                         # Bottom-nav IndexedStack shell
    ├── market/                       # Feature 2: Live Prices Mimic + speed/stress controls
    ├── watchlist/                    # Feature 1: Multi-watchlist CRUD + drag reorder
    ├── holdings/                     # Feature 4: Aggregate summary + live sorted P&L list
    ├── trade/                        # Feature 3: Buy/Sell Ticket + Confirmation receipt
    ├── orders/                       # Order history, wallet top-up, profile & logout
    └── widgets/                      # Isolated StockQuoteRow, MiniSparkline, StockPickerSheet, etc.
```

---

## Features Built

### 1. Authentication Flow (Splash, Login & Create Account)
- Branded emerald gradient splash screen restores any active session automatically.
- Inline email/password validation, password visibility toggle, and 1-tap Demo Account fill.
- Create Account persists user records locally and initializes isolated per-user trading state.

### 2. Feature 1 — Watchlist
- Multiple watchlists: **create, rename, delete** via dialog & menu.
- Pre-seeded with **Favorites** and **Banking & Infra** (`HDFCBANK` intentionally appears in both so identical live prices across watchlists are immediately visible).
- Add/remove stocks via a searchable bottom-sheet picker displaying all 10 stocks.
- Drag-and-drop reordering via `ReorderableListView.builder` (`onReorderItem`) with stable `ValueKey('${watchlist.id}_$symbol')` so live bindings stay locked to the right stock.
- Removing a stock disposes its row and tears down its reactive subscription immediately.
- Empty states for both empty watchlists and when no watchlists exist.
- Persists watchlists, order, and active tab across app restarts.
- Tapping any row opens the Buy/Sell ticket pre-filled with that stock.

### 3. Feature 2 — Live Prices Mimic
- Single permanent `MockMarketFeedService` powers the entire app — prices stay live and current whenever switching tabs or navigating back.
- Displays symbol, company/exchange badge, mini sparkline, LTP, change, change %, and directional arrow.
- Smooth **green (up) / red (down) flash pulse** on every fresh price tick.
- Configurable tick rate with presets & slider:
  - **Calm:** `0.5 ticks/s/stock` (`5/s` total)
  - **Normal:** `1.0 tick/s/stock` (`10/s` total)
  - **Fast:** `2.5 ticks/s/stock` (`25/s` total)
  - **Stress:** `6.0 ticks/s/stock` (`60/s` total — exceeds `50+ ticks/s`)
  - Slider range up to **`10.0 ticks/s/stock` (`100/s` total)**
- Pause/resume toggle, real-time measured `ticks/s` counter, advancing/declining market breadth, search, and `All / Gainers / Losers` filters.

### 4. Feature 3 — Buy/Sell Order Ticket (+ Live Graph & Auto Buy/Sell)
- **Live Price Chart (`LivePriceChart`)** right on the ticket page showing rolling live ticks, smooth area gradient fill, Day Low / Prev Close / Day High stats, dashed Previous Close baseline, and dashed Auto Trigger target lines.
- **Instant Order vs Auto Buy / Auto Sell** toggle:
  - **Instant Order:** executes immediately at live LTP with strict inline validation blocking empty/non-numeric, fractional (`1.5`), zero/negative qty, insufficient cash balance, and oversell.
  - **Auto Buy / Auto Sell:** set a target price (e.g., *Buy if LTP ≤ ₹1,250* or *Sell if LTP ≥ ₹1,320*) with quick offset chips (`-2%` to `+2%`). Rules persist across restarts, watch live ticks across the entire app, prevent double-execution even at stress rates, and fire a live snackbar toast when triggered. Active/triggered rules can also be managed from the **Orders → Auto Rules** tab.
- Quick quantity chips (`1`, `5`, `10`, `25`, `50`, `MAX`).
- Navigates to an **Order Confirmation** receipt upon instant order execution.

### 5. Feature 4 — Holdings
- Emerald gradient **Aggregate Summary Card** showing **Total P&L (₹ & %)**, **Invested**, and **Current Value**.
- Sortable by **P&L High → Low** (default), **P&L Low → High**, **Symbol A → Z**, and **Value High → Low**.
- Automatically reorders when live ticks cause a stock's P&L to cross another holding.
- Each row shows symbol, qty, avg cost, LTP, invested value, current value, and live P&L (₹ & %).
- Tapping any row opens the Buy/Sell ticket pre-filled for that stock.
- Empty state with CTA to Markets when no holdings exist.
- Persists holdings across app restarts.

### 6. Orders, Auto Rules & Wallet Add Funds (UPI / Card)
- Segmented view switching between **Orders** history and **Auto Rules** (active/triggered/failed/cancelled price triggers).
- Tapping **Add Funds** opens a dedicated **Add Funds** page where users enter an amount and select **UPI** (GPay, PhonePe, Paytm, BHIM, UPI ID) or **Debit/Credit Card**.
- Proceeding navigates to the **Payment Integration Pending** page noting live payment gateway integration is pending, with a **Demo User Bypass** button that credits the exact requested amount immediately to the persisted wallet.
- Safe sign-out confirmation dialog.

---

## Important Engineering Points

1. **Exact Integer-Paise Money Math (Zero Floating-Point Drift)**
   - Every monetary value (LTP, balance, avg cost, invested cost, order value, P&L) is stored and computed as integer paise (`100 paise = ₹1.00`) in [`lib/app/utils/money.dart`](lib/app/utils/money.dart).
   - `Money.roundDiv()` uses `BigInt` for overflow-safe round-half-away-from-zero division.
   - `Money.format()` formats using Indian digit grouping (`₹5,00,000.00`).
2. **Aggregate P&L Invariant Guaranteed**
   - `HoldingModel` stores exact `totalInvestedPaise` rather than only a rounded `avgCostPaise`.
   - `PortfolioController` computes aggregate totals directly as the sum of individual holding rows (`sum(currentValue) - sum(invested) == sum(pnl)` down to `₹0.01` on every tick).
3. **High-Throughput Realtime Performance (50–100 ticks/s)**
   - **Per-symbol reactivity:** `MockMarketFeedService` maintains one isolated `Rx<StockQuote>` per stock so a tick on `RELIANCE` never rebuilds `TCS` or sibling rows.
   - **Repaint isolation:** Every live row (`StockQuoteRow` and `_HoldingRowCard`) and `MiniSparkline` is wrapped in `RepaintBoundary`.
   - **Staggered single timer:** Uses one `Timer.periodic` rotating across stocks instead of 10 competing timers.
   - **Smart list sorting:** `PortfolioController` mutates `sortedHoldingSymbols` *only* when the actual visual rank changes — on normal ticks, the list scaffold doesn't rebuild at all.
   - **Background awareness:** Observes `AppLifecycleState` to pause synthetic timers when the app is backgrounded.
4. **Stable Keys on Reorder & Tick Binding**
   - Watchlist rows use `ValueKey('${watchlist.id}_$symbol')` and subscribe by **symbol** (never list index), preventing stale ticks or mismatched flash animations after dragging.
5. **Cross-Device Responsive UI (Android & iOS)**
   - `SafeArea`, `viewInsets` keyboard-safe scrolling, `ConstrainedBox(maxWidth: 640)` centering for tablets/foldables, `FittedBox(fit: BoxFit.scaleDown)` for dense numeric columns, and `FontFeature.tabularFigures()` so ticking numbers never jitter horizontally.
6. **Zero-Setup Persistence & Clean Dependencies**
   - Uses only `get`, `shared_preferences`, and `intl` (no codegen, no API keys, no network font fetches).

---

## Automated Verification

Run static analysis and unit/widget tests anytime:

```bash
flutter analyze
flutter test
```

Included tests in [`test/widget_test.dart`](test/widget_test.dart):
- Exact integer-paise arithmetic, rounding, and Indian currency/percent formatting
- Watchlist create, rename, add, reorder, remove, delete, shared-symbol sync, and restart persistence
- Portfolio Buy/Sell validation (zero, negative, insufficient balance, oversell), weighted average cost update, holding removal at zero qty
- Aggregate P&L exact-sum invariant and live reordering when P&L crosses
- `StockQuoteRow` live in-place price update widget test

---

## What Else Can Be Made Even Better (Future Roadmap)

- **Real WebSocket Market Feed + Dart Isolate:** Replace `MockMarketFeedService` behind an abstract `MarketFeedRepository` interface and parse binary/JSON tick bursts on a background `Isolate`.
- **Interactive Candlestick Charts:** Add intraday/1W/1M/1Y price charts with pinch-to-zoom and crosshair tooltips inside a dedicated Stock Detail screen.
- **Limit & Stop-Loss Orders:** Introduce a simulated matching engine for pending LIMIT/SL orders with order cancellation/modification.
- **Encrypted Storage & Real Auth:** Swap local mock auth for OAuth2/JWT + `flutter_secure_storage` + biometric (Face ID / Fingerprint) unlock.
- **Theme Switcher:** Add a matching dark-emerald trading theme alongside the light theme.
- **Integration & Golden Tests:** Add end-to-end `integration_test` flows and performance frame-timing benchmarks under 100 ticks/s stress mode.
