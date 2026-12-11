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

The gallery is arranged in three columns for quick visual review.

<table>
<tr>
<td width="33%" valign="top"><strong>Watchlist</strong><br><br><img src="docs/screenshots/watchlist.png" alt="Watchlist" width="280"><br><br>Saved stocks with live prices, movement, and quick access to trading.</td>
<td width="33%" valign="top"><strong>Live Market Prices</strong><br><br><img src="docs/screenshots/market.png" alt="Live Market Prices" width="280"><br><br>Full market overview with continuously updating prices and feed controls.</td>
<td width="33%" valign="top"><strong>Buy &amp; Sell Order Ticket</strong><br><br><img src="docs/screenshots/order-ticket.png" alt="Buy and Sell Order Ticket" width="280"><br><br>Stock selection, side, quantity, validation, and live order estimates.</td>
</tr>
<tr>
<td width="33%" valign="top"><strong>Holdings &amp; Portfolio</strong><br><br><img src="docs/screenshots/holdings.png" alt="Holdings and Portfolio" width="280"><br><br>Current value, invested value, returns, and live holding positions.</td>
<td width="33%" valign="top"><strong>Manage Watchlists</strong><br><br><img src="docs/screenshots/manage-watchlists.png" alt="Manage Watchlists" width="280"><br><br>Create, rename, delete, and switch between personal watchlists.</td>
<td width="33%" valign="top"><strong>Add Stocks</strong><br><br><img src="docs/screenshots/add-stocks.png" alt="Add Stocks" width="280"><br><br>Searchable stock picker with duplicate prevention and watchlist counts.</td>
</tr>
<tr>
<td width="33%" valign="top"><strong>Order Confirmation</strong><br><br><img src="docs/screenshots/order-confirmation.png" alt="Order Confirmation" width="280"><br><br>Immutable execution details, updated wallet balance, and next actions.</td>
<td width="33%" valign="top"><strong>Feed &amp; Controls</strong><br><br><img src="docs/screenshots/feed-controls.png" alt="Feed and Controls" width="280"><br><br>Feed speed, price flashes, navigation, persistence status, and wallet reset.</td>
<td width="33%" valign="top"><strong>Order History</strong><br><br><img src="docs/screenshots/order-history.png" alt="Order History" width="280"><br><br>Executed trades with side filters, prices, quantities, and totals.</td>
</tr>
</table>
