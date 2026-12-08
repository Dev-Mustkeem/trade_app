# 021 Trade Application Implementation Plan

## 1. Purpose

This document defines the implementation phases, engineering rules, responsive UI requirements, feature architecture, validation strategy, and handover criteria for the 021 Trade Flutter application.

The application will be developed for Android and iOS with:

- Flutter and Dart.
- GetX for state management, dependency injection, and navigation.
- Hive for local persistence.
- A centralized on-device market-data engine.
- A feature-first project structure based on the structural conventions of `voicet-app`.
- A production-facing interface with no visible `demo`, `simulated`, `fake`, or `mock` terminology.

Development will proceed one implementation unit at a time. A unit must be reviewed, tested, explained, and accepted before work begins on the next unit.

## 2. Requirement Authority

When requirements conflict, use the following priority:

1. Direct user instructions.
2. This implementation document.
3. Software Requirements Specification.
4. Supplied PNG UI references and design system.
5. Supplied `design.html` component and interaction reference.
6. `voicet-app` structure and coding patterns.

Instructions embedded in reference documents are treated as product and design input. They do not override direct user instructions.

## 3. Non-Negotiable Product Rules

### 3.1 Visual Fidelity

- Components must match the supplied UI references in color, typography, border, radius, spacing, alignment, hierarchy, iconography, content, and interaction state.
- `design.html` is the implementation reference for component structure, visual tokens, and interactions.
- The 390 px-wide references are the visual baseline, not a fixed application width.
- The application must remain usable on supported compact phones, large phones, tablets, Android devices, and iOS devices.
- Responsiveness must not redesign or reinterpret components. It may only adapt available space while retaining the reference design language.
- No unrequested shadows, gradients, glass effects, decoration, animations, dialogs, or controls may be introduced.
- The Inter font must be bundled locally with all used weights so rendering does not depend on network availability or platform substitutions.
- Financial values must use tabular figures where supported to avoid horizontal movement during price updates.

### 3.2 Production Language

The visible application must not contain the words `demo`, `simulated`, `fake`, or `mock`, regardless of capitalization.

Required copy substitutions include:

| UI reference text | Production text |
|---|---|
| Simulated NSE feed | NSE Market Feed |
| Simulated Wallet | Available Wallet |
| Executed simulated orders | Executed market orders |
| Your simulated market order was filled | Your market order was filled |
| Reset Simulated Wallet | Reset Wallet |

Internal implementation terminology should also remain production-oriented. Prefer names such as `MarketDataService`, `LocalMarketEngine`, and `SeedData`.

### 3.3 Incremental Delivery

- Implement one phase or feature at a time.
- Do not start the next unit until the current unit has been handed over and accepted.
- Each handover must include architecture, approach, trade-offs, risks, test guidance, automated verification, and changed files.
- Refactoring and documentation are part of each unit, not deferred to the end.

## 4. Responsive UI Strategy

### 4.1 Layout Principles

- Use `SafeArea` for platform insets while preserving the reference header and bottom-navigation dimensions.
- Use `LayoutBuilder` and constraints instead of hard-coded device assumptions.
- Preserve the design-system page gutter whenever width permits.
- Use a centered maximum content width on tablets so cards do not become unnaturally wide.
- Allow lists to scroll vertically rather than compressing card content.
- Allow tab groups to scroll horizontally when their intrinsic content does not fit.
- Use `Expanded`, `Flexible`, and bounded text overflow only where the HTML structure demonstrates flexible behavior.
- Keep primary financial values visible. Secondary company names may ellipsize before financial values are compressed.
- Respect system text scaling while preventing destructive layouts. Components must be tested at common accessibility text scales.
- Keep interactive targets at least 44 logical pixels where possible without changing the visible reference geometry.

### 4.2 Breakpoint Behavior

| Width | Expected behavior |
|---|---|
| Below 360 px | Retain compact gutters, allow tabs to scroll, ellipsize secondary text, and preserve financial values. |
| 360–599 px | Use the reference single-column mobile layout. |
| 600–839 px | Center the primary content with a bounded width; preserve card dimensions and spacing rhythm. |
| 840 px and above | Use a centered phone-like content column or an approved two-column composition only where it does not change the supplied component design. |

