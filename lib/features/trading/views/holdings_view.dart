import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:trade_app/core/theme/app_colors.dart';
import 'package:trade_app/core/theme/app_radii.dart';
import 'package:trade_app/core/theme/app_spacing.dart';
import 'package:trade_app/core/theme/app_typography.dart';
import 'package:trade_app/core/utils/app_formatters.dart';
import 'package:trade_app/features/market/widgets/price_flash_surface.dart';
import 'package:trade_app/features/trading/controllers/holdings_controller.dart';
import 'package:trade_app/features/trading/models/holding_position.dart';
import 'package:trade_app/features/trading/models/holding_sort.dart';

/// Displays live portfolio totals and current stock holdings.
class HoldingsView extends GetView<HoldingsController> {
  /// Creates the persistent Holdings destination body.
  const HoldingsView({super.key});

  /// Builds the summary, sort controls, live positions, and empty state.
  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final List<HoldingPosition> positions = controller.positions;
      final PortfolioSummary summary = PortfolioSummary(
        stockCount: positions.length,
        investedValuePaise: positions.fold<int>(
          0,
          (int total, HoldingPosition item) => total + item.investedValuePaise,
        ),
        currentValuePaise: positions.fold<int>(
          0,
          (int total, HoldingPosition item) => total + item.currentValuePaise,
        ),
      );
      return ListView(
        key: const PageStorageKey<String>('holdings-list'),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.space4,
          AppSpacing.space4,
          AppSpacing.space4,
          AppSpacing.space6,
        ),
        children: <Widget>[
          _PortfolioSummaryCard(summary: summary),
          const SizedBox(height: AppSpacing.space4),
          _HoldingSortControl(controller: controller),
          const SizedBox(height: AppSpacing.space4),
          if (positions.isEmpty)
            const _EmptyHoldingsCard()
          else
            ...List<Widget>.generate(positions.length, (int index) {
              return Padding(
                padding: EdgeInsets.only(
                  bottom: index == positions.length - 1 ? 0 : AppSpacing.space2,
                ),
                child: _HoldingCard(
                  position: positions[index],
                  controller: controller,
                ),
              );
            }),
        ],
      );
    });
  }
}

/// Aggregate current value, cost, and unrealized return card.
class _PortfolioSummaryCard extends StatelessWidget {
  const _PortfolioSummaryCard({required this.summary});

  final PortfolioSummary summary;

