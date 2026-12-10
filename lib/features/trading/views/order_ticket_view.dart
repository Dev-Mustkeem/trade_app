import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:trade_app/core/theme/app_colors.dart';
import 'package:trade_app/core/theme/app_radii.dart';
import 'package:trade_app/core/theme/app_spacing.dart';
import 'package:trade_app/core/theme/app_typography.dart';
import 'package:trade_app/core/utils/app_formatters.dart';
import 'package:trade_app/features/market/models/market_quote.dart';
import 'package:trade_app/features/market/models/stock.dart';
import 'package:trade_app/features/market/widgets/price_flash_surface.dart';
import 'package:trade_app/features/trading/controllers/order_ticket_controller.dart';
import 'package:trade_app/features/trading/models/order_side.dart';

/// Displays the live Buy/Sell market-order ticket.
class OrderTicketView extends GetView<OrderTicketController> {
  /// Creates the persistent Trade destination body.
  const OrderTicketView({super.key});

  /// Builds the exact stock, side, quantity, estimate, and submission layout.
  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final String symbol = controller.selectedSymbol;
      final OrderSide side = controller.side;
      final bool submitting = controller.isSubmitting;
      final String? error = controller.error;
      final MarketQuote quote = controller.marketData.quoteFor(symbol).value;
      final int estimate = controller.quantity * quote.currentPricePaise;
      return ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.space4,
          AppSpacing.space4,
          AppSpacing.space4,
          AppSpacing.space6,
        ),
        children: <Widget>[
          _StockSummary(controller: controller, quote: quote),
          const SizedBox(height: AppSpacing.space4),
          _SideSelector(selected: side, onSelected: controller.selectSide),
          const SizedBox(height: AppSpacing.space4),
          _OrderForm(
            controller: controller,
            estimatePaise: estimate,
            error: error,
          ),
          const SizedBox(height: AppSpacing.space4),
          SizedBox(
            height: 44,
            child: FilledButton(
              onPressed: submitting
                  ? null
                  : () => unawaited(controller.submit()),
              style: FilledButton.styleFrom(
                foregroundColor: Colors.white,
                backgroundColor: side == OrderSide.buy
                    ? AppColors.gain
                    : AppColors.loss,
                disabledBackgroundColor: AppColors.textMuted,
                textStyle: AppTypography.labelLarge,
              ),
              child: Text(
                submitting
                    ? 'Processing Order'
                    : 'Place ${side.label} Order · $symbol',
              ),
            ),
          ),
        ],
      );
    });
  }
}

/// Live selected-stock card.
class _StockSummary extends StatelessWidget {
  const _StockSummary({required this.controller, required this.quote});

  final OrderTicketController controller;
  final MarketQuote quote;

