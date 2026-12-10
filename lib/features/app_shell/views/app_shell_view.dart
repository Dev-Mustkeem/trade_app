import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:trade_app/core/widgets/primary_scaffold.dart';
import 'package:trade_app/features/app_shell/controllers/app_shell_controller.dart';
import 'package:trade_app/features/market/views/market_view.dart';
import 'package:trade_app/features/trading/services/trading_service.dart';
import 'package:trade_app/features/trading/views/holdings_view.dart';
import 'package:trade_app/features/trading/views/order_ticket_view.dart';
import 'package:trade_app/features/watchlist/views/watchlist_view.dart';

/// Hosts the four persistent primary features without discarding their state.
class AppShellView extends GetView<AppShellController> {
  /// Creates the primary application shell.
  const AppShellView({super.key});

  static const List<String> _titles = <String>[
    'Watchlist',
    'Market',
    'Trade',
    'Holdings',
  ];

  /// Builds the selected header, preserved feature stack, and navigation.
  ///
  /// [context] supplies platform safe-area and inherited theme information.
  /// Returns the production application frame for the active destination.
  @override
  Widget build(BuildContext context) {
    final TradingService trading = Get.find<TradingService>();
    return Obx(() {
      final int selectedIndex = controller.selectedIndex;
      final int balancePaise = trading.reactiveLedger.value!.walletBalancePaise;
      return PrimaryScaffold(
        title: _titles[selectedIndex],
        subtitle: 'NSE Market Feed',
        balancePaise: balancePaise,
        selectedIndex: selectedIndex,
        onControlsPressed: selectedIndex == 0 ? controller.openControls : null,
        controlsTooltip: selectedIndex == 0
            ? 'Manage Watchlists'
            : 'Feed & Controls',
        onDestinationSelected: controller.changeTab,
        body: IndexedStack(
          index: selectedIndex,
          children: const <Widget>[
            WatchlistView(key: Key('watchlist-feature-slot')),
            MarketView(key: Key('market-feature-slot')),
            OrderTicketView(key: Key('trade-feature-slot')),
            HoldingsView(key: Key('holdings-feature-slot')),
          ],
        ),
      );
    });
  }
}
