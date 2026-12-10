import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:trade_app/core/theme/app_theme.dart';
import 'package:trade_app/features/market/models/feed_interval.dart';
import 'package:trade_app/features/market/repositories/market_settings_repository.dart';
import 'package:trade_app/features/market/services/market_data_service.dart';
import 'package:trade_app/features/trading/controllers/order_history_controller.dart';
import 'package:trade_app/features/trading/models/order_side.dart';
import 'package:trade_app/features/trading/models/trade_order.dart';
import 'package:trade_app/features/trading/models/trading_ledger.dart';
import 'package:trade_app/features/trading/repositories/trading_repository.dart';
import 'package:trade_app/features/trading/services/trading_service.dart';
import 'package:trade_app/features/trading/views/order_history_view.dart';

/// Verifies Order History reference content, filtering, and empty behavior.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    Get.testMode = true;
  });

  tearDown(Get.reset);

  testWidgets('renders persisted orders and filters by side', (
    WidgetTester tester,
  ) async {
    final MarketDataService marketData = await _pumpHistory(
      tester,
      orders: _referenceOrders(),
    );

    expect(find.text('Order History'), findsOneWidget);
    expect(find.text('Executed market orders'), findsOneWidget);
    expect(find.text('4 Orders'), findsOneWidget);
    expect(find.text('RELIANCE'), findsOneWidget);
    expect(find.text('TCS'), findsOneWidget);
    expect(find.text('08 Dec, 10:08'), findsOneWidget);
    expect(find.text('₹29,456.00'), findsOneWidget);

    await tester.tap(find.text('Sell'));
    await tester.pump();
    expect(find.text('1 Order'), findsOneWidget);
    expect(find.text('TCS'), findsOneWidget);
    expect(find.text('RELIANCE'), findsNothing);

    await tester.tap(find.text('Buy'));
    await tester.pump();
    expect(find.text('3 Orders'), findsOneWidget);
    expect(find.text('TCS'), findsNothing);
    expect(find.text('RELIANCE'), findsOneWidget);
    marketData.onClose();
  });

  testWidgets('shows an empty state and remains usable at compact width', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final MarketDataService marketData = await _pumpHistory(
      tester,
      orders: const <TradeOrder>[],
    );

    expect(find.text('0 Orders'), findsOneWidget);
    expect(find.text('No orders yet'), findsOneWidget);
    expect(tester.takeException(), isNull);
    marketData.onClose();
  });

  testWidgets('renders order cards without overflow at compact width', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final MarketDataService marketData = await _pumpHistory(
      tester,
      orders: _referenceOrders(),
    );

    expect(find.text('4 Orders'), findsOneWidget);
    expect(find.text('RELIANCE'), findsOneWidget);
    expect(tester.takeException(), isNull);
    marketData.onClose();
  });
}

/// Pumps Order History with a ledger containing [orders].
Future<MarketDataService> _pumpHistory(
  WidgetTester tester, {
  required List<TradeOrder> orders,
}) async {
  final MarketDataService marketData = MarketDataService(
    _MemoryMarketSettingsRepository(),
  );
  await marketData.initialize();
  final TradingLedger seeded = SeedTradingLedger.create();
  final TradingService trading = TradingService(
    _MemoryTradingRepository(
      TradingLedger(
        walletBalancePaise: seeded.walletBalancePaise,
        holdings: seeded.holdings,
        orders: orders,
        revision: orders.length,
      ),
    ),
    marketData,
  );
  await trading.initialize();
  Get.put<OrderHistoryController>(OrderHistoryController(trading));
  await tester.pumpWidget(
    GetMaterialApp(theme: AppTheme.light, home: const OrderHistoryView()),
  );
  return marketData;
}

/// Creates the four chronological orders shown in the supplied reference.
List<TradeOrder> _referenceOrders() => <TradeOrder>[
  TradeOrder(
    id: 'bharti-buy',
    symbol: 'BHARTIARTL',
    side: OrderSide.buy,
    quantity: 15,
    executionPricePaise: 151000,
    orderValuePaise: 2265000,
    executedAt: DateTime(2026, 12, 7, 11, 30),
  ),
  TradeOrder(
    id: 'infy-buy',
    symbol: 'INFY',
    side: OrderSide.buy,
    quantity: 18,
    executionPricePaise: 179000,
    orderValuePaise: 3222000,
    executedAt: DateTime(2026, 12, 7, 15, 12),
  ),
  TradeOrder(
    id: 'tcs-sell',
    symbol: 'TCS',
    side: OrderSide.sell,
    quantity: 2,
    executionPricePaise: 411840,
    orderValuePaise: 823680,
    executedAt: DateTime(2026, 12, 8, 9, 54),
  ),
  TradeOrder(
    id: 'reliance-buy',
    symbol: 'RELIANCE',
    side: OrderSide.buy,
    quantity: 10,
    executionPricePaise: 294560,
    orderValuePaise: 2945600,
    executedAt: DateTime(2026, 12, 8, 10, 8),
  ),
];

/// Mutable in-memory ledger repository for widget tests.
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

/// Default market preferences required by TradingService.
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
