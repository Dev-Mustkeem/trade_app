import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:trade_app/features/market/models/feed_interval.dart';
import 'package:trade_app/features/market/repositories/market_settings_repository.dart';
import 'package:trade_app/features/market/services/market_data_service.dart';
import 'package:trade_app/features/watchlist/controllers/watchlist_controller.dart';
import 'package:trade_app/features/watchlist/models/watchlist.dart';
import 'package:trade_app/features/watchlist/models/watchlist_operation_status.dart';
import 'package:trade_app/features/watchlist/repositories/watchlist_repository.dart';

/// Verifies Watchlist business behavior independently from its widgets.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    Get.testMode = true;
  });

  tearDown(() {
    Get.reset();
  });

  test('reorders and persists only the selected watchlist', () async {
    final _MemoryWatchlistRepository repository = _MemoryWatchlistRepository();
    final WatchlistController controller = _createController(repository);
    Get.put<WatchlistController>(controller);

    final bool changed = await controller.reorderStock(0, 4);

    expect(changed, isTrue);
    expect(controller.selectedWatchlist?.stockSymbols, <String>[
      'TCS',
      'INFY',
      'HDFCBANK',
      'ICICIBANK',
      'RELIANCE',
    ]);
    expect(repository.savedCollections, 1);
  });

  test('removes a stock without changing another watchlist', () async {
    final _MemoryWatchlistRepository repository = _MemoryWatchlistRepository();
    final WatchlistController controller = _createController(repository);
    Get.put<WatchlistController>(controller);
    controller.selectWatchlist('banking');

    final bool removed = await controller.removeStock('HDFCBANK');

    expect(removed, isTrue);
    expect(controller.selectedWatchlist?.stockSymbols, <String>[
      'SBIN',
      'AXISBANK',
    ]);
    expect(controller.watchlists.first.stockSymbols, contains('HDFCBANK'));
  });

  test('rolls back an optimistic mutation when persistence fails', () async {
    final _MemoryWatchlistRepository repository = _MemoryWatchlistRepository(
      shouldFail: true,
    );
    final WatchlistController controller = _createController(repository);
    Get.put<WatchlistController>(controller);
    final List<String> original = List<String>.of(
      controller.selectedWatchlist!.stockSymbols,
    );

    final bool removed = await controller.removeStock('RELIANCE');

    expect(removed, isFalse);
    expect(controller.selectedWatchlist?.stockSymbols, original);
  });

  test('adds a supported stock once and persists membership', () async {
    final _MemoryWatchlistRepository repository = _MemoryWatchlistRepository();
    final WatchlistController controller = _createController(repository);
    Get.put<WatchlistController>(controller);

    final bool added = await controller.setStockMembership(
      watchlistId: 'core-nifty',
      symbol: 'SBIN',
      shouldInclude: true,
    );
    final bool duplicate = await controller.setStockMembership(
      watchlistId: 'core-nifty',
      symbol: 'SBIN',
      shouldInclude: true,
    );

    expect(added, isTrue);
    expect(duplicate, isFalse);
    expect(controller.watchlistById('core-nifty')?.stockSymbols.last, 'SBIN');
    expect(repository.savedCollections, 1);
  });

  test('creates, renames, and deletes watchlists with validation', () async {
    final _MemoryWatchlistRepository repository = _MemoryWatchlistRepository();
    final WatchlistController controller = WatchlistController(
      repository,
      MarketDataService(_MemoryMarketSettingsRepository()),
      (_) {},
      (_) {},
      idGenerator: () => 'momentum',
    );
    Get.put<WatchlistController>(controller);

    expect(
      await controller.createWatchlist('  Momentum Picks  '),
      WatchlistOperationStatus.success,
    );
    expect(
      await controller.createWatchlist('momentum picks'),
      WatchlistOperationStatus.duplicateName,
    );
    expect(
      await controller.renameWatchlist('momentum', 'Long Term'),
      WatchlistOperationStatus.success,
    );
    expect(controller.watchlistById('momentum')?.name, 'Long Term');
    expect(
      await controller.deleteWatchlist('momentum'),
      WatchlistOperationStatus.success,
    );
    expect(controller.watchlistById('momentum'), isNull);
  });

  test('rolls back collection deletion when persistence fails', () async {
    final _MemoryWatchlistRepository repository = _MemoryWatchlistRepository(
      shouldFail: true,
    );
    final WatchlistController controller = _createController(repository);
    Get.put<WatchlistController>(controller);

    final WatchlistOperationStatus status = await controller.deleteWatchlist(
      'core-nifty',
    );

    expect(status, WatchlistOperationStatus.persistenceFailure);
    expect(controller.watchlistById('core-nifty'), isNotNull);
    expect(controller.selectedWatchlist?.id, 'core-nifty');
  });

  test('dispatches Trade and Add Stocks navigation contracts', () {
    final _MemoryWatchlistRepository repository = _MemoryWatchlistRepository();
    String? tradeSymbol;
    String? addWatchlistId;
    final WatchlistController controller = WatchlistController(
      repository,
      MarketDataService(_MemoryMarketSettingsRepository()),
      (String value) => tradeSymbol = value,
      (String value) => addWatchlistId = value,
    );
    Get.put<WatchlistController>(controller);

    controller.openTrade('INFY');
    controller.openAddStocks();

    expect(tradeSymbol, 'INFY');
    expect(addWatchlistId, 'core-nifty');
  });
}

/// Creates a controller with no-op navigation for mutation tests.
WatchlistController _createController(_MemoryWatchlistRepository repository) {
  return WatchlistController(
    repository,
    MarketDataService(_MemoryMarketSettingsRepository()),
    (_) {},
    (_) {},
  );
}

/// In-memory watchlist persistence with optional write failure.
class _MemoryWatchlistRepository implements WatchlistRepository {
  /// Creates the repository and optionally configures writes to fail.
  _MemoryWatchlistRepository({this.shouldFail = false})
    : records = SeedWatchlists.all
          .map(
            (Watchlist item) =>
                item.copyWith(stockSymbols: List<String>.of(item.stockSymbols)),
          )
          .toList();

  /// Whether save operations should throw.
  final bool shouldFail;

  /// Mutable persisted records used by the test.
  List<Watchlist> records;

  /// Number of successful save operations.
  int savedCollections = 0;

  @override
  Future<void> initialize() async {}

  @override
  List<Watchlist> readAll() => records;

  @override
  Future<void> saveAll(List<Watchlist> watchlists) async {
    if (shouldFail) {
      throw StateError('Persistence failed.');
    }
    records = List<Watchlist>.of(watchlists);
    savedCollections++;
  }
}

/// In-memory market preferences for constructing the shared service.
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