  /// Builds the exact outlined portfolio summary from the reference.
  @override
  Widget build(BuildContext context) {
    final bool gain = summary.unrealizedProfitLossPaise >= 0;
    final Color movementColor = gain ? AppColors.gain : AppColors.loss;
    return Container(
      key: const Key('portfolio-summary-card'),
      padding: const EdgeInsets.all(AppSpacing.space4),
      decoration: BoxDecoration(
        color: AppColors.background,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(AppRadii.medium),
      ),
      child: Column(
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Current Value',
                      style: AppTypography.labelMedium.copyWith(
                        color: AppColors.textSecondary,
                        letterSpacing: 0,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.space1),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        AppFormatters.currencyFromPaise(
                          summary.currentValuePaise,
                        ),
                        maxLines: 1,
                        style: AppTypography.financial(
                          AppTypography.displayLargeMobile,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.space2),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.space2,
                  vertical: AppSpacing.space1,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primaryTint,
                  border: Border.all(color: AppColors.primary),
                  borderRadius: BorderRadius.circular(AppRadii.small),
                ),
                child: Text(
                  '${summary.stockCount} ${summary.stockCount == 1 ? 'Stock' : 'Stocks'}',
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
          const SizedBox(height: AppSpacing.space3),
          const Divider(height: 1, color: AppColors.borderSubtle),
          const SizedBox(height: AppSpacing.space3),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: _SummaryMetric(
                  label: 'Invested',
                  value: AppFormatters.currencyFromPaise(
                    summary.investedValuePaise,
                  ),
                  alignment: CrossAxisAlignment.start,
                ),
              ),
              const SizedBox(width: AppSpacing.space3),
              Expanded(
                child: _SummaryMetric(
                  label: 'Unrealized P&L',
                  value:
                      '${AppFormatters.signedCurrencyFromPaise(summary.unrealizedProfitLossPaise)} (${AppFormatters.signedPercentage(summary.unrealizedProfitLossPercentage)})',
                  alignment: CrossAxisAlignment.end,
                  color: movementColor,
                  icon: gain
                      ? Icons.arrow_drop_up_rounded
                      : Icons.arrow_drop_down_rounded,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// One label and financial value in the portfolio summary.
class _SummaryMetric extends StatelessWidget {
  const _SummaryMetric({
    required this.label,
    required this.value,
    required this.alignment,
    this.color = AppColors.textPrimary,
    this.icon,
  });

  final String label;
  final String value;
  final CrossAxisAlignment alignment;
  final Color color;
  final IconData? icon;

  /// Builds a bounded metric that preserves long monetary values.
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: alignment,
      children: <Widget>[
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.labelMedium.copyWith(
            color: AppColors.textSecondary,
            letterSpacing: 0,
          ),
        ),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: alignment == CrossAxisAlignment.end
              ? Alignment.centerRight
              : Alignment.centerLeft,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (icon != null) Icon(icon, size: 16, color: color),
              Text(
                value,
                maxLines: 1,
                style: AppTypography.financial(
                  AppTypography.titleMedium.copyWith(color: color),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// P&L, value, and symbol sorting control.
class _HoldingSortControl extends StatelessWidget {
  const _HoldingSortControl({required this.controller});

  final HoldingsController controller;

  /// Builds the reference sort label and compact segmented control.
  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: Text(
            'Sort by',
            style: AppTypography.labelMedium.copyWith(
              color: AppColors.textSecondary,
              letterSpacing: 0,
            ),
          ),
        ),
        Container(
          height: 36,
          padding: const EdgeInsets.all(AppSpacing.space1),
          decoration: BoxDecoration(
            color: AppColors.surface,
            border: Border.all(color: AppColors.border),
            borderRadius: BorderRadius.circular(AppRadii.pill),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: HoldingSort.values
                .map((HoldingSort sort) {
                  final bool active = controller.selectedSort == sort;
                  return Material(
                    color: active ? AppColors.background : Colors.transparent,
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                    child: InkWell(
                      onTap: () => controller.selectSort(sort),
                      borderRadius: BorderRadius.circular(AppRadii.pill),
                      child: Container(
                        alignment: Alignment.center,
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.space3,
                        ),
                        decoration: BoxDecoration(
                          border: active
                              ? Border.all(color: AppColors.primary)
                              : null,
                          borderRadius: BorderRadius.circular(AppRadii.pill),
                        ),
                        child: Text(
                          sort.label,
                          style: AppTypography.labelMedium.copyWith(
                            color: active
                                ? AppColors.textPrimary
                                : AppColors.textSecondary,
                            letterSpacing: 0,
                          ),
                        ),
                      ),
                    ),
                  );
                })
                .toList(growable: false),
          ),
        ),
      ],
    );
  }
}

/// Live holding valuation card with Trade navigation.
class _HoldingCard extends StatelessWidget {
  const _HoldingCard({required this.position, required this.controller});

  final HoldingPosition position;
  final HoldingsController controller;

  /// Builds one live, price-flashing holding row.
  @override
  Widget build(BuildContext context) {
    final bool gain = position.unrealizedProfitLossPaise >= 0;
    final Color movementColor = gain ? AppColors.gain : AppColors.loss;
    return PriceFlashSurface(
      quote: position.quote,
      enabled: controller.marketData.priceFlashesEnabled,
      decoration: BoxDecoration(
        color: AppColors.background,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(AppRadii.medium),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadii.medium),
        child: InkWell(
          key: ValueKey<String>('holding-${position.holding.symbol}'),
          onTap: () => controller.openTrade(position.holding.symbol),
          borderRadius: BorderRadius.circular(AppRadii.medium),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.space4,
              vertical: AppSpacing.space3,
            ),
            child: Column(
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            position.holding.symbol,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.titleMedium,
                          ),
                          Text(
                            '${position.holding.quantity} qty · Avg ${AppFormatters.currencyFromPaise(position.holding.averagePricePaise)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.financial(
                              AppTypography.labelMedium.copyWith(
                                color: AppColors.textSecondary,
                                letterSpacing: 0,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.space2),
                    Flexible(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: <Widget>[
                          Text(
                            AppFormatters.currencyFromPaise(
                              position.currentValuePaise,
                            ),
                            maxLines: 1,
                            style: AppTypography.financial(
                              AppTypography.titleMedium,
                            ),
                          ),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerRight,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                Icon(
                                  gain
                                      ? Icons.arrow_drop_up_rounded
                                      : Icons.arrow_drop_down_rounded,
                                  size: 14,
                                  color: movementColor,
                                ),
                                Text(
                                  '${AppFormatters.signedCurrencyFromPaise(position.unrealizedProfitLossPaise)} (${AppFormatters.signedPercentage(position.unrealizedProfitLossPercentage)})',
                                  maxLines: 1,
                                  style: AppTypography.financial(
                                    AppTypography.labelMedium.copyWith(
                                      color: movementColor,
                                      letterSpacing: 0,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.space2),
                const Divider(height: 1, color: AppColors.borderSubtle),
                const SizedBox(height: AppSpacing.space2),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        'LTP ${AppFormatters.currencyFromPaise(position.quote.currentPricePaise)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.financial(
                          AppTypography.labelMedium.copyWith(
                            color: AppColors.textSecondary,
                            letterSpacing: 0,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.space2),
                    Text(
                      'Trade',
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
        ),
      ),
    );
  }
}

/// Empty state displayed when the ledger contains no holdings.
class _EmptyHoldingsCard extends StatelessWidget {
  const _EmptyHoldingsCard();

  /// Builds the restrained empty-portfolio prompt.
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.space6,
        vertical: AppSpacing.space8,
      ),
      decoration: BoxDecoration(
        color: AppColors.background,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(AppRadii.medium),
      ),
      child: Column(
        children: <Widget>[
          const Icon(
            Icons.pie_chart_outline_rounded,
            size: 30,
            color: AppColors.textMuted,
          ),
          const SizedBox(height: AppSpacing.space3),
          const Text('No holdings yet', style: AppTypography.titleMedium),
          const SizedBox(height: AppSpacing.space1),
          Text(
            'Purchased stocks will appear in your portfolio.',
            textAlign: TextAlign.center,
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
