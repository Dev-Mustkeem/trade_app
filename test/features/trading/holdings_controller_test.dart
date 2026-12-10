import 'package:flutter_test/flutter_test.dart';
import 'package:trade_app/features/market/models/feed_interval.dart';
import 'package:trade_app/features/market/repositories/market_settings_repository.dart';
import 'package:trade_app/features/market/services/market_data_service.dart';
import 'package:trade_app/features/trading/controllers/holdings_controller.dart';
import 'package:trade_app/features/trading/models/holding_position.dart';
import 'package:trade_app/features/trading/models/holding_sort.dart';
import 'package:trade_app/features/trading/models/order_command.dart';
import 'package:trade_app/features/trading/models/order_side.dart';
import 'package:trade_app/features/trading/models/trading_ledger.dart';
import 'package:trade_app/features/trading/repositories/trading_repository.dart';
import 'package:trade_app/features/trading/services/trading_service.dart';

/// Verifies portfolio reconciliation, sorting, and ledger-driven updates.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('calculates exact reference totals and sorting strategies', () async {
    final _HoldingsHarness harness = await _HoldingsHarness.create();

    final PortfolioSummary summary = harness.controller.summary;
    expect(summary.stockCount, 7);
    expect(summary.investedValuePaise, 20095000);
    expect(summary.currentValuePaise, 20858675);
    expect(summary.unrealizedProfitLossPaise, 763675);
    expect(summary.unrealizedProfitLossPercentage, closeTo(3.8003, 0.0001));
    expect(harness.controller.positions.first.holding.symbol, 'RELIANCE');

    harness.controller.selectSort(HoldingSort.value);
    expect(harness.controller.positions.first.holding.symbol, 'RELIANCE');
    expect(harness.controller.positions.last.holding.symbol, 'TCS');

    harness.controller.selectSort(HoldingSort.symbol);
    expect(harness.controller.positions.first.holding.symbol, 'BHARTIARTL');
    expect(harness.controller.positions.last.holding.symbol, 'TCS');

    harness.controller.openTrade('INFY');
    expect(harness.openedSymbol, 'INFY');
    harness.dispose();
  });

  test(
    'reflects committed sell transactions without stale positions',
    () async {
      final _HoldingsHarness harness = await _HoldingsHarness.create();

      await harness.trading.execute(
        const OrderCommand(symbol: 'TCS', side: OrderSide.sell, quantity: 5),
      );

      expect(
        harness.controller.positions.any(
          (HoldingPosition item) => item.holding.symbol == 'TCS',
        ),
        isFalse,
      );
      expect(harness.controller.summary.stockCount, 6);
      harness.dispose();
    },
  );
}

/// Initialized dependencies for portfolio controller tests.
class _HoldingsHarness {
  _HoldingsHarness(
    this.marketData,
    this.trading,
    this.controller,
    this.openedSymbol,
  );

  final MarketDataService marketData;
  final TradingService trading;
  final HoldingsController controller;
  String? openedSymbol;

  /// Creates the reference ledger and live market dependencies.
  static Future<_HoldingsHarness> create() async {
    final MarketDataService marketData = MarketDataService(
      _MemoryMarketSettingsRepository(),
    );
    await marketData.initialize();
    final TradingService trading = TradingService(
      _MemoryTradingRepository(),
      marketData,
    );
    await trading.initialize();
    late _HoldingsHarness harness;
    final HoldingsController controller = HoldingsController(
      trading,
      marketData,
      (String symbol) => harness.openedSymbol = symbol,
    );
    harness = _HoldingsHarness(marketData, trading, controller, null);
    return harness;
  }

  /// Releases the active market timer.
  void dispose() => marketData.onClose();
}

/// Mutable in-memory ledger persistence for portfolio tests.
class _MemoryTradingRepository implements TradingRepository {
  TradingLedger ledger = SeedTradingLedger.create();

  @override
  Future<void> initialize() async {}

  @override
  TradingLedger read() => ledger;

  @override
  Future<void> save(TradingLedger value) async {
    ledger = value;
  }
}

/// Default market preferences required by the live price service.
class _MemoryMarketSettingsRepository implements MarketSettingsRepository {
  @override
  FeedInterval readFeedInterval() => FeedInterval.normal;

  @override
  bool readPriceFlashesEnabled() => true;

  @override
  Future<void> saveFeedInterval(FeedInterval interval) async {}

  @override
  Future<void> savePriceFlashesEnabled(bool enabled) async {}
}
