import 'package:flutter/widgets.dart';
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

/// Verifies root dependency wiring and persistent destination navigation.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    Get.testMode = true;
  });

  tearDown(() {
    Get.reset();
  });

  testWidgets('opens the Market destination from the application shell', (
    WidgetTester tester,
  ) async {
    final MarketDataService service = await _registerDependencies();

    await tester.pumpWidget(const TradeApplication());
    expect(find.text('Watchlist'), findsNWidgets(2));

    await tester.tap(find.text('Market'));
    await tester.pump();

    expect(find.text('Market'), findsNWidgets(2));
    expect(find.text('10 NSE stocks'), findsOneWidget);
    expect(find.text('RELIANCE'), findsOneWidget);

    service.onClose();
  });

  testWidgets('opens Add Stocks and persists a selected stock', (
    WidgetTester tester,
  ) async {
    final MarketDataService service = await _registerDependencies();

    await tester.pumpWidget(const TradeApplication());
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();

    expect(find.text('Add Stocks'), findsOneWidget);
    expect(find.text('5 / 10 added'), findsOneWidget);

    final Finder sbinRow = find.byKey(const ValueKey<String>('add-stock-SBIN'));
    await tester.tap(find.descendant(of: sbinRow, matching: find.text('Add')));
    await tester.pump();

    expect(find.text('6 / 10 added'), findsOneWidget);
    expect(
      find.descendant(of: sbinRow, matching: find.text('Added')),
      findsOneWidget,
    );

    await tester.tap(find.byTooltip('Back to Watchlist'));
    await tester.pumpAndSettle();
    expect(find.text('6 of 10 stocks · Drag to reorder'), findsOneWidget);

    service.onClose();
  });

  testWidgets('opens Manage Watchlists from the contextual header action', (
    WidgetTester tester,
  ) async {
    final MarketDataService service = await _registerDependencies();

    await tester.pumpWidget(const TradeApplication());
    await tester.tap(find.byTooltip('Manage Watchlists'));
    await tester.pumpAndSettle();

    expect(find.text('Manage Watchlists'), findsOneWidget);
    expect(find.text('Create Watchlist'), findsOneWidget);
    expect(find.text('3 Lists'), findsOneWidget);

    await tester.tap(find.byTooltip('Back to Watchlist'));
    await tester.pumpAndSettle();
    expect(find.text('Watchlist'), findsNWidgets(2));

    service.onClose();
  });

  testWidgets('opens Trade with a stock preselected from Watchlist', (
    WidgetTester tester,
  ) async {
    final MarketDataService service = await _registerDependencies();

    await tester.pumpWidget(const TradeApplication());
    await tester.tap(find.text('RELIANCE'));
    await tester.pump();

    expect(find.text('Trade'), findsNWidgets(2));
    expect(find.text('Live LTP'), findsOneWidget);
    expect(find.text('Held: 12 shares'), findsOneWidget);
    expect(find.text('₹29,456.00'), findsOneWidget);
    await tester.drag(
      find.descendant(
        of: find.byKey(const Key('trade-feature-slot')),
        matching: find.byType(ListView),
      ),
      const Offset(0, -400),
    );
    await tester.pump();
    expect(find.text('Place Buy Order · RELIANCE'), findsOneWidget);

    service.onClose();
  });

  testWidgets('renders the order ticket without overflow at compact width', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 700));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final MarketDataService service = await _registerDependencies();

    await tester.pumpWidget(const TradeApplication());
    expect(tester.takeException(), isNull, reason: 'Initial shell overflowed.');
    await tester.tap(find.text('Trade'));
    await tester.pump();

    expect(find.text('Selected Stock'), findsOneWidget);
    expect(find.text('Live LTP'), findsOneWidget);
    expect(tester.takeException(), isNull, reason: 'Order ticket overflowed.');

    service.onClose();
  });

  testWidgets('opens immutable confirmation after a successful order', (
    WidgetTester tester,
  ) async {
    final MarketDataService service = await _registerDependencies();

    await tester.pumpWidget(const TradeApplication());
    await tester.tap(find.text('Trade'));
    await tester.pump();
    await tester.drag(
      find.descendant(
        of: find.byKey(const Key('trade-feature-slot')),
        matching: find.byType(ListView),
      ),
      const Offset(0, -400),
    );
    await tester.pump();
    final Finder submitButton = find.text('Place Buy Order · RELIANCE');
    await tester.ensureVisible(submitButton);
    await tester.pump();
    await tester.tap(submitButton);
    await tester.pumpAndSettle();

    expect(find.text('Order Executed'), findsOneWidget);
    expect(find.text('BUY · MARKET'), findsOneWidget);
    expect(find.text('10 shares'), findsOneWidget);
    expect(find.text('₹29,456.00'), findsOneWidget);
    expect(find.text('₹1,20,544.00'), findsOneWidget);

    await tester.tap(find.text('View Portfolio Holdings'));
    await tester.pumpAndSettle();
    expect(find.text('Holdings'), findsNWidgets(2));
    expect(find.text('22 qty · Avg ₹2,855.27'), findsOneWidget);

    service.onClose();
  });

  testWidgets('opens persisted history from order confirmation', (
    WidgetTester tester,
  ) async {
    final MarketDataService service = await _registerDependencies();

    await tester.pumpWidget(const TradeApplication());
    await tester.tap(find.text('Trade'));
    await tester.pump();
    await tester.drag(
      find.descendant(
        of: find.byKey(const Key('trade-feature-slot')),
        matching: find.byType(ListView),
      ),
      const Offset(0, -400),
    );
    await tester.pump();
    final Finder submitButton = find.text('Place Buy Order · RELIANCE');
    await tester.ensureVisible(submitButton);
    await tester.pump();
    await tester.tap(submitButton);
    await tester.pumpAndSettle();
    await tester.tap(find.text('View Order History'));
    await tester.pumpAndSettle();

    expect(find.text('Order History'), findsOneWidget);
    expect(find.text('Executed market orders'), findsOneWidget);
    expect(find.text('1 Order'), findsOneWidget);
    expect(find.text('RELIANCE'), findsOneWidget);
    expect(find.text('₹29,456.00'), findsWidgets);

    service.onClose();
  });

  testWidgets('opens Holdings and preselects a position for Trade', (
    WidgetTester tester,
  ) async {
    final MarketDataService service = await _registerDependencies();

    await tester.pumpWidget(const TradeApplication());
    await tester.tap(find.text('Holdings'));
    await tester.pump();

    expect(find.text('₹2,08,586.75'), findsOneWidget);
    expect(find.text('7 Stocks'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey<String>('holding-RELIANCE')));
    await tester.pump();

    expect(find.text('Trade'), findsNWidgets(2));
    expect(find.text('Held: 12 shares'), findsOneWidget);
    service.onClose();
  });
}

