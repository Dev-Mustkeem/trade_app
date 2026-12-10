import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:trade_app/core/theme/app_colors.dart';
import 'package:trade_app/core/theme/app_radii.dart';
import 'package:trade_app/core/theme/app_spacing.dart';
import 'package:trade_app/core/theme/app_typography.dart';
import 'package:trade_app/core/widgets/responsive_content.dart';
import 'package:trade_app/features/market/models/stock.dart';
import 'package:trade_app/features/watchlist/controllers/add_stocks_controller.dart';
import 'package:trade_app/features/watchlist/widgets/add_stock_row.dart';

/// Routed stock picker for adding or removing supported watchlist symbols.
class AddStocksView extends StatelessWidget {
  /// Creates the screen using its route-scoped [controller].
  const AddStocksView({required this.controller, super.key});

  /// Route-scoped filter and membership coordinator.
  final AddStocksController controller;

  /// Builds the contextual header, search input, and ten-stock picker.
  ///
  /// [context] supplies safe-area and Material configuration. Returns the
  /// complete Add Stocks screen without primary bottom navigation.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ResponsiveContent(
          padding: EdgeInsets.zero,
          child: Column(
            children: <Widget>[
              _AddStocksHeader(controller: controller),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.space4,
                    AppSpacing.space4,
                    AppSpacing.space4,
                    AppSpacing.space8,
                  ),
                  child: Column(
                    children: <Widget>[
                      SizedBox(
                        height: 38,
                        child: TextField(
                          onChanged: controller.updateQuery,
                          style: AppTypography.bodyMedium,
                          decoration: InputDecoration(
                            hintText: 'Filter 10 supported stocks...',
                            hintStyle: AppTypography.bodyMedium.copyWith(
                              color: AppColors.textMuted,
                            ),
                            prefixIcon: const Icon(
                              Icons.search_rounded,
                              size: 18,
                              color: AppColors.textMuted,
                            ),
                            prefixIconConstraints: const BoxConstraints(
                              minWidth: 40,
                              minHeight: 38,
                            ),
                            filled: true,
                            fillColor: AppColors.surface,
                            contentPadding: const EdgeInsets.only(
                              right: AppSpacing.space4,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(
                                AppRadii.pill,
                              ),
                              borderSide: const BorderSide(
                                color: AppColors.border,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(
                                AppRadii.pill,
                              ),
                              borderSide: const BorderSide(
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.space4),
                      Expanded(child: _buildStockList()),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Builds filtered picker rows or the supplied no-results state.
  Widget _buildStockList() {
    return Obx(() {
      final List<Stock> stocks = controller.filteredStocks;
      final bool isUpdating = controller.isUpdating;
      if (stocks.isEmpty) {
        return Align(
          alignment: Alignment.topCenter,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.space6),
            decoration: BoxDecoration(
              color: AppColors.surface,
              border: Border.all(color: AppColors.border),
              borderRadius: BorderRadius.circular(AppRadii.medium),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const Text(
                  'No matching stocks',
                  style: AppTypography.titleMedium,
                ),
                const SizedBox(height: AppSpacing.space1),
                Text(
                  'Only the 10 predefined NSE stocks are supported.',
                  textAlign: TextAlign.center,
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        );
      }

      return ListView.separated(
        itemCount: stocks.length,
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.space2),
        itemBuilder: (BuildContext context, int index) {
          final Stock stock = stocks[index];
          return AddStockRow(
            key: ValueKey<String>('add-stock-${stock.symbol}'),
            stock: stock,
            marketData: controller.marketData,
            isAdded: controller.isAdded(stock.symbol),
            isUpdating: isUpdating,
            onToggle: () => controller.toggleStock(stock.symbol),
          );
        },
      );
    });
  }
}

/// Contextual Add Stocks task header.
class _AddStocksHeader extends StatelessWidget {
  /// Creates the header using reactive values from [controller].
  const _AddStocksHeader({required this.controller});

  /// Add Stocks state coordinator.
  final AddStocksController controller;

  /// Builds the back action, selected-list identity, and added count.
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space4),
      decoration: const BoxDecoration(
        color: AppColors.background,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: <Widget>[
          SizedBox.square(
            dimension: 36,
            child: IconButton(
              onPressed: Get.back<void>,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints.tightFor(width: 36, height: 36),
              style: IconButton.styleFrom(
                foregroundColor: AppColors.textPrimary,
                backgroundColor: AppColors.background,
                side: const BorderSide(color: AppColors.border),
              ),
              icon: const Icon(Icons.arrow_back_rounded, size: 20),
              tooltip: 'Back to Watchlist',
            ),
          ),
          const SizedBox(width: AppSpacing.space3),
          Expanded(
            child: Obx(
              () => Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Text('Add Stocks', style: AppTypography.titleLarge),
                  Text(
                    '${controller.watchlist.name} watchlist',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.labelMedium.copyWith(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w400,
                      letterSpacing: 0,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.space3),
          Obx(
            () => Text(
              '${controller.addedCount} / ${SupportedStocks.all.length} added',
              style: AppTypography.financial(
                AppTypography.labelMedium.copyWith(
                  color: AppColors.primaryDeep,
                  letterSpacing: 0,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