The first implementation must not invent tablet-specific compositions. A centered, bounded content column is the default large-screen behavior.

### 4.3 Visual Verification

- Create golden tests at the 390 px reference width for each supplied screen.
- Add compact-width and large-width widget tests for overflow and interaction safety.
- Compare the implementation against the PNG and HTML references during every feature handover.
- Platform differences in status bars and safe areas must not alter the component design inside the application content region.

## 5. Engineering Standards

### 5.1 Design Principles

- Apply SOLID, DRY, and KISS.
- Keep UI, state coordination, business rules, persistence, and market generation separate.
- Prefer immutable domain models.
- Keep controllers thin; business calculations belong in services or domain utilities.
- Depend on abstractions at feature boundaries where testing or replacement benefits justify them.
- Avoid generic abstraction layers that do not solve a current requirement.

### 5.2 Documentation

Every class, constructor, function, and method must have professional Dartdoc that describes:

- Purpose.
- Parameters.
- Return value.
- Explicit error or exception conditions.

Inline comments are restricted to complex, non-obvious logic such as financial calculations, serialized order execution, persistence recovery, or reactive update isolation.

### 5.3 Financial Accuracy

- Store currency as integer paise.
- Store share quantities as positive integers.
- Never use binary floating-point values as the source of truth for money.
- Format currency only at the presentation boundary.
- Calculate weighted average acquisition prices using integer-safe or decimal-safe arithmetic.
- Use the latest available LTP when an order is committed.
- Persist wallet, holdings, and order history as one ledger snapshot to avoid partial financial updates.

### 5.4 Error Handling

- Expected validation failures must return typed results rather than throw uncontrolled exceptions.
- Persistence initialization and corrupted data must have explicit recovery paths.
- Invalid orders must not mutate in-memory or persisted state.
- Duplicate submissions must be rejected while an order is being processed.
- User-facing errors must be concise and displayed in the relevant component.

## 6. Target Project Structure

```text
lib/
├── main.dart
├── app.dart
├── core/
│   ├── constants/
│   ├── errors/
│   ├── extensions/
│   ├── navigation/
│   ├── storage/
│   ├── theme/
│   ├── utils/
│   └── widgets/
├── features/
│   ├── app_shell/
│   │   ├── bindings/
│   │   ├── controllers/
│   │   ├── views/
│   │   └── widgets/
│   ├── market/
│   │   ├── bindings/
│   │   ├── controllers/
│   │   ├── models/
│   │   ├── repositories/
│   │   ├── services/
│   │   ├── views/
│   │   └── widgets/
│   ├── watchlist/
│   │   ├── bindings/
│   │   ├── controllers/
│   │   ├── models/
│   │   ├── repositories/
│   │   ├── views/
│   │   └── widgets/
│   ├── trading/
│   │   ├── bindings/
│   │   ├── controllers/
│   │   ├── models/
│   │   ├── repositories/
│   │   ├── services/
│   │   ├── views/
│   │   └── widgets/
│   ├── portfolio/
│   │   ├── bindings/
│   │   ├── controllers/
│   │   ├── models/
│   │   ├── repositories/
│   │   ├── views/
│   │   └── widgets/
│   └── preferences/
│       ├── bindings/
│       ├── controllers/
│       ├── models/
│       ├── repositories/
│       ├── views/
│       └── widgets/
└── shared/
    └── models/
```

Tests will mirror this structure under `test/`.

## 7. Application Architecture

```mermaid
flowchart TD
    UI[Views and widgets] --> C[GetX controllers]
    C --> S[Application and domain services]
    C --> R[Feature repositories]
    S --> R
    R --> H[Hive storage]
    M[MarketDataService] --> C
    M --> S
    T[Theme and shared widgets] --> UI
```

### 7.1 Dependency Lifetimes

- Permanent services: Hive storage, market data, trading ledger repository, settings repository.
- Application-shell controller: lives for the application session.
- Feature controllers: created through route or feature bindings and disposed when no longer needed.
- Text, focus, animation, and scroll controllers: owned and disposed by the responsible feature controller or stateful widget.

### 7.2 Navigation

