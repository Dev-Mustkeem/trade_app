import 'package:hive/hive.dart';
import 'package:trade_app/core/storage/local_storage_service.dart';
import 'package:trade_app/core/storage/storage_boxes.dart';
import 'package:trade_app/core/storage/storage_keys.dart';
import 'package:trade_app/features/market/models/stock.dart';
import 'package:trade_app/features/watchlist/models/watchlist.dart';

/// Persistence contract for ordered watchlist collections.
abstract interface class WatchlistRepository {
  /// Seeds storage when required and validates all persisted records.
  ///
  /// Returns after watchlists are ready for synchronous reads. Throws when
  /// persisted data is malformed or cannot be written.
  Future<void> initialize();

  /// Reads every watchlist in display order.
  ///
  /// Returns immutable watchlist models. Throws [StateError] when repository
  /// initialization has not completed.
  List<Watchlist> readAll();

  /// Replaces all persisted watchlists with [watchlists].
  ///
  /// Returns after the complete collection is durably stored. Throws
  /// [ArgumentError] when identifiers or symbols are invalid or duplicated.
  Future<void> saveAll(List<Watchlist> watchlists);
}

/// Hive-backed watchlist repository using primitive serialized records.
class HiveWatchlistRepository implements WatchlistRepository {
  /// Creates a repository using the initialized [storage] service.
  HiveWatchlistRepository(this._storage);

  final LocalStorageService _storage;
  bool _isInitialized = false;

  /// Seeds first-launch records and validates existing persisted data.
  ///
  /// Returns after watchlists can be read. Throws [FormatException] for
  /// malformed records and [HiveError] when persistence fails.
  @override
  Future<void> initialize() async {
    if (_isInitialized) {
      return;
    }

    final Box<dynamic> box = _storage.box(StorageBoxes.watchlists);
    final Object? storedValue = box.get(StorageKeys.watchlistRecords);
    if (storedValue == null) {
      await _write(box, SeedWatchlists.all);
    } else {
      _decode(storedValue);
    }
    _isInitialized = true;
  }

  /// Reads and decodes the currently persisted collection.
  ///
  /// Returns immutable watchlists. Throws [StateError] before initialization
  /// and [FormatException] when persisted data has become malformed.
  @override
  List<Watchlist> readAll() {
    if (!_isInitialized) {
      throw StateError('Watchlist repository has not been initialized.');
    }
    final Object? value = _storage
        .box(StorageBoxes.watchlists)
        .get(StorageKeys.watchlistRecords);
    return _decode(value);
  }

  /// Validates and atomically replaces the stored watchlist collection.
  ///
  /// Returns after Hive confirms the write. Throws [ArgumentError] for an
  /// invalid collection and [HiveError] when persistence fails.
  @override
  Future<void> saveAll(List<Watchlist> watchlists) async {
    if (!_isInitialized) {
      throw StateError('Watchlist repository has not been initialized.');
    }
    _validate(watchlists);
    await _write(_storage.box(StorageBoxes.watchlists), watchlists);
  }

  /// Decodes and validates persisted [value].
  List<Watchlist> _decode(Object? value) {
    if (value is! List) {
      throw const FormatException('Watchlist collection must be a list.');
    }
    final List<Watchlist> watchlists = List<Watchlist>.unmodifiable(
      value.map<Watchlist>(Watchlist.fromMap),
    );
    _validate(watchlists);
    return watchlists;
  }

  /// Validates identifiers, names, and supported symbols in [watchlists].
  void _validate(List<Watchlist> watchlists) {
    final Set<String> ids = <String>{};
    final Set<String> names = <String>{};
    final Set<String> supportedSymbols = SupportedStocks.all
        .map((Stock stock) => stock.symbol)
        .toSet();

    for (final Watchlist watchlist in watchlists) {
      if (watchlist.id.trim().isEmpty) {
        throw ArgumentError.value(
          watchlist.id,
          'watchlists',
          'Watchlist IDs cannot be empty.',
        );
      }
      final String normalizedName = watchlist.name.trim().toLowerCase();
      if (normalizedName.isEmpty || watchlist.name.trim().length > 24) {
        throw ArgumentError.value(
          watchlist.name,
          'watchlists',
          'Watchlist names must contain 1 to 24 characters.',
        );
      }
      if (!ids.add(watchlist.id)) {
        throw ArgumentError.value(
          watchlist.id,
          'watchlists',
          'Watchlist IDs must be unique.',
        );
      }
      if (!names.add(normalizedName)) {
        throw ArgumentError.value(
          watchlist.name,
          'watchlists',
          'Watchlist names must be unique.',
        );
      }
      if (watchlist.stockSymbols.toSet().length !=
          watchlist.stockSymbols.length) {
        throw ArgumentError.value(
          watchlist.stockSymbols,
          'watchlists',
          'A stock cannot occur twice in one watchlist.',
        );
      }
      if (watchlist.stockSymbols.any(
        (String symbol) => !supportedSymbols.contains(symbol),
      )) {
        throw ArgumentError.value(
          watchlist.stockSymbols,
          'watchlists',
          'Watchlists contain an unsupported stock symbol.',
        );
      }
    }
  }

  /// Writes [watchlists] into [box] as primitive values.
  Future<void> _write(Box<dynamic> box, List<Watchlist> watchlists) {
    return box.put(
      StorageKeys.watchlistRecords,
      watchlists.map((Watchlist item) => item.toMap()).toList(growable: false),
    );
  }
}
