import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:trade_app/core/theme/app_theme.dart';
import 'package:trade_app/features/market/models/feed_interval.dart';
import 'package:trade_app/features/market/repositories/market_settings_repository.dart';
import 'package:trade_app/features/market/services/market_data_service.dart';
import 'package:trade_app/features/watchlist/controllers/manage_watchlists_controller.dart';
import 'package:trade_app/features/watchlist/controllers/watchlist_controller.dart';
import 'package:trade_app/features/watchlist/models/watchlist.dart';
import 'package:trade_app/features/watchlist/repositories/watchlist_repository.dart';
import 'package:trade_app/features/watchlist/views/manage_watchlists_view.dart';

/// Verifies Manage Watchlists reference content and CRUD interactions.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    Get.testMode = true;
  });

  tearDown(() {
    Get.reset();
  });

  testWidgets('creates and validates watchlists', (WidgetTester tester) async {
    final _ManageHarness harness = await _pumpManage(tester);

    expect(find.text('Manage Watchlists'), findsOneWidget);
    expect(find.text('3 Lists'), findsOneWidget);
    expect(find.text('Core Nifty'), findsOneWidget);
    expect(find.text('Stored locally'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'Momentum Picks');
    await tester.tap(find.text('Create'));
    await tester.pump();

    expect(find.text('4 Lists'), findsOneWidget);
    expect(find.text('Momentum Picks'), findsOneWidget);
    expect(harness.repository.records.length, 4);

    await tester.enterText(find.byType(TextField).first, 'core nifty');
    await tester.tap(find.text('Create'));
    await tester.pump();
    expect(
      find.text('A watchlist with this name already exists.'),
      findsOneWidget,
    );
  });

  testWidgets('renames and deletes a saved watchlist', (
    WidgetTester tester,
  ) async {
    final _ManageHarness harness = await _pumpManage(tester);

    await tester.tap(find.byTooltip('Rename Banking'));
    await tester.pump();
    await tester.enterText(find.byType(TextField).last, 'Bank Leaders');
    await tester.tap(find.byTooltip('Save Banking'));
    await tester.pump();

    expect(find.text('Bank Leaders'), findsOneWidget);
    expect(harness.repository.records[1].name, 'Bank Leaders');

    await tester.tap(find.byTooltip('Delete Ideas'));
    await tester.pump();

    expect(find.text('2 Lists'), findsOneWidget);
    expect(find.text('Ideas'), findsNothing);
    expect(harness.repository.records.length, 2);
  });

  testWidgets('shows the empty state after deleting every list', (
    WidgetTester tester,
  ) async {
    final _ManageHarness harness = await _pumpManage(tester);

    await tester.tap(find.byTooltip('Delete Core Nifty'));
    await tester.pump();
    await tester.tap(find.byTooltip('Delete Banking'));
    await tester.pump();
    await tester.tap(find.byTooltip('Delete Ideas'));
    await tester.pump();

    expect(find.text('0 Lists'), findsOneWidget);
    expect(find.text('No watchlists yet'), findsOneWidget);
    expect(harness.repository.records, isEmpty);
  });

  testWidgets('does not overflow at compact width', (
    WidgetTester tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 700);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await _pumpManage(tester);

    expect(tester.takeException(), isNull);
    expect(find.text('Create Watchlist'), findsOneWidget);
    expect(find.text('3 Lists'), findsOneWidget);
  });
}

/// Pumps Manage Watchlists with mutable in-memory persistence.
Future<_ManageHarness> _pumpManage(WidgetTester tester) async {
  int generatedId = 0;
  final _MemoryWatchlistRepository repository = _MemoryWatchlistRepository();
  final WatchlistController watchlists = WatchlistController(
    repository,
    MarketDataService(_MemoryMarketSettingsRepository()),
    (_) {},
    (_) {},
    idGenerator: () => 'created-${generatedId++}',
  );
  Get.put<WatchlistController>(watchlists);
  final ManageWatchlistsController controller = ManageWatchlistsController(
    watchlists,
  );
  Get.put<ManageWatchlistsController>(controller);

  await tester.pumpWidget(
    GetMaterialApp(theme: AppTheme.light, home: const ManageWatchlistsView()),
  );
  return _ManageHarness(repository);
}

/// Captures mutable persistence used by Manage Watchlists tests.
class _ManageHarness {
  /// Creates the harness around [repository].
  const _ManageHarness(this.repository);

  /// In-memory repository receiving every persisted collection.
  final _MemoryWatchlistRepository repository;
}

/// In-memory watchlist persistence for Manage Watchlists tests.
class _MemoryWatchlistRepository implements WatchlistRepository {
  /// Creates a mutable copy of the canonical seed collection.
  _MemoryWatchlistRepository()
    : records = SeedWatchlists.all
          .map(
            (Watchlist item) =>
                item.copyWith(stockSymbols: List<String>.of(item.stockSymbols)),
          )
          .toList();

  /// Current persisted records.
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

/// In-memory market preferences required by the Watchlist controller.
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