  @override
  Widget build(BuildContext context) {
    final bool gain = quote.changePaise >= 0;
    return PriceFlashSurface(
      quote: quote,
      enabled: controller.marketData.priceFlashesEnabled,
      decoration: BoxDecoration(
        color: AppColors.background,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(AppRadii.medium),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.space4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Selected Stock',
                    style: AppTypography.labelMedium.copyWith(
                      color: AppColors.textSecondary,
                      letterSpacing: 0,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.space1),
                  DropdownButtonFormField<String>(
                    initialValue: controller.selectedSymbol,
                    isExpanded: true,
                    items: controller.stocks
                        .map(
                          (Stock stock) => DropdownMenuItem<String>(
                            value: stock.symbol,
                            child: Text(
                              '${stock.symbol} — ${stock.companyName}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(growable: false),
                    onChanged: (String? value) {
                      if (value != null) controller.selectSymbol(value);
                    },
                    style: AppTypography.titleMedium,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: AppColors.surface,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.space3,
                        vertical: AppSpacing.space2,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppRadii.small),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.space3),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                Text(
                  'Live LTP',
                  style: AppTypography.labelMedium.copyWith(
                    color: AppColors.textSecondary,
                    letterSpacing: 0,
                  ),
                ),
                const SizedBox(height: AppSpacing.space1),
                Text(
                  AppFormatters.currencyFromPaise(quote.currentPricePaise),
                  style: AppTypography.financial(AppTypography.headlineMedium),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(
                      gain
                          ? Icons.arrow_drop_up_rounded
                          : Icons.arrow_drop_down_rounded,
                      size: 14,
                      color: gain ? AppColors.gain : AppColors.loss,
                    ),
                    Text(
                      AppFormatters.signedPercentage(quote.changePercentage),
                      style: AppTypography.financial(
                        AppTypography.labelMedium.copyWith(
                          color: gain ? AppColors.gain : AppColors.loss,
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
    );
  }
}

/// Buy/Sell segmented control.
class _SideSelector extends StatelessWidget {
  const _SideSelector({required this.selected, required this.onSelected});

  final OrderSide selected;
  final ValueChanged<OrderSide> onSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 46,
      padding: const EdgeInsets.all(AppSpacing.space1),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(AppRadii.pill),
      ),
      child: Row(
        children: OrderSide.values
            .map((OrderSide side) {
              final bool active = side == selected;
              return Expanded(
                child: Material(
                  color: active
                      ? (side == OrderSide.buy
                            ? AppColors.gain
                            : AppColors.loss)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                  child: InkWell(
                    onTap: () => onSelected(side),
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                    child: Center(
                      child: Text(
                        side.label,
                        style: AppTypography.labelLarge.copyWith(
                          color: active
                              ? Colors.white
                              : AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            })
            .toList(growable: false),
      ),
    );
  }
}

/// Quantity and estimated-value form card.
class _OrderForm extends StatelessWidget {
  const _OrderForm({
    required this.controller,
    required this.estimatePaise,
    required this.error,
  });

  final OrderTicketController controller;
  final int estimatePaise;
  final String? error;

  @override
  Widget build(BuildContext context) {
    return Container(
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
                child: Text(
                  'Order Type',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.labelMedium.copyWith(
                    color: AppColors.textSecondary,
                    letterSpacing: 0,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.space2),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.space2,
                  vertical: AppSpacing.space1,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  border: Border.all(color: AppColors.border),
                  borderRadius: BorderRadius.circular(AppRadii.small),
                ),
                child: const Text(
                  'Market (At LTP)',
                  style: AppTypography.labelMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.space4),
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  'Quantity (Shares)',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.labelMedium.copyWith(
                    color: AppColors.textSecondary,
                    letterSpacing: 0,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.space2),
              Text(
                'Held: ${controller.heldQuantity} shares',
                style: AppTypography.financial(
                  AppTypography.labelMedium.copyWith(
                    color: AppColors.textSecondary,
                    letterSpacing: 0,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.space1),
          TextField(
            controller: controller.quantityController,
            onChanged: controller.quantityChanged,
            keyboardType: TextInputType.number,
            inputFormatters: <TextInputFormatter>[
              FilteringTextInputFormatter.digitsOnly,
            ],
            style: AppTypography.financial(AppTypography.headlineMedium),
            decoration: InputDecoration(
              contentPadding: const EdgeInsets.all(AppSpacing.space3),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadii.small),
                borderSide: const BorderSide(color: AppColors.border),
              ),
            ),
          ),
          if (error != null)
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.only(top: AppSpacing.space2),
                child: Text(
                  error!,
                  style: AppTypography.labelMedium.copyWith(
                    color: AppColors.loss,
                    letterSpacing: 0,
                  ),
                ),
              ),
            ),
          const SizedBox(height: AppSpacing.space3),
          Row(
            children: <int>[1, 5, 10, 25]
                .map((int value) {
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(right: value == 25 ? 0 : 8),
                      child: OutlinedButton(
                        onPressed: () => controller.selectQuantity(value),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 28),
                          padding: EdgeInsets.zero,
                          backgroundColor: AppColors.surface,
                          side: const BorderSide(color: AppColors.border),
                          textStyle: AppTypography.labelMedium,
                        ),
                        child: Text('$value'),
                      ),
                    ),
                  );
                })
                .toList(growable: false),
          ),
          const SizedBox(height: AppSpacing.space4),
          const Divider(height: 1, color: AppColors.borderSubtle),
          const SizedBox(height: AppSpacing.space3),
          _ValueRow(
            label: 'Estimated Order Value',
            value: AppFormatters.currencyFromPaise(estimatePaise),
            prominent: true,
          ),
          const SizedBox(height: AppSpacing.space2),
          _ValueRow(
            label: 'Available Wallet Balance',
            value: AppFormatters.currencyFromPaise(
              controller.walletBalancePaise,
            ),
          ),
        ],
      ),
    );
  }
}

/// Label/value pair used by the ticket totals.
class _ValueRow extends StatelessWidget {
  const _ValueRow({
    required this.label,
    required this.value,
    this.prominent = false,
  });

  final String label;
  final String value;
  final bool prominent;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style:
                (prominent
                        ? AppTypography.bodyMedium
                        : AppTypography.labelMedium)
                    .copyWith(color: AppColors.textSecondary, letterSpacing: 0),
          ),
        ),
        const SizedBox(width: AppSpacing.space2),
        Text(
          value,
          style: AppTypography.financial(
            prominent ? AppTypography.titleLarge : AppTypography.labelMedium,
          ),
        ),
      ],
    );
  }
}
