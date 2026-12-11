import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:integration_test/integration_test.dart';
import 'package:trade_app/app.dart';
import 'package:trade_app/features/market/models/feed_interval.dart';
import 'package:trade_app/features/market/repositories/market_settings_repository.dart';
import 'package:trade_app/features/market/services/market_data_service.dart';
import 'package:trade_app/features/trading/models/trading_ledger.dart';
import 'package:trade_app/features/trading/repositories/trading_repository.dart';
import 'package:trade_app/features/trading/services/trading_service.dart';
import 'package:trade_app/features/watchlist/models/watchlist.dart';
import 'package:trade_app/features/watchlist/repositories/watchlist_repository.dart';

/// Exercises the primary user journey across navigation and trading state.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() {
    final MarketDataService? market = Get.isRegistered<MarketDataService>()
        ? Get.find<MarketDataService>()
        : null;
    market?.onClose();
    Get.reset();
  });

  testWidgets('trades from watchlist and restores committed state', (
    WidgetTester tester,
  ) async {
    Get.testMode = true;
    final _MemorySettings settings = _MemorySettings();
    final MarketDataService market = MarketDataService(settings);
    await market.initialize();
    final _MemoryTradingRepository ledger = _MemoryTradingRepository();
    final TradingService trading = TradingService(ledger, market);
    await trading.initialize();
    Get.put<MarketDataService>(market, permanent: true);
    Get.put<TradingService>(trading, permanent: true);
    Get.put<WatchlistRepository>(_MemoryWatchlists(), permanent: true);

    await tester.pumpWidget(const TradeApplication());
    await tester.tap(find.text('RELIANCE'));
    await tester.pump();
    await tester.drag(find.byType(ListView).last, const Offset(0, -500));
    await tester.pump();
    await tester.tap(find.text('Place Buy Order · RELIANCE'));
    await tester.pumpAndSettle();

    expect(find.text('Order Executed'), findsOneWidget);
    expect(trading.ledger.orders, hasLength(1));
    expect(trading.ledger.holdingFor('RELIANCE')!.quantity, 22);

    await tester.tap(find.text('View Portfolio Holdings'));
    await tester.pumpAndSettle();
    expect(find.textContaining('22 qty · Avg'), findsOneWidget);

    final TradingService restored = TradingService(ledger, market);
    await restored.initialize();
    expect(restored.ledger.orders, hasLength(1));
    expect(restored.ledger.holdingFor('RELIANCE')!.quantity, 22);
  });

  testWidgets('persists feed controls through the settings repository', (
    WidgetTester tester,
  ) async {
    Get.testMode = true;
    final _MemorySettings settings = _MemorySettings();
    final MarketDataService market = MarketDataService(settings);
    await market.initialize();
    final TradingService trading = TradingService(
      _MemoryTradingRepository(),
      market,
    );
    await trading.initialize();
    Get.put<MarketDataService>(market, permanent: true);
    Get.put<TradingService>(trading, permanent: true);
    Get.put<WatchlistRepository>(_MemoryWatchlists(), permanent: true);

    await tester.pumpWidget(const TradeApplication());
    await tester.tap(find.text('Market'));
    await tester.pump();
    await tester.tap(find.byTooltip('Feed & Controls'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('500ms'));
    await tester.pump();
    await tester.tap(find.text('Price flashes').hitTestable());
    await tester.pump();

    expect(settings.feedInterval, FeedInterval.fast);
    expect(settings.priceFlashesEnabled, isFalse);
  });
}

class _MemoryTradingRepository implements TradingRepository {
  TradingLedger ledger = SeedTradingLedger.create();

  @override
  Future<void> initialize() async {}

  @override
  TradingLedger read() => ledger;

  @override
  Future<void> save(TradingLedger value) async => ledger = value;
}

class _MemoryWatchlists implements WatchlistRepository {
  @override
  Future<void> initialize() async {}

  @override
  List<Watchlist> readAll() => SeedWatchlists.all;

  @override
  Future<void> saveAll(List<Watchlist> watchlists) async {}
}

class _MemorySettings implements MarketSettingsRepository {
  FeedInterval feedInterval = FeedInterval.normal;
  bool priceFlashesEnabled = true;

  @override
  FeedInterval readFeedInterval() => feedInterval;

  @override
  bool readPriceFlashesEnabled() => priceFlashesEnabled;

  @override
  Future<void> saveFeedInterval(FeedInterval value) async => feedInterval = value;

  @override
  Future<void> savePriceFlashesEnabled(bool value) async =>
      priceFlashesEnabled = value;
}