/// Registers initialized root dependencies and returns the owned market service.
Future<MarketDataService> _registerDependencies() async {
  final MarketDataService service = MarketDataService(
    _MemoryMarketSettingsRepository(),
  );
  await service.initialize();
  Get.put<MarketDataService>(service, permanent: true);
  final _MemoryTradingRepository tradingRepository = _MemoryTradingRepository();
  final TradingService trading = TradingService(tradingRepository, service);
  await trading.initialize();
  Get.put<TradingService>(trading, permanent: true);
  Get.put<WatchlistRepository>(_MemoryWatchlistRepository(), permanent: true);
  return service;
}

/// In-memory ledger persistence for root application tests.
class _MemoryTradingRepository implements TradingRepository {
  TradingLedger _ledger = SeedTradingLedger.create();

  @override
  Future<void> initialize() async {}

  @override
  TradingLedger read() => _ledger;

  @override
  Future<void> save(TradingLedger ledger) async {
    _ledger = ledger;
  }
}

/// Supplies the canonical watchlists to the root application test.
class _MemoryWatchlistRepository implements WatchlistRepository {
  @override
  Future<void> initialize() async {}

  @override
  List<Watchlist> readAll() => SeedWatchlists.all;

  @override
  Future<void> saveAll(List<Watchlist> watchlists) async {}
}

/// Stores market preferences in memory for application-shell tests.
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
