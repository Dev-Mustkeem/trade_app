import 'package:get/get.dart';
import 'package:trade_app/features/market/models/feed_interval.dart';
import 'package:trade_app/features/market/models/stock.dart';
import 'package:trade_app/features/market/services/market_data_service.dart';

/// Coordinates Market screen presentation and feed-speed selection.
class MarketController extends GetxController {
  /// Creates the controller using the permanent [marketData] source.
  MarketController(this._marketData, this._onOpenTrade);

  final MarketDataService _marketData;
  final void Function(String symbol) _onOpenTrade;

  /// Ordered stock definitions displayed by the Market list.
  List<Stock> get stocks => SupportedStocks.all;

  /// Currently selected feed interval.
  FeedInterval get selectedInterval => _marketData.feedInterval;

  /// Number of stocks at or above their stable reference prices.
  int get advanceCount => stocks
      .where((Stock stock) => _marketData.latestQuote(stock.symbol).isAdvancing)
      .length;

  /// Number of stocks below their stable reference prices.
  int get declineCount => stocks.length - advanceCount;

  /// Exposes the centralized market source for symbol-isolated row observers.
  MarketDataService get marketData => _marketData;

  /// Applies and persists the selected feed [interval].
  ///
  /// Returns after the preference is stored and active.
  Future<void> selectInterval(FeedInterval interval) {
    return _marketData.setFeedInterval(interval);
  }

  /// Opens the Trade destination with [symbol] selected.
  ///
  /// Returns after the application-shell selection has been updated.
  void openTrade(String symbol) {
    _onOpenTrade(symbol);
  }
}
