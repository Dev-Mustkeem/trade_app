import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:trade_app/core/theme/app_colors.dart';
import 'package:trade_app/core/theme/app_radii.dart';
import 'package:trade_app/core/theme/app_spacing.dart';
import 'package:trade_app/core/theme/app_typography.dart';
import 'package:trade_app/features/market/models/stock.dart';
import 'package:trade_app/features/watchlist/controllers/watchlist_controller.dart';
import 'package:trade_app/features/watchlist/models/watchlist.dart';
import 'package:trade_app/features/watchlist/widgets/watchlist_empty_state.dart';
import 'package:trade_app/features/watchlist/widgets/watchlist_stock_row.dart';
import 'package:trade_app/features/watchlist/widgets/watchlist_tabs.dart';

/// Displays saved watchlists with live prices and persisted drag ordering.
class WatchlistView extends GetView<WatchlistController> {
  /// Creates the primary Watchlist screen body.
  const WatchlistView({super.key});

  /// Builds the tabs, collection metadata, and selected watchlist content.
  ///
  /// [context] supplies Material interaction behavior. Returns content intended
  /// for the shared primary scaffold below its application header.
  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final List<Watchlist> watchlists = controller.watchlists;
      final Watchlist? selected = controller.selectedWatchlist;
      return Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.space4,
          AppSpacing.space4,
          AppSpacing.space4,
          0,
        ),
        child: Column(
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: WatchlistTabs(
                    watchlists: watchlists,
                    selectedId: selected?.id,
                    onSelected: controller.selectWatchlist,
                  ),
                ),
                const SizedBox(width: AppSpacing.space2),
                _AddStocksButton(
                  enabled: selected != null,
                  onPressed: controller.openAddStocks,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.space3),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.space1,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Expanded(
                    child: Text(
                      selected == null
                          ? '0 of 10 stocks'
                          : '${selected.stockSymbols.length} of 10 stocks'
                                '${selected.stockSymbols.isEmpty ? '' : ' · Drag to reorder'}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.labelMedium.copyWith(
                        color: AppColors.textSecondary,
                        letterSpacing: 0,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.space2),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Container(
                        width: 6,
                        height: 6,
                        decoration: const BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.space1),
                      Text(
                        'Live',
                        style: AppTypography.labelMedium.copyWith(
                          color: AppColors.primaryDeep,
                          letterSpacing: 0,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.space4),
            Expanded(child: _buildSelectedContent(selected)),
          ],
        ),
      );
    });
  }

  /// Builds the selected list, stock-empty state, or collection-empty state.
  Widget _buildSelectedContent(Watchlist? selected) {
    if (selected == null) {
      return const Center(
        child: Text('No watchlists yet', style: AppTypography.titleMedium),
      );
    }
    if (selected.stockSymbols.isEmpty) {
      return SingleChildScrollView(
        padding: const EdgeInsets.only(top: AppSpacing.space4),
        child: WatchlistEmptyState(
          watchlistName: selected.name,
          onAddStocks: controller.openAddStocks,
        ),
      );
    }

    final List<Stock> stocks = controller.stocksFor(selected);
    return ReorderableListView.builder(
      key: PageStorageKey<String>('watchlist-${selected.id}'),
      buildDefaultDragHandles: false,
      padding: const EdgeInsets.only(bottom: AppSpacing.space4),
      itemCount: stocks.length,
      proxyDecorator: (Widget child, int index, Animation<double> animation) {
        return Material(
          color: Colors.transparent,
          type: MaterialType.transparency,
          child: child,
        );
      },
      onReorderItem: (int oldIndex, int newIndex) {
        unawaited(controller.reorderStock(oldIndex, newIndex));
      },
      itemBuilder: (BuildContext context, int index) {
        final Stock stock = stocks[index];
        return Padding(
          key: ValueKey<String>('${selected.id}-${stock.symbol}'),
          padding: EdgeInsets.only(
            bottom: index == stocks.length - 1 ? 0 : AppSpacing.space2,
          ),
          child: Dismissible(
            key: ValueKey<String>('remove-${selected.id}-${stock.symbol}'),
            direction: DismissDirection.endToStart,
            confirmDismiss: (_) => controller.removeStock(stock.symbol),
            background: const _RemoveStockBackground(),
            child: WatchlistStockRow(
              stock: stock,
              marketData: controller.marketData,
              index: index,
              onPressed: () => controller.openTrade(stock.symbol),
            ),
          ),
        );
      },
    );
  }
}

/// Compact outlined Add action beside the watchlist tabs.
class _AddStocksButton extends StatelessWidget {
  /// Creates an action with explicit [enabled] state.
  const _AddStocksButton({required this.enabled, required this.onPressed});

  /// Whether a selected watchlist can receive stocks.
  final bool enabled;

  /// Callback invoked by the action.
  final VoidCallback onPressed;

  /// Builds the 28-pixel capsule from the reference.
  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: enabled ? onPressed : null,
      icon: const Icon(Icons.add_rounded, size: 16),
      label: const Text('Add'),
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.primaryDeep,
        side: const BorderSide(color: AppColors.primary),
        minimumSize: const Size(0, 28),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.space3,
          vertical: AppSpacing.space1,
        ),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        textStyle: AppTypography.labelMedium,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.pill),
        ),
      ),
    );
  }
}

/// Destructive surface revealed only during a remove gesture.
class _RemoveStockBackground extends StatelessWidget {
  /// Creates the swipe-removal background.
  const _RemoveStockBackground();

  /// Builds a right-aligned loss-colored delete affordance.
  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: AppSpacing.space4),
      decoration: BoxDecoration(
        color: AppColors.lossSurface,
        borderRadius: BorderRadius.circular(AppRadii.medium),
      ),
      child: const Icon(Icons.delete_outline_rounded, color: AppColors.loss),
    );
  }
}
