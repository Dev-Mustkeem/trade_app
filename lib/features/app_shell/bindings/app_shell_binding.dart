import 'package:get/get.dart';
import 'package:trade_app/core/widgets/trade_bottom_navigation.dart';
import 'package:trade_app/features/app_shell/controllers/app_shell_controller.dart';
import 'package:trade_app/features/app_shell/controllers/feed_controls_controller.dart';
import 'package:trade_app/features/app_shell/views/feed_controls_view.dart';
import 'package:trade_app/features/market/controllers/market_controller.dart';
import 'package:trade_app/features/market/services/market_data_service.dart';
import 'package:trade_app/features/trading/controllers/holdings_controller.dart';
import 'package:trade_app/features/trading/controllers/order_history_controller.dart';
import 'package:trade_app/features/trading/controllers/order_ticket_controller.dart';
import 'package:trade_app/features/trading/models/order_execution_result.dart';
import 'package:trade_app/features/trading/services/trading_service.dart';
import 'package:trade_app/features/trading/views/order_confirmation_view.dart';
import 'package:trade_app/features/trading/views/order_history_view.dart';
import 'package:trade_app/features/watchlist/controllers/add_stocks_controller.dart';
import 'package:trade_app/features/watchlist/controllers/manage_watchlists_controller.dart';
import 'package:trade_app/features/watchlist/controllers/watchlist_controller.dart';
import 'package:trade_app/features/watchlist/repositories/watchlist_repository.dart';
import 'package:trade_app/features/watchlist/views/add_stocks_view.dart';
import 'package:trade_app/features/watchlist/views/manage_watchlists_view.dart';

/// Registers dependencies owned by the primary application shell.
class AppShellBinding extends Bindings {
  /// Creates the application-shell binding.
  AppShellBinding();

  /// Registers one session-scoped [AppShellController].
  ///
  /// Returns after the lazy dependency factory has been configured.
  @override
  void dependencies() {
    Get.lazyPut<AppShellController>(
      () => AppShellController(() {
        final AppShellController shell = Get.find<AppShellController>();
        if (shell.selectedIndex == PrimaryDestination.watchlist.index) {
          Get.to<void>(() => const ManageWatchlistsView(), binding: BindingsBuilder(() {
            Get.lazyPut<ManageWatchlistsController>(() => ManageWatchlistsController(Get.find<WatchlistController>()));
          }));
        } else {
          Get.to<void>(() => const FeedControlsView(), binding: BindingsBuilder(() {
            Get.lazyPut<FeedControlsController>(() => FeedControlsController(Get.find<MarketDataService>(), Get.find<TradingService>()));
          }));
        }
      }),
      fenix: true,
    );
    Get.lazyPut<MarketController>(
      () => MarketController(
        Get.find<MarketDataService>(),
        Get.find<AppShellController>().openTrade,
      ),
      fenix: true,
    );
    Get.lazyPut<HoldingsController>(
      () => HoldingsController(
        Get.find<TradingService>(),
        Get.find<MarketDataService>(),
        Get.find<AppShellController>().openTrade,
      ),
      fenix: true,
    );
    Get.lazyPut<OrderTicketController>(() {
      final AppShellController shell = Get.find<AppShellController>();
      return OrderTicketController(
        Get.find<MarketDataService>(),
        Get.find<TradingService>(),
        shell,
        (OrderExecutionSuccess result) async {
          await Get.to<void>(
            () => OrderConfirmationView(
              result: result,
              onViewHoldings: () {
                Get.back<void>();
                shell.changeTab(PrimaryDestination.holdings.index);
              },
              onViewOrderHistory: () {
                Get.off<void>(
                  () => const OrderHistoryView(),
                  binding: BindingsBuilder(() {
                    Get.lazyPut<OrderHistoryController>(
                      () => OrderHistoryController(Get.find<TradingService>()),
                    );
                  }),
                );
              },
            ),
          );
        },
      );
    }, fenix: true);
    Get.lazyPut<WatchlistController>(() {
      final MarketDataService marketData = Get.find<MarketDataService>();
      return WatchlistController(
        Get.find<WatchlistRepository>(),
        marketData,
        Get.find<AppShellController>().openTrade,
        (String watchlistId) {
          final WatchlistController watchlists =
              Get.find<WatchlistController>();
          Get.to<void>(
            () => AddStocksView(
              controller: AddStocksController(
                watchlists,
                marketData,
                watchlistId: watchlistId,
              ),
            ),
          );
        },
      );
    }, fenix: true);
  }
}