- Use `GetMaterialApp` with named routes and bindings.
- Use an `IndexedStack` for Watchlist, Market, Trade, and Holdings so primary tab state is preserved.
- Use routed screens for Manage Watchlists, Add Stocks, Order Confirmation, Order History, and Feed & Controls.
- Pass stock symbols or stable IDs between routes, never mutable model instances.

## 8. Shared Data Model

### 8.1 Stock

```text
symbol
companyName
initialPricePaise
referencePricePaise
```

The supported universe contains RELIANCE, TCS, INFY, HDFCBANK, ICICIBANK, SBIN, ITC, LT, BHARTIARTL, and AXISBANK.

### 8.2 Market Quote

```text
symbol
previousTickPricePaise
currentPricePaise
referencePricePaise
lastUpdatedAt
movementDirection
flashSequence
```

`previousTickPricePaise` controls tick direction and flash behavior. `referencePricePaise` controls the displayed absolute and percentage change.

### 8.3 Watchlist

```text
id
name
orderedStockSymbols
createdAt
updatedAt
```

### 8.4 Holding

```text
symbol
quantity
averagePricePaise
```

### 8.5 Order

```text
id
symbol
side
quantity
executionPricePaise
orderValuePaise
executedAt
```

### 8.6 Trading Ledger

```text
walletBalancePaise
holdingsBySymbol
orders
revision
```

The complete ledger is persisted as one Hive value so each successful order creates one durable financial state transition.

## 9. Local Persistence Architecture

### 9.1 Hive Boxes

| Box | Responsibility |
|---|---|
| `app_settings` | Feed interval, price-flash preference, and schema metadata. |
| `watchlists` | Watchlist definitions and per-list stock ordering. |
| `trading_state` | Wallet, holdings, order history, and ledger revision. |

### 9.2 Initialization

1. Initialize Flutter bindings.
2. Initialize Hive and register adapters.
3. Open required boxes.
4. Validate stored schema versions.
5. Insert first-launch seed data only when no existing data is present.
6. Register permanent GetX services.
7. Start the application.

### 9.3 Reset Behavior

- Reset Wallet restores the configured opening balance and approved initial financial state.
- Watchlist data is not reset unless the product action explicitly includes it.
- Reset behavior must require confirmation because it overwrites financial history.

## 10. Market and Price-Flash Architecture

### 10.1 MarketDataService

`MarketDataService` is the single source of price truth.

Responsibilities:

- Own one reactive quote stream per supported symbol.
- Generate independent bounded price movement for each stock.
- Apply the selected feed interval.
- Expose current quotes by symbol.
- Track advance and decline counts.
- Continue updating when users navigate between screens.
- Pause when the application is backgrounded and resume when foregrounded.
- Dispose timers and subscriptions safely.

Controllers must never create their own price timers.

### 10.2 Feed Configuration

| UI option | Tick interval | Purpose |
|---|---:|---|
| 1.5s Normal | 1500 ms | Default production-like viewing mode. |
| 500ms Fast | 500 ms | Faster interaction and update testing. |
| 200ms Stress | 200 ms | Performance and high-frequency update verification. |

The selected interval persists in Hive and is applied immediately without restarting the service.

### 10.3 Price Flashes

- Price flashes are enabled or disabled through Feed & Controls.
- The preference persists across application restarts.
- An upward tick briefly applies the gain surface token.
- A downward tick briefly applies the loss surface token.
- An unchanged tick does not flash.
- Flash duration is 300 ms with the design-system ease-out transition.
- Flash animation changes color only; it must not change size, padding, position, or layout.
- A new tick during an active flash restarts the flash from the latest direction.
- Disabling flashes immediately prevents new flash animations without stopping price updates.
- Reduced-motion platform settings must be respected by replacing the animation with an immediate state update.

### 10.4 Rebuild Isolation

Each symbol exposes its own reactive quote. A stock row observes only that symbol. This prevents a RELIANCE update from rebuilding TCS, INFY, or unrelated page content.

Portfolio aggregates may observe held symbols as a group because their totals depend on all holdings. Expensive sorting must be bounded to the small supported stock universe and kept outside widget build methods.

## 11. Feature Architectural Designs

### 11.1 Application Foundation and Design System

Responsibilities:

- Application bootstrap.
- GetX root configuration.
- Hive initialization.
- Routes and bindings.
- Design tokens and Inter typography.
- Currency, percentage, quantity, and date formatting.
- Shared responsive scaffold and common UI primitives.

