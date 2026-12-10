import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:trade_app/app.dart';
import 'package:trade_app/core/storage/local_storage_service.dart';
import 'package:trade_app/features/market/repositories/market_settings_repository.dart';
import 'package:trade_app/features/market/services/market_data_service.dart';
import 'package:trade_app/features/trading/repositories/trading_repository.dart';
import 'package:trade_app/features/trading/services/trading_service.dart';
import 'package:trade_app/features/watchlist/repositories/watchlist_repository.dart';

/// Initializes Flutter and starts the 021 Trade application.
///
/// Returns a future that completes after the root widget is attached. Any
/// future startup service failure will propagate to the platform error handler.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final LocalStorageService storage = LocalStorageService();
  await storage.initialize();
  Get.put<LocalStorageService>(storage, permanent: true);
  final MarketSettingsRepository marketSettings = HiveMarketSettingsRepository(
    storage,
  );
  final MarketDataService marketData = MarketDataService(marketSettings);
  await marketData.initialize();
  Get.put<MarketDataService>(marketData, permanent: true);
  final TradingRepository tradingRepository = HiveTradingRepository(storage);
  await tradingRepository.initialize();
  Get.put<TradingRepository>(tradingRepository, permanent: true);
  final TradingService trading = TradingService(tradingRepository, marketData);
  await trading.initialize();
  Get.put<TradingService>(trading, permanent: true);
  final WatchlistRepository watchlists = HiveWatchlistRepository(storage);
  await watchlists.initialize();
  Get.put<WatchlistRepository>(watchlists, permanent: true);
  runApp(const TradeApplication());
}
