import 'package:flutter/material.dart';
import 'package:trade_app/core/theme/app_colors.dart';
import 'package:trade_app/core/theme/app_radii.dart';
import 'package:trade_app/core/theme/app_spacing.dart';
import 'package:trade_app/core/theme/app_typography.dart';
import 'package:trade_app/core/utils/app_formatters.dart';
import 'package:trade_app/core/widgets/responsive_content.dart';
import 'package:trade_app/features/market/models/stock.dart';
import 'package:trade_app/features/trading/models/order_execution_result.dart';
import 'package:trade_app/features/trading/models/order_side.dart';
import 'package:trade_app/features/trading/models/trade_order.dart';

/// Displays an immutable receipt for one successfully committed order.
class OrderConfirmationView extends StatelessWidget {
  /// Creates the confirmation screen for [result].
  const OrderConfirmationView({
    required this.result,
    required this.onViewHoldings,
    required this.onViewOrderHistory,
    super.key,
  });

  /// Committed execution values displayed by this receipt.
  final OrderExecutionSuccess result;

  /// Callback invoked by the portfolio action.
  final VoidCallback onViewHoldings;

  /// Callback invoked by the order-history action.
  final VoidCallback onViewOrderHistory;

  /// Builds the exact responsive confirmation receipt and actions.
  @override
  Widget build(BuildContext context) {
    final TradeOrder order = result.order;
    final Stock stock = SupportedStocks.bySymbol(order.symbol);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ResponsiveContent(
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              return SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  vertical: AppSpacing.space8,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight - AppSpacing.space16,
                  ),
                  child: IntrinsicHeight(
                    child: Column(
                      children: <Widget>[
                        Expanded(
                          child: Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                _ConfirmationHeader(order: order),
                                const SizedBox(height: AppSpacing.space6),
                                _ExecutionReceipt(
                                  order: order,
                                  companyName: stock.companyName,
                                  walletBalancePaise:
                                      result.ledger.walletBalancePaise,
                                  compactLayout: constraints.maxWidth < 320,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.space4),
                        _ConfirmationActions(
                          onViewHoldings: onViewHoldings,
                          onViewOrderHistory: onViewOrderHistory,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Success icon, title, and committed-side message.
class _ConfirmationHeader extends StatelessWidget {
  const _ConfirmationHeader({required this.order});

  final TradeOrder order;

  /// Builds the centered confirmation heading.
  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: AppColors.gainSurface,
            border: Border.all(color: AppColors.gain),
            borderRadius: BorderRadius.circular(AppRadii.pill),
          ),
          child: const Icon(
            Icons.check_rounded,
            size: 28,
            color: AppColors.gain,
          ),
        ),
        const SizedBox(height: AppSpacing.space3),
        Text('Order Executed', style: AppTypography.headlineLarge),
        const SizedBox(height: AppSpacing.space1),
        Text(
          'Your market ${order.side.label} order was filled at the latest LTP.',
          textAlign: TextAlign.center,
          style: AppTypography.bodyMedium.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

/// Outlined transaction receipt populated only from committed values.
class _ExecutionReceipt extends StatelessWidget {
  const _ExecutionReceipt({
    required this.order,
    required this.companyName,
    required this.walletBalancePaise,
    required this.compactLayout,
  });

  final TradeOrder order;
  final String companyName;
  final int walletBalancePaise;
  final bool compactLayout;

  /// Builds the symbol header and execution-value rows.
  @override
  Widget build(BuildContext context) {
    final bool isBuy = order.side == OrderSide.buy;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.space4),
      decoration: BoxDecoration(
        color: AppColors.background,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(AppRadii.medium),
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
                      order.symbol,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.titleLarge,
                    ),
                    Text(
                      companyName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.labelMedium.copyWith(
                        color: AppColors.textSecondary,
                        letterSpacing: 0,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.space3),
              _OrderBadge(side: order.side, isBuy: isBuy),
            ],
          ),
          const SizedBox(height: AppSpacing.space3),
          const Divider(height: 1, color: AppColors.borderSubtle),
          const SizedBox(height: AppSpacing.space3),
          _ReceiptRow(label: 'Quantity', value: '${order.quantity} shares'),
          const SizedBox(height: AppSpacing.space2),
          _ReceiptRow(
            label: 'Execution Price (LTP)',
            value: AppFormatters.currencyFromPaise(order.executionPricePaise),
          ),
          const SizedBox(height: AppSpacing.space2),
          _ReceiptRow(
            label: 'Execution Time',
            value: AppFormatters.orderDateTime(order.executedAt),
            compactValue: true,
            stackValue: compactLayout,
          ),
          const SizedBox(height: AppSpacing.space3),
          const Divider(height: 1, color: AppColors.borderSubtle),
          const SizedBox(height: AppSpacing.space2),
          _ReceiptRow(
            label: 'Total Order Value',
            value: AppFormatters.currencyFromPaise(order.orderValuePaise),
            prominent: true,
          ),
          const SizedBox(height: AppSpacing.space2),
          _ReceiptRow(
            label: 'Updated Wallet Balance',
            value: AppFormatters.currencyFromPaise(walletBalancePaise),
            compactLabel: true,
            accentValue: true,
          ),
        ],
      ),
    );
  }
}

/// Side-aware market-order badge.
class _OrderBadge extends StatelessWidget {
  const _OrderBadge({required this.side, required this.isBuy});

  final OrderSide side;
  final bool isBuy;

  /// Builds the outlined Buy or Sell badge.
  @override
  Widget build(BuildContext context) {
    final Color color = isBuy ? AppColors.gain : AppColors.loss;
    final Color surface = isBuy ? AppColors.gainSurface : AppColors.lossSurface;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.space3,
        vertical: AppSpacing.space1,
      ),
      decoration: BoxDecoration(
        color: surface,
        border: Border.all(color: color),
        borderRadius: BorderRadius.circular(AppRadii.pill),
      ),
      child: Text(
        '${side.label.toUpperCase()} · MARKET',
        style: AppTypography.labelMedium.copyWith(
          color: color,
          letterSpacing: 0,
        ),
      ),
    );
  }
}