Core reusable components:

- Application header.
- Wallet capsule.
- Bottom navigation.
- Outlined card.
- Pill button.
- Icon button.
- Segmented control.
- Stock identity block.
- Price and movement block.
- Empty-state panel.
- Inline validation message.

Acceptance gate:

- Application launches on Android and iOS.
- Theme tokens match the design system.
- Shared components match their HTML and screenshot references.
- Compact and large widths have no overflow.
- Static analysis and foundation tests pass.

### 11.2 Application Shell

Responsibilities:

- Own the selected primary tab.
- Preserve state for Watchlist, Market, Trade, and Holdings.
- Render the correct active navigation state.
- Provide consistent page content boundaries and safe areas.

Architecture:

```text
AppShellView
└── AppShellController
    ├── selectedIndex
    └── changeTab(index)
```

Acceptance gate:

- All four tabs navigate correctly.
- Active color and icons match the references.
- Switching tabs does not reset list positions or stop market updates.

### 11.3 Live Market Prices

Responsibilities:

- Display all ten stocks.
- Display LTP, absolute change, percentage change, and direction.
- Display advance and decline counts.
- Display and change the active feed interval.
- Navigate from a stock to the Trade feature.

Architecture:

```text
MarketView
├── MarketController
│   ├── MarketDataService
│   └── openTrade(symbol)
└── MarketStockRow
    └── observes quoteFor(symbol)
```

Acceptance gate:

- Values remain consistent with other features.
- Price flashes follow direction and configuration.
- At stress speed, scrolling and navigation remain responsive.
- Updating one symbol does not rebuild unrelated rows.

### 11.4 Watchlist

Responsibilities:

- Display saved watchlist tabs.
- Display stocks in persisted order.
- Reorder stocks using drag and drop.
- Remove a stock from the selected list.
- Navigate to Add Stocks and Trade.
- Display the empty state.

Architecture:

```text
WatchlistView
├── WatchlistController
│   ├── WatchlistRepository
│   ├── MarketDataService
│   ├── selectWatchlist(id)
│   ├── reorderStock(oldIndex, newIndex)
│   └── removeStock(symbol)
└── WatchlistStockRow
    └── observes quoteFor(symbol)
```

Acceptance gate:

- Reordering persists after restart.
- The same stock shows the same quote in every watchlist.
- Removing a stock does not affect holdings or other watchlists.
- Dragging remains stable while prices update.

### 11.5 Manage Watchlists

Responsibilities:

- Create, rename, and delete watchlists.
- Validate empty, duplicate, and length-invalid names.
- Preserve holdings and order history during deletion.
- Display the saved-list count and empty state.

Architecture:

```text
ManageWatchlistsView
└── ManageWatchlistsController
    ├── WatchlistRepository
    ├── create(name)
    ├── rename(id, name)
    └── delete(id)
```

Acceptance gate:

- CRUD operations persist after restart.
- Duplicate names are rejected case-insensitively.
- Deleting a list does not mutate financial state.

### 11.6 Add Stocks

Responsibilities:

- Display all ten supported stocks.
- Filter by stock symbol or company name.
- Show whether each stock is already included.
- Add a stock once to the selected watchlist.
- Display the current added count.

Architecture:

```text
AddStocksView
└── AddStocksController
    ├── WatchlistRepository
    ├── MarketDataService
    ├── query
    └── toggleOrAdd(symbol)
```

Acceptance gate:

- Duplicate additions are impossible.
- Filtering is case-insensitive.
- Added state and counts update immediately and persist.

### 11.7 Buy and Sell Order Ticket

Responsibilities:

- Display and change the selected stock.
- Display live LTP and current holding quantity.
- Select Buy or Sell.
- Accept positive whole-number quantities.
- Provide quantity presets.
- Display estimated order value and available wallet balance.
- Validate and submit an order once.

Architecture:

```text
OrderTicketView
└── OrderTicketController
    ├── MarketDataService
    ├── TradingService
    ├── selectedSymbol
    ├── selectedSide
    ├── quantity
    ├── estimatedValue
    └── submitOrder()
```

`TradingService` performs the authoritative execution. The controller only coordinates input and presentation.

Acceptance gate:

