/// Canonical Hive box names used by the application.
abstract final class StorageBoxes {
  /// Stores persisted feed preferences and schema metadata.
  static const String appSettings = 'app_settings';

  /// Stores watchlist definitions and ordered stock symbols.
  static const String watchlists = 'watchlists';

  /// Stores the complete wallet, holdings, and order ledger snapshot.
  static const String tradingState = 'trading_state';

  /// All boxes that must be available before the application starts.
  static const List<String> required = <String>[
    appSettings,
    watchlists,
    tradingState,
  ];
}
