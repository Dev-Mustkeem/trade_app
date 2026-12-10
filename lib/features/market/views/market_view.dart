import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:trade_app/core/theme/app_colors.dart';
import 'package:trade_app/core/theme/app_spacing.dart';
import 'package:trade_app/core/theme/app_typography.dart';
import 'package:trade_app/features/market/controllers/market_controller.dart';
import 'package:trade_app/features/market/models/feed_interval.dart';
import 'package:trade_app/features/market/models/stock.dart';
import 'package:trade_app/features/market/widgets/feed_interval_control.dart';
import 'package:trade_app/features/market/widgets/market_stock_row.dart';

/// Displays all supported NSE stocks and their live market values.
class MarketView extends GetView<MarketController> {
  /// Creates the live Market screen body.
  const MarketView({super.key});

  /// Builds the market summary, interval control, and scrollable stock list.
  ///
  /// [context] supplies inherited text scale and safe layout constraints.
  /// Returns the exact content rendered inside the shared primary scaffold.
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.space4,
        AppSpacing.space4,
        AppSpacing.space4,
        0,
      ),
      child: Column(
        children: <Widget>[
          SizedBox(
            height: 40,
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Obx(() {
                    final int advances = controller.advanceCount;
                    final int declines = controller.declineCount;
                    return Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          '${controller.stocks.length} NSE stocks',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.labelMedium.copyWith(
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w400,
                            letterSpacing: 0,
                          ),
                        ),
                        Text(
                          '$advances Adv · $declines Dec',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.labelMedium.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w500,
                            letterSpacing: 0,
                          ),
                        ),
                      ],
                    );
                  }),
                ),
                Obx(
                  () => FeedIntervalControl(
                    selected: controller.selectedInterval,
                    onSelected: (FeedInterval interval) {
                      controller.selectInterval(interval);
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: ListView.separated(
              key: const PageStorageKey<String>('market-stock-list'),
              padding: const EdgeInsets.only(bottom: AppSpacing.space4),
              itemCount: controller.stocks.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (BuildContext context, int index) {
                final Stock stock = controller.stocks[index];
                return MarketStockRow(
                  key: ValueKey<String>(stock.symbol),
                  stock: stock,
                  marketData: controller.marketData,
                  onPressed: () => controller.openTrade(stock.symbol),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
