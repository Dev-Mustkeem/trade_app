import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:trade_app/app.dart';
import 'package:trade_app/features/market/models/feed_interval.dart';
import 'package:trade_app/features/market/repositories/market_settings_repository.dart';
import 'package:trade_app/features/market/services/market_data_service.dart';
import 'package:trade_app/features/trading/models/trading_ledger.dart';
import 'package:trade_app/features/trading/repositories/trading_repository.dart';
import 'package:trade_app/features/trading/services/trading_service.dart';
import 'package:trade_app/features/watchlist/models/watchlist.dart';
import 'package:trade_app/features/watchlist/repositories/watchlist_repository.dart';

/// Captures stable reference frames for the completed Phase 12 surfaces.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => Get.testMode = true);

  tearDown(() {
    if (Get.isRegistered<MarketDataService>()) {
      Get.find<MarketDataService>().onClose();
    }
    Get.reset();
  });

  testWidgets('Watchlist golden', (WidgetTester tester) async {
    final MarketDataService market = await _pumpApp(tester);
    await expectLater(
      find.byType(TradeApplication),
      matchesGoldenFile('goldens/phase12_watchlist.png'),
    );
    market.onClose();
  });

  testWidgets('Market golden', (WidgetTester tester) async {
    final MarketDataService market = await _pumpApp(tester);
    await tester.tap(find.text('Market'));
    await tester.pump();
    await expectLater(
      find.byType(TradeApplication),
      matchesGoldenFile('goldens/phase12_market.png'),
    );
    market.onClose();
  });

  testWidgets('Holdings golden', (WidgetTester tester) async {
    final MarketDataService market = await _pumpApp(tester);
    await tester.tap(find.text('Holdings'));
    await tester.pump();
    await expectLater(
      find.byType(TradeApplication),
      matchesGoldenFile('goldens/phase12_holdings.png'),
    );
    market.onClose();
  });

  testWidgets('Feed and Controls golden', (WidgetTester tester) async {
    final MarketDataService market = await _pumpApp(tester);
    await tester.tap(find.text('Market'));
    await tester.pump();
    await tester.tap(find.byTooltip('Feed & Controls'));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(TradeApplication),
      matchesGoldenFile('goldens/phase12_feed_controls.png'),
    );
    market.onClose();
  });
}

Future<MarketDataService> _pumpApp(WidgetTester tester) async {
  await tester.binding.setSurfaceSize(const Size(390, 844));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final MarketDataService market = MarketDataService(
    _MemorySettings(),
    random: Random(1),
  );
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
  await tester.pump();
  return market;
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
  @override
  FeedInterval readFeedInterval() => FeedInterval.normal;

  @override
  bool readPriceFlashesEnabled() => true;

  @override
  Future<void> saveFeedInterval(FeedInterval value) async {}

  @override
  Future<void> savePriceFlashesEnabled(bool value) async {}
}
