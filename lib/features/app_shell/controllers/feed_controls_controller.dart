import 'package:get/get.dart';
import 'package:trade_app/features/market/models/feed_interval.dart';
import 'package:trade_app/features/market/services/market_data_service.dart';
import 'package:trade_app/features/trading/services/trading_service.dart';

/// Coordinates Feed & Controls preferences and the destructive wallet reset.
class FeedControlsController extends GetxController {
  /// Creates a controller for market preferences and the trading ledger.
  FeedControlsController(this.marketData, this.trading);

  /// Centralized live market service.
  final MarketDataService marketData;
  /// Persistent wallet and order ledger service.
  final TradingService trading;
  /// Whether a wallet reset is currently being persisted.
  final RxBool isResetting = false.obs;
  /// Last persistence error, if any.
  final RxnString errorMessage = RxnString();

  /// Currently selected market-feed interval.
  FeedInterval get feedInterval => marketData.feedInterval;
  /// Whether price-direction flashes are enabled.
  bool get priceFlashesEnabled => marketData.priceFlashesEnabled;
  /// Whether the market timer is actively running.
  bool get feedIsRunning => marketData.isRunning;

  /// Persists and applies a new feed interval.
  Future<void> setFeedInterval(FeedInterval interval) async {
    errorMessage.value = null;
    try {
      await marketData.setFeedInterval(interval);
    } catch (_) {
      errorMessage.value = 'Could not save feed settings.';
    }
  }

  /// Persists and applies the price-flash preference.
  Future<void> setPriceFlashes(bool enabled) async {
    errorMessage.value = null;
    try {
      await marketData.setPriceFlashesEnabled(enabled);
    } catch (_) {
      errorMessage.value = 'Could not save flash settings.';
    }
  }

  /// Restores and persists the opening wallet and holdings.
  Future<bool> resetWallet() async {
    if (isResetting.value) return false;
    isResetting.value = true;
    errorMessage.value = null;
    try {
      await trading.resetWallet();
      return true;
    } catch (_) {
      errorMessage.value = 'Could not reset the wallet.';
      return false;
    } finally {
      isResetting.value = false;
    }
  }
}
