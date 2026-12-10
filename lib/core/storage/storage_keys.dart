/// Canonical keys shared by persisted application data.
abstract final class StorageKeys {
  /// Schema version stored in the settings box.
  static const String schemaVersion = 'schema_version';

  /// Persisted market-feed interval identifier.
  static const String marketFeedInterval = 'market_feed_interval';

  /// Persisted preference controlling brief price-update flashes.
  static const String priceFlashesEnabled = 'price_flashes_enabled';

  /// Ordered serialized watchlist definitions.
  static const String watchlistRecords = 'watchlist_records';

  /// Complete serialized wallet, holdings, and order ledger.
  static const String tradingLedger = 'trading_ledger';
}