/// Responsive label/value pair within the execution receipt.
class _ReceiptRow extends StatelessWidget {
  const _ReceiptRow({
    required this.label,
    required this.value,
    this.prominent = false,
    this.compactLabel = false,
    this.compactValue = false,
    this.accentValue = false,
    this.stackValue = false,
  });

  final String label;
  final String value;
  final bool prominent;
  final bool compactLabel;
  final bool compactValue;
  final bool accentValue;
  final bool stackValue;

  /// Builds a single-line row that preserves its financial value.
  @override
  Widget build(BuildContext context) {
    final TextStyle labelStyle = prominent
        ? AppTypography.titleMedium
        : compactLabel
        ? AppTypography.labelMedium.copyWith(color: AppColors.textSecondary)
        : AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary);
    final TextStyle valueStyle = prominent
        ? AppTypography.headlineMedium
        : compactValue
        ? AppTypography.labelMedium
        : AppTypography.labelLarge;
    final Text valueText = Text(
      value,
      maxLines: 1,
      style: AppTypography.financial(
        valueStyle.copyWith(
          color: accentValue ? AppColors.primaryDeep : AppColors.textPrimary,
        ),
      ),
    );
    if (stackValue) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(label, maxLines: 1, style: labelStyle),
          const SizedBox(height: AppSpacing.space1),
          Align(alignment: Alignment.centerRight, child: valueText),
        ],
      );
    }
    return Row(
      children: <Widget>[
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: labelStyle,
          ),
        ),
        const SizedBox(width: AppSpacing.space2),
        valueText,
      ],
    );
  }
}

/// Primary and secondary destinations displayed beneath the receipt.
class _ConfirmationActions extends StatelessWidget {
  const _ConfirmationActions({
    required this.onViewHoldings,
    required this.onViewOrderHistory,
  });

  final VoidCallback onViewHoldings;
  final VoidCallback onViewOrderHistory;

  /// Builds the two full-width pill actions.
  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        SizedBox(
          width: double.infinity,
          height: 44,
          child: FilledButton(
            onPressed: onViewHoldings,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primaryDeep,
              foregroundColor: AppColors.onPrimaryDeep,
              textStyle: AppTypography.labelLarge,
            ),
            child: const Text('View Portfolio Holdings'),
          ),
        ),
        const SizedBox(height: AppSpacing.space2),
        SizedBox(
          width: double.infinity,
          height: 44,
          child: OutlinedButton(
            onPressed: onViewOrderHistory,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primaryDeep,
              side: const BorderSide(color: AppColors.primary),
              textStyle: AppTypography.labelLarge,
            ),
            child: const Text('View Order History'),
          ),
        ),
      ],
    );
  }
}
