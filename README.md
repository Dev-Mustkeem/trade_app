# 021 Trade

021 Trade is a responsive Flutter trading simulation with a centralized live
market feed, persistent watchlists, simulated order execution, portfolio
holdings, order history, and Feed & Controls.

## Features

- Watchlists with creation, renaming, deletion, stock search, and reordering.
- Simulated market prices with configurable 1.5s, 500ms, and 200ms feeds.
- Optional directional price flashes.
- Buy and sell tickets with validation and atomic wallet/holding/order updates.
- Persistent holdings, wallet balance, and order history using Hive.
- Portfolio valuation with live prices and selectable sorting.
- Confirmed wallet reset and quick navigation to watchlists and order history.

## Requirements

- Flutter SDK with Dart support
- Android SDK for Android builds
- Xcode and CocoaPods for iOS builds on macOS

## Run locally

```bash
flutter pub get
flutter run
```

## Verification

```bash
flutter analyze
flutter test
flutter test test/golden/phase12_golden_test.dart
flutter test integration_test/app_flow_test.dart
flutter build apk --debug
flutter build ios --no-codesign
```

The test suite covers formatters, responsive layout, market quotes and feed
settings, watchlists, trading and persistence, order history, holdings, and
the primary application shell.

## Project structure

- `lib/core` — theme, storage, formatting, and shared widgets.
- `lib/features/market` — stock definitions, quotes, feed settings, and market UI.
- `lib/features/watchlist` — watchlist persistence and management flows.
- `lib/features/trading` — orders, ledger, holdings, history, and portfolio UI.
- `lib/features/app_shell` — primary navigation and Feed & Controls.
- `test` — unit and widget tests organized by feature.

## Screenshots

Add the corresponding images to `docs/screenshots/` using the filenames below.

### Watchlist

The primary watchlist shows saved stocks, live prices, price movement, and
quick access to trading.

![Watchlist](docs/screenshots/watchlist.png)

### Live Market Prices

The market screen presents the full supported stock universe with live price
updates and configurable feed speed.

![Live Market Prices](docs/screenshots/market.png)

### Buy & Sell Order Ticket

The order ticket supports stock selection, buy/sell actions, quantity entry,
validation, and live order estimates.

![Buy and Sell Order Ticket](docs/screenshots/order-ticket.png)

### Holdings & Portfolio

The portfolio screen summarizes current value, invested value, returns, and
live holding positions.

![Holdings and Portfolio](docs/screenshots/holdings.png)

### Manage Watchlists

Manage Watchlists supports creating, renaming, deleting, and switching between
personal watchlists.

![Manage Watchlists](docs/screenshots/manage-watchlists.png)

### Add Stocks

The Add Stocks screen provides searchable stock selection with duplicate
prevention and per-watchlist counts.

![Add Stocks](docs/screenshots/add-stocks.png)

### Order Confirmation

The confirmation screen presents immutable execution details, updated wallet
balance, and next-step navigation.

![Order Confirmation](docs/screenshots/order-confirmation.png)

### Feed & Controls

Feed & Controls configures update intervals, price flashes, navigation, local
persistence status, and wallet reset.

![Feed and Controls](docs/screenshots/feed-controls.png)

### Order History

Order History lists executed trades with side filters, prices, quantities, and
order totals.

![Order History](docs/screenshots/order-history.png)
