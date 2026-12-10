import 'package:get/get.dart';
import 'package:trade_app/features/market/models/stock.dart';
import 'package:trade_app/features/market/services/market_data_service.dart';
import 'package:trade_app/features/watchlist/controllers/watchlist_controller.dart';
import 'package:trade_app/features/watchlist/models/watchlist.dart';

/// Coordinates filtering and membership changes for the Add Stocks screen.
class AddStocksController extends GetxController {
  /// Creates a controller for [watchlistId] using the active Watchlist state.
  AddStocksController(
    this._watchlistController,
    this._marketData, {
    required this.watchlistId,
  });

  /// Stable identifier of the watchlist being edited.
  final String watchlistId;

  final WatchlistController _watchlistController;
  final MarketDataService _marketData;
  final RxString _query = ''.obs;
  final RxBool _isUpdating = false.obs;

  /// Selected watchlist currently held by the primary Watchlist controller.
  ///
  /// Throws [StateError] when the watchlist was deleted before this screen
  /// completed its operation.
  Watchlist get watchlist {
    final Watchlist? value = _watchlistController.watchlistById(watchlistId);
    if (value == null) {
      throw StateError('The selected watchlist no longer exists.');
    }
    return value;
  }

  /// Shared live quote source used by picker rows.
  MarketDataService get marketData => _marketData;

  /// Number of stocks currently included in the selected watchlist.
  int get addedCount => watchlist.stockSymbols.length;

  /// Whether a membership write is currently pending.
  bool get isUpdating => _isUpdating.value;

  /// Supported stocks matching the current symbol or company-name query.
  List<Stock> get filteredStocks {
    final String normalizedQuery = _query.value.trim().toLowerCase();
    if (normalizedQuery.isEmpty) {
      return SupportedStocks.all;
    }
    return SupportedStocks.all
        .where(
          (Stock stock) =>
              stock.symbol.toLowerCase().contains(normalizedQuery) ||
              stock.companyName.toLowerCase().contains(normalizedQuery),
        )
        .toList(growable: false);
  }

  /// Updates the case-insensitive picker filter with [value].
  ///
  /// Returns after reactive results are recalculated.
  void updateQuery(String value) {
    _query.value = value;
  }

  /// Returns whether [symbol] belongs to the selected watchlist.
  bool isAdded(String symbol) => watchlist.stockSymbols.contains(symbol);

  /// Toggles [symbol] membership and persists the updated watchlist.
  ///
  /// Returns after the write succeeds or rolls back. Concurrent taps are
  /// ignored until the current persistence operation completes.
  Future<void> toggleStock(String symbol) async {
    if (_isUpdating.value) {
      return;
    }
    _isUpdating.value = true;
    try {
      await _watchlistController.setStockMembership(
        watchlistId: watchlistId,
        symbol: symbol,
        shouldInclude: !isAdded(symbol),
      );
    } finally {
      _isUpdating.value = false;
    }
  }
}