- Zero, negative, fractional, empty, and malformed quantities are rejected.
- Buy orders cannot exceed wallet balance.
- Sell orders cannot exceed held quantity.
- The latest submission-time price is used.
- Multiple rapid taps create only one order.
- Failed orders do not change persisted state.

### 11.8 Trading Execution Service

Responsibilities:

- Serialize order execution.
- Read the latest quote.
- Validate funds or holdings.
- Calculate order value and weighted average price.
- Update wallet, holdings, and order history.
- Remove zero-quantity holdings.
- Persist one complete ledger revision.
- Return a typed success or failure result.

Execution flow:

```mermaid
sequenceDiagram
    participant C as OrderTicketController
    participant T as TradingService
    participant M as MarketDataService
    participant R as TradingRepository
    C->>T: execute(command)
    T->>M: latestQuote(symbol)
    T->>R: currentLedger()
    T->>T: validate and calculate
    T->>R: persist(updatedLedger)
    R-->>T: committed revision
    T-->>C: OrderExecutionResult
```

### 11.9 Order Confirmation

Responsibilities:

- Render the immutable execution result.
- Display symbol, side, quantity, price, time, total value, and updated wallet.
- Navigate to Holdings or Order History.
- Prevent confirmation data from changing when live prices tick.

Acceptance gate:

- Values exactly match the committed order.
- Live ticks do not alter execution details.
- Back and action navigation behave predictably.

### 11.10 Order History

Responsibilities:

- Display persisted orders newest first.
- Filter by All, Buy, or Sell.
- Render exact execution values and timestamps.
- Display an empty state when no orders exist.

Architecture:

```text
OrderHistoryView
└── OrderHistoryController
    ├── TradingRepository
    ├── selectedFilter
    └── filteredOrders
```

Acceptance gate:

- Filters return correct orders.
- History persists after restart.
- Reset behavior follows the approved product rule.

### 11.11 Holdings and Portfolio

Responsibilities:

- Display holdings with quantity, average cost, LTP, value, and P&L.
- Display aggregate invested value, current value, and unrealized P&L.
- Sort by P&L, value, or symbol.
- Re-sort as relevant live prices change.
- Navigate to Trade with the stock preselected.
- Display the empty portfolio state.

Architecture:

```text
HoldingsView
└── HoldingsController
    ├── TradingRepository
    ├── MarketDataService
    ├── portfolioSummary
    ├── sortedHoldings
    └── selectSort(sortType)
```

Acceptance gate:

- Aggregate totals reconcile with holding rows.
- Additional buys calculate the correct weighted average.
- Selling all shares removes the holding.
- Sorting uses current calculated values.

### 11.12 Feed and Controls

Responsibilities:

- Show market-feed running state.
- Configure 1.5s, 500ms, or 200ms intervals.
- Enable or disable price flashes.
- Navigate to Manage Watchlists and Order History.
- Display wallet and local-persistence status.
- Reset the wallet through a confirmed destructive action.

Architecture:

```text
FeedControlsView
└── FeedControlsController
    ├── MarketDataService
    ├── SettingsRepository
    ├── TradingRepository
    ├── setFeedInterval(interval)
    ├── setPriceFlashes(enabled)
    └── resetWallet()
```

Acceptance gate:

- Configuration changes apply immediately.
- Configuration persists after restart.
- Disabling flashes does not stop prices.
- Reset behavior is confirmed, deterministic, and tested.

## 12. Implementation Phases

### Phase 1 — Foundation and Design System

- Replace the default counter application.
- Add required dependencies.
- Create the feature-first directory structure.
- Add Hive bootstrap and adapters.
- Add GetX root configuration, bindings, and routes.
- Implement exact design tokens, bundled Inter fonts, formatters, and shared components.
- Add baseline responsive and golden-test infrastructure.

### Phase 2 — Application Shell

- Implement the responsive shared scaffold.
- Implement the four-item bottom navigation.
- Preserve feature state with `IndexedStack`.
- Add routed secondary screens.

### Phase 3 — Market Engine and Live Market Prices

- Implement stock definitions and quotes.
- Implement the centralized market engine.
- Implement intervals and price flashes.
- Implement the Market screen.
- Add performance and rebuild-isolation tests.

### Phase 4 — Watchlist

