import 'package:flutter_test/flutter_test.dart';
import 'package:trade_app/features/market/models/feed_interval.dart';
import 'package:trade_app/features/market/repositories/market_settings_repository.dart';
import 'package:trade_app/features/market/services/market_data_service.dart';
import 'package:trade_app/features/trading/controllers/order_history_controller.dart';
import 'package:trade_app/features/trading/models/order_history_filter.dart';
import 'package:trade_app/features/trading/models/order_side.dart';
import 'package:trade_app/features/trading/models/trade_order.dart';
import 'package:trade_app/features/trading/models/trading_ledger.dart';
import 'package:trade_app/features/trading/repositories/trading_repository.dart';
import 'package:trade_app/features/trading/services/trading_service.dart';

/// Verifies newest-first ordering and side filters for committed orders.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'sorts persisted orders newest first and applies side filters',
    () async {
      final _HistoryHarness harness = await _HistoryHarness.create();

      expect(
        harness.controller.visibleOrders.map((TradeOrder order) => order.id),
        <String>['new-buy', 'sell', 'old-buy'],
      );

      harness.controller.selectFilter(OrderHistoryFilter.buy);
      expect(
        harness.controller.visibleOrders.map((TradeOrder order) => order.id),
        <String>['new-buy', 'old-buy'],
      );

      harness.controller.selectFilter(OrderHistoryFilter.sell);
      expect(harness.controller.visibleOrders.single.id, 'sell');
      harness.dispose();
    },
  );
}

/// Initialized market, ledger, and controller dependencies for history tests.
class _HistoryHarness {
  const _HistoryHarness(this.marketData, this.controller);

  final MarketDataService marketData;
  final OrderHistoryController controller;

  /// Creates a controller backed by three chronological persisted orders.
  static Future<_HistoryHarness> create() async {
    final MarketDataService marketData = MarketDataService(
      _MemoryMarketSettingsRepository(),
    );
    await marketData.initialize();
    final TradingService trading = TradingService(
      _MemoryTradingRepository(_ledger()),
      marketData,
    );
    await trading.initialize();
    return _HistoryHarness(marketData, OrderHistoryController(trading));
  }

  /// Releases the market timer owned by this harness.
  void dispose() => marketData.onClose();
}

/// Creates chronological order data used to verify reverse presentation.
TradingLedger _ledger() {
  final TradingLedger seeded = SeedTradingLedger.create();
  return TradingLedger(
    walletBalancePaise: seeded.walletBalancePaise,
    holdings: seeded.holdings,
    orders: <TradeOrder>[
      TradeOrder(
        id: 'old-buy',
        symbol: 'INFY',
        side: OrderSide.buy,
        quantity: 1,
        executionPricePaise: 179000,
        orderValuePaise: 179000,
        executedAt: DateTime(2026, 12, 7, 15, 12),
      ),
      TradeOrder(
        id: 'sell',
        symbol: 'TCS',
        side: OrderSide.sell,
        quantity: 2,
        executionPricePaise: 411840,
        orderValuePaise: 823680,
        executedAt: DateTime(2026, 12, 8, 9, 54),
      ),
      TradeOrder(
        id: 'new-buy',
        symbol: 'RELIANCE',
        side: OrderSide.buy,
        quantity: 10,
        executionPricePaise: 294560,
        orderValuePaise: 2945600,
        executedAt: DateTime(2026, 12, 8, 10, 8),
      ),
    ],
    revision: 3,
  );
}

/// Mutable in-memory ledger repository for controller tests.
class _MemoryTradingRepository implements TradingRepository {
  _MemoryTradingRepository(this.ledger);

  TradingLedger ledger;

  @override
  Future<void> initialize() async {}

  @override
  TradingLedger read() => ledger;

  @override
  Future<void> save(TradingLedger value) async {
    ledger = value;
  }
}

/// Default in-memory market preferences required by TradingService.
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
