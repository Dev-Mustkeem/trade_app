import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:trade_app/core/theme/app_colors.dart';
import 'package:trade_app/core/theme/app_radii.dart';
import 'package:trade_app/core/theme/app_spacing.dart';
import 'package:trade_app/core/theme/app_typography.dart';
import 'package:trade_app/core/utils/app_formatters.dart';
import 'package:trade_app/features/market/models/market_quote.dart';
import 'package:trade_app/features/market/models/stock.dart';
import 'package:trade_app/features/market/services/market_data_service.dart';

/// One supported-stock picker row with live price and membership action.
class AddStockRow extends StatelessWidget {
  /// Creates a picker row for [stock].
  const AddStockRow({
    required this.stock,
    required this.marketData,
    required this.isAdded,
    required this.isUpdating,
    required this.onToggle,
    super.key,
  });

  /// Immutable stock identity.
  final Stock stock;

  /// Shared quote source observed only for this symbol.
  final MarketDataService marketData;

  /// Whether this stock currently belongs to the watchlist.
  final bool isAdded;

  /// Whether another membership write is pending.
  final bool isUpdating;

  /// Callback that toggles membership.
  final VoidCallback onToggle;

  /// Builds the identity, live price, and compact membership action.
  ///
  /// [context] supplies inherited Material styling. Returns the exact outlined
  /// picker card from the supplied Add Stocks reference.
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space4),
      decoration: BoxDecoration(
        color: AppColors.background,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(AppRadii.medium),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Obx(() {
              final MarketQuote quote = marketData.quoteFor(stock.symbol).value;
              return Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    stock.symbol,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.titleMedium,
                  ),
                  Text(
                    '${stock.companyName} · '
                    '${AppFormatters.currencyFromPaise(quote.currentPricePaise)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.labelMedium.copyWith(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w400,
                      letterSpacing: 0,
                    ),
                  ),
                ],
              );
            }),
          ),
          const SizedBox(width: AppSpacing.space3),
          OutlinedButton.icon(
            onPressed: isUpdating ? null : onToggle,
            icon: Icon(
              isAdded ? Icons.check_rounded : Icons.add_rounded,
              size: 16,
            ),
            label: Text(isAdded ? 'Added' : 'Add'),
            style: OutlinedButton.styleFrom(
              foregroundColor: isAdded
                  ? AppColors.primaryDeep
                  : AppColors.textPrimary,
              backgroundColor: isAdded
                  ? AppColors.primaryTint
                  : AppColors.surface,
              disabledForegroundColor: isAdded
                  ? AppColors.primaryDeep
                  : AppColors.textMuted,
              disabledBackgroundColor: isAdded
                  ? AppColors.primaryTint
                  : AppColors.surface,
              side: BorderSide(
                color: isAdded ? AppColors.primary : AppColors.border,
              ),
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
          ),
        ],
      ),
    );
  }
}