- Implement repository, controller, tabs, live rows, reordering, removal, empty state, and Trade navigation.

### Phase 5 — Manage Watchlists

- Implement create, rename, delete, validation, persistence, and deletion safeguards.

### Phase 6 — Add Stocks

- Implement search, added state, duplicate prevention, counts, and persistence.

### Phase 7 — Order Ticket and Trading Service

- Implement ticket inputs, live estimates, validation, serialized execution, ledger persistence, and tests.

### Phase 8 — Order Confirmation

- Implement immutable confirmation details and post-order navigation.

### Phase 9 — Order History

- Implement persistent history, filters, order cards, and empty state.

### Phase 10 — Holdings and Portfolio

- Implement live valuations, summary calculations, sorting, navigation, and empty state.

### Phase 11 — Feed and Controls

- Implement feed configuration, flash settings, persistence status, quick navigation, and wallet reset.

### Phase 12 — Cross-Feature Verification and Delivery

- Run complete integration, persistence, performance, responsive, and visual verification.
- Verify Android and iOS builds.
- Complete README and submission documentation.

## 13. Testing Strategy

### 13.1 Unit Tests

- Currency and percentage formatting.
- Quote calculations.
- Feed interval switching.
- Watchlist validation and ordering.
- Order validation.
- Buy and sell ledger transitions.
- Weighted average acquisition price.
- Holding removal at zero quantity.
- Portfolio totals and sorting.
- Hive serialization and recovery.

### 13.2 Widget Tests

- Responsive rendering at compact, reference, and large widths.
- Tab and route navigation.
- Input and inline error states.
- Watchlist drag and drop.
- Price flash enabled and disabled behavior.
- Order submission locking.
- Empty states.
- Sorting and filtering controls.

### 13.3 Golden Tests

Create reference golden tests for:

- Watchlist.
- Live Market Prices.
- Buy & Sell Order Ticket.
- Holdings & Portfolio.
- Manage Watchlists.
- Add Stocks.
- Order Confirmation.
- Feed & Controls.
- Order History.

### 13.4 Integration Tests

- Create a watchlist, add stocks, reorder, restart, and verify restoration.
- Open Trade from Watchlist and execute a buy.
- Verify wallet, holding, confirmation, and order history.
- Execute an additional buy and verify weighted average cost.
- Execute a partial sell and verify wallet and quantity.
- Sell all shares and verify holding removal.
- Switch feed speed and flash configuration, restart, and verify restoration.

### 13.5 Performance Checks

- Run the 200 ms feed with all ten stocks updating.
- Scroll Market, Watchlist, and Holdings during updates.
- Confirm unrelated rows do not rebuild.
- Confirm no timer or controller remains after disposal.
- Confirm navigation and input remain responsive.

## 14. Per-Feature Quality Gate

Before handover, every implementation unit must pass a focused review for:

- Visual fidelity against PNG and HTML references.
- Responsive behavior and overflow safety.
- Architecture and responsibility boundaries.
- Code duplication and unnecessary complexity.
- Naming, formatting, and Dartdoc coverage.
- Controller, timer, subscription, focus, and text-controller disposal.
- Reactive rebuild scope.
- Validation and error states.
- Relevant unit, widget, and golden tests.
- `flutter analyze` for the changed scope.
- Regression impact on completed features.

## 15. Feature Handover Contract

Every feature handover must contain:

1. What was implemented.
2. Files created or changed.
3. Architecture and state flow.
4. Why the approach was selected.
5. Important decisions and trade-offs.
6. Complexity and potential failure points.
7. Exact manual test checklist.
8. Automated checks performed and results.
9. Known limitations, if any.
10. Submission-readiness status.

## 16. Completion Criteria

The application is complete only when:

- All supplied screens are implemented with approved production wording.
- Components match the supplied design system, HTML, and PNG references.
- The application works across supported screen sizes without redesigning the reference components.
- Live prices and configurable price flashes work consistently across features.
- Watchlists, settings, wallet, holdings, and order history persist correctly.
- All financial calculations reconcile exactly.
- Invalid and duplicate orders cannot mutate financial state.
- Android and iOS builds succeed.
- Static analysis, automated tests, and agreed visual checks pass.
- README and submission documentation are complete.
