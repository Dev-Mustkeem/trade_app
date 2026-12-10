import 'package:hive/hive.dart';
import 'package:trade_app/core/storage/local_storage_service.dart';
import 'package:trade_app/core/storage/storage_boxes.dart';
import 'package:trade_app/core/storage/storage_keys.dart';
import 'package:trade_app/features/market/models/feed_interval.dart';

/// Persistence contract for market-feed preferences.
abstract interface class MarketSettingsRepository {
  /// Returns the persisted feed interval or the normal interval when absent or
  /// malformed.
  FeedInterval readFeedInterval();

  /// Returns the persisted price-flash preference or `true` when absent or
  /// malformed.
  bool readPriceFlashesEnabled();

  /// Persists the selected feed [interval].
  ///
  /// Returns after the value is durably written. Throws [HiveError] when the
  /// local write fails.
  Future<void> saveFeedInterval(FeedInterval interval);

  /// Persists whether price flashes are [enabled].
  ///
  /// Returns after the value is durably written. Throws [HiveError] when the
  /// local write fails.
  Future<void> savePriceFlashesEnabled(bool enabled);
}

/// Stores market preferences in the application's Hive settings box.
class HiveMarketSettingsRepository implements MarketSettingsRepository {
  /// Creates a repository backed by initialized [storage].
  const HiveMarketSettingsRepository(this._storage);

  final LocalStorageService _storage;

  Box<dynamic> get _settings => _storage.box(StorageBoxes.appSettings);

  /// Returns the persisted feed interval with a safe default for invalid data.
  @override
  FeedInterval readFeedInterval() {
    final Object? storedValue = _settings.get(StorageKeys.marketFeedInterval);
    if (storedValue is String) {
      for (final FeedInterval interval in FeedInterval.values) {
        if (interval.name == storedValue) {
          return interval;
        }
      }
    }
    return FeedInterval.normal;
  }

  /// Returns the persisted flash setting with a safe default for invalid data.
  @override
  bool readPriceFlashesEnabled() {
    final Object? storedValue = _settings.get(StorageKeys.priceFlashesEnabled);
    return storedValue is bool ? storedValue : true;
  }

  /// Persists [interval] by its stable enum name.
  @override
  Future<void> saveFeedInterval(FeedInterval interval) {
    return _settings.put(StorageKeys.marketFeedInterval, interval.name);
  }

  /// Persists the price-flash [enabled] state.
  @override
  Future<void> savePriceFlashesEnabled(bool enabled) {
    return _settings.put(StorageKeys.priceFlashesEnabled, enabled);
  }
}
