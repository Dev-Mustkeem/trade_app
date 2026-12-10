import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:trade_app/core/theme/app_theme.dart';
import 'package:trade_app/features/market/models/feed_interval.dart';
import 'package:trade_app/features/market/repositories/market_settings_repository.dart';
import 'package:trade_app/features/market/services/market_data_service.dart';
import 'package:trade_app/features/watchlist/controllers/watchlist_controller.dart';
import 'package:trade_app/features/watchlist/models/watchlist.dart';
import 'package:trade_app/features/watchlist/repositories/watchlist_repository.dart';
import 'package:trade_app/features/watchlist/views/watchlist_view.dart';

/// Verifies the Watchlist reference content and primary interactions.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    Get.testMode = true;
  });

  tearDown(() {
    Get.reset();
  });

  testWidgets('renders reference content and switches watchlists', (
    WidgetTester tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    final _WatchlistHarness harness = await _pumpWatchlist(tester);

    expect(find.text('Core Nifty'), findsOneWidget);
    expect(find.text('5 of 10 stocks · Drag to reorder'), findsOneWidget);
    expect(find.text('RELIANCE'), findsOneWidget);
    expect(find.text('₹2,945.60'), findsOneWidget);

    await tester.tap(find.text('Banking'));
    await tester.pump();
    expect(find.text('3 of 10 stocks · Drag to reorder'), findsOneWidget);
    expect(find.text('SBIN'), findsOneWidget);

    await tester.ensureVisible(find.text('Ideas'));
    await tester.tap(find.text('Ideas'));
    await tester.pump();
    expect(find.text('0 of 10 stocks'), findsOneWidget);
    expect(find.text('No stocks in Ideas'), findsOneWidget);
    expect(find.text('Add Stocks'), findsOneWidget);

    harness.marketData.onClose();
  });

  testWidgets('persists ordering from the dedicated drag handle', (
    WidgetTester tester,
  ) async {
    final _WatchlistHarness harness = await _pumpWatchlist(tester);

    final TestGesture gesture = await tester.startGesture(
      tester.getCenter(find.byIcon(Icons.drag_indicator_rounded).first),
    );
    await gesture.moveBy(const Offset(0, 180));
    await tester.pump();
    expect(tester.takeException(), isNull);
    await gesture.up();
    await tester.pump(const Duration(milliseconds: 300));

    expect(
      harness.repository.records.first.stockSymbols.first,
      isNot('RELIANCE'),
    );
    expect(
      harness.repository.records.first.stockSymbols,
      containsAll(<String>['RELIANCE', 'TCS', 'INFY', 'HDFCBANK', 'ICICIBANK']),
    );
    harness.marketData.onClose();
  });

  testWidgets('opens Trade with the tapped symbol', (
    WidgetTester tester,
  ) async {
    final _WatchlistHarness harness = await _pumpWatchlist(tester);

    await tester.tap(find.text('RELIANCE'));

    expect(harness.openedTradeSymbol, 'RELIANCE');
    harness.marketData.onClose();
  });

  testWidgets('removes a stock through the swipe interaction', (
    WidgetTester tester,
  ) async {
    final _WatchlistHarness harness = await _pumpWatchlist(tester);

    await tester.fling(
      find.byKey(const Key('remove-core-nifty-RELIANCE')),
      const Offset(-360, 0),
      1200,
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('RELIANCE'), findsNothing);
    expect(find.text('4 of 10 stocks · Drag to reorder'), findsOneWidget);
    expect(
      harness.repository.records.first.stockSymbols,
      isNot(contains('RELIANCE')),
    );
    harness.marketData.onClose();
  });

  testWidgets('does not overflow at compact width', (
    WidgetTester tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 700);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    final _WatchlistHarness harness = await _pumpWatchlist(tester);

    expect(tester.takeException(), isNull);
    expect(find.text('Add'), findsOneWidget);
    expect(find.text('₹2,945.60'), findsOneWidget);
    harness.marketData.onClose();
  });
}

/// Pumps the Watchlist view with initialized in-memory dependencies.
Future<_WatchlistHarness> _pumpWatchlist(WidgetTester tester) async {
  final _MemoryWatchlistRepository repository = _MemoryWatchlistRepository();
  final MarketDataService marketData = MarketDataService(
    _MemoryMarketSettingsRepository(),
  );
  await marketData.initialize();
  final _WatchlistHarness harness = _WatchlistHarness(
    repository: repository,
    marketData: marketData,
  );
  Get.put<WatchlistController>(
    WatchlistController(
      repository,
      marketData,
      (String symbol) => harness.openedTradeSymbol = symbol,
      (String id) => harness.openedAddWatchlistId = id,
    ),
  );

  await tester.pumpWidget(
    GetMaterialApp(
      theme: AppTheme.light,
      home: const Scaffold(body: WatchlistView()),
    ),
  );
  return harness;
}

/// Captures dependencies and navigation results for widget tests.
class _WatchlistHarness {
  /// Creates a harness with [repository] and [marketData].
  _WatchlistHarness({required this.repository, required this.marketData});

  /// Mutable in-memory persistence.
  final _MemoryWatchlistRepository repository;

  /// Initialized quote source owned by the test.
  final MarketDataService marketData;

  /// Symbol dispatched to Trade.
  String? openedTradeSymbol;

  /// Watchlist dispatched to Add Stocks.
  String? openedAddWatchlistId;
}

/// In-memory watchlist persistence for widget tests.
class _MemoryWatchlistRepository implements WatchlistRepository {
  /// Creates a mutable copy of the canonical seed collection.
  _MemoryWatchlistRepository()
    : records = SeedWatchlists.all
          .map(
            (Watchlist item) =>
                item.copyWith(stockSymbols: List<String>.of(item.stockSymbols)),
          )
          .toList();

  /// Current persisted collection.
  List<Watchlist> records;

  @override
  Future<void> initialize() async {}

  @override
  List<Watchlist> readAll() => records;

  @override
  Future<void> saveAll(List<Watchlist> watchlists) async {
    records = List<Watchlist>.of(watchlists);
  }
}

/// In-memory market preference defaults for widget tests.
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
