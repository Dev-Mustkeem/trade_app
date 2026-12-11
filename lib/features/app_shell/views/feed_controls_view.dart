import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:trade_app/core/theme/app_colors.dart';
import 'package:trade_app/core/utils/app_formatters.dart';
import 'package:trade_app/features/app_shell/controllers/feed_controls_controller.dart';
import 'package:trade_app/features/market/models/feed_interval.dart';
import 'package:trade_app/features/trading/controllers/order_history_controller.dart';
import 'package:trade_app/features/trading/views/order_history_view.dart';
import 'package:trade_app/features/watchlist/controllers/manage_watchlists_controller.dart';
import 'package:trade_app/features/watchlist/controllers/watchlist_controller.dart';
import 'package:trade_app/features/watchlist/views/manage_watchlists_view.dart';

/// Settings and maintenance actions for the simulated market session.
class FeedControlsView extends GetView<FeedControlsController> {
  /// Creates the Feed & Controls screen.
  const FeedControlsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Feed & Controls')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: <Widget>[
          const Text(
            'Market feed',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Obx(
            () => Card(
              child: Column(
                children: <Widget>[
                  ListTile(
                    title: const Text('Feed status'),
                    subtitle: Text(
                      controller.feedIsRunning ? 'Running' : 'Paused',
                    ),
                    leading: Icon(
                      Icons.circle,
                      size: 12,
                      color: controller.feedIsRunning
                          ? AppColors.gain
                          : AppColors.textMuted,
                    ),
                  ),
                  const Divider(height: 1),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: SegmentedButton<FeedInterval>(
                      segments: FeedInterval.values
                          .map(
                            (FeedInterval item) => ButtonSegment<FeedInterval>(
                              value: item,
                              label: Text(item.label),
                            ),
                          )
                          .toList(),
                      selected: <FeedInterval>{controller.feedInterval},
                      onSelectionChanged: (Set<FeedInterval> selected) =>
                          controller.setFeedInterval(selected.single),
                    ),
                  ),
                  SwitchListTile(
                    title: const Text('Price flashes'),
                    subtitle: const Text(
                      'Highlight the latest price direction',
                    ),
                    value: controller.priceFlashesEnabled,
                    onChanged: controller.setPriceFlashes,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Navigation',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
          ),
          Card(
            child: Column(
              children: <Widget>[
                ListTile(
                  leading: const Icon(Icons.playlist_add_check),
                  title: const Text('Manage Watchlists'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Get.to<void>(
                    () => const ManageWatchlistsView(),
                    binding: BindingsBuilder(
                      () => Get.lazyPut<ManageWatchlistsController>(
                        () => ManageWatchlistsController(
                          Get.find<WatchlistController>(),
                        ),
                      ),
                    ),
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.history),
                  title: const Text('Order History'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Get.to<void>(
                    () => const OrderHistoryView(),
                    binding: BindingsBuilder(
                      () => Get.lazyPut<OrderHistoryController>(
                        () => OrderHistoryController(Get.find()),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Wallet',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
          ),
          Card(
            child: Obx(() {
              final int walletBalancePaise =
                  controller.trading.reactiveLedger.value!.walletBalancePaise;
              return Column(
                children: <Widget>[
                  ListTile(
                    title: const Text('Available wallet'),
                    subtitle: Text(
                      AppFormatters.currencyFromPaise(walletBalancePaise),
                    ),
                    leading: const Icon(Icons.account_balance_wallet_outlined),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    title: const Text('Local persistence'),
                    subtitle: const Text('Active on this device'),
                    leading: const Icon(Icons.storage_outlined),
                  ),
                  ListTile(
                    title: const Text('Reset Wallet'),
                    subtitle: const Text(
                      'Restores the opening wallet and holdings',
                    ),
                    leading: const Icon(Icons.restart_alt),
                    textColor: AppColors.loss,
                    iconColor: AppColors.loss,
                    onTap: controller.isResetting.value
                        ? null
                        : () => _confirmReset(context),
                  ),
                ],
              );
            }),
          ),
          Obx(
            () => controller.errorMessage.value == null
                ? const SizedBox.shrink()
                : Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(
                      controller.errorMessage.value!,
                      style: const TextStyle(color: AppColors.loss),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmReset(BuildContext context) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: const Text('Reset wallet?'),
        content: const Text(
          'This removes all executed orders and restores the opening holdings.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(foregroundColor: Colors.white),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Reset Wallet'),
          ),
        ],
      ),
    );
    if (confirmed == true) await controller.resetWallet();
  }
}
