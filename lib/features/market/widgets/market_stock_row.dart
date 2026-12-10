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
import 'package:trade_app/features/market/widgets/price_flash_surface.dart';

/// One live stock row from the supplied Market design.
class MarketStockRow extends StatelessWidget {
  /// Creates a symbol-isolated row for [stock] using [marketData].
  const MarketStockRow({
    required this.stock,
    required this.marketData,
    required this.onPressed,
    super.key,
  });

  /// Immutable identity displayed on the left side.
  final Stock stock;

  /// Centralized quote source observed only for [stock].
  final MarketDataService marketData;

  /// Callback that opens Trade with this stock selected.
  final VoidCallback onPressed;

  /// Builds a fixed-height row that observes only its own quote.
  ///
  /// [context] supplies inherited directionality and semantics.
  /// Returns the exact stock identity and live-value composition.
  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final MarketQuote quote = marketData.quoteFor(stock.symbol).value;
      final bool isGain = quote.changePaise >= 0;
      final Color movementColor = isGain ? AppColors.gain : AppColors.loss;

      return Semantics(
        button: true,
        label:
            '${stock.symbol}, ${stock.companyName}, '
            '${AppFormatters.currencyFromPaise(quote.currentPricePaise)}',
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(AppRadii.medium),
          child: PriceFlashSurface(
            quote: quote,
            enabled: marketData.priceFlashesEnabled,
            decoration: BoxDecoration(
              color: AppColors.background,
              border: Border.all(color: AppColors.border),
              borderRadius: BorderRadius.circular(AppRadii.medium),
            ),
            child: SizedBox(
              height: 70,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.space4,
                ),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Column(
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
                            stock.companyName,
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
                    const SizedBox(width: AppSpacing.space3),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: <Widget>[
                        Text(
                          AppFormatters.currencyFromPaise(
                            quote.currentPricePaise,
                          ),
                          style: AppTypography.financial(
                            AppTypography.titleLarge,
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Icon(
                              isGain
                                  ? Icons.arrow_drop_up_rounded
                                  : Icons.arrow_drop_down_rounded,
                              size: 14,
                              color: movementColor,
                            ),
                            const SizedBox(width: AppSpacing.space1),
                            Text(
                              '${AppFormatters.signedDecimalFromPaise(quote.changePaise)} '
                              '(${AppFormatters.signedPercentage(quote.changePercentage)})',
                              style: AppTypography.financial(
                                AppTypography.labelMedium.copyWith(
                                  color: movementColor,
                                  fontWeight: FontWeight.w500,
                                  letterSpacing: 0,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    });
  }
}
