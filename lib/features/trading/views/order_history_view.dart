import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:trade_app/core/theme/app_colors.dart';
import 'package:trade_app/core/theme/app_radii.dart';
import 'package:trade_app/core/theme/app_spacing.dart';
import 'package:trade_app/core/theme/app_typography.dart';
import 'package:trade_app/core/utils/app_formatters.dart';
import 'package:trade_app/core/widgets/responsive_content.dart';
import 'package:trade_app/features/trading/controllers/order_history_controller.dart';
import 'package:trade_app/features/trading/models/order_history_filter.dart';
import 'package:trade_app/features/trading/models/order_side.dart';
import 'package:trade_app/features/trading/models/trade_order.dart';

/// Routed screen displaying the persisted executed-order log.
class OrderHistoryView extends GetView<OrderHistoryController> {
  /// Creates the route-scoped Order History screen.
  const OrderHistoryView({super.key});

  /// Builds the contextual header, filters, order cards, and empty state.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ResponsiveContent(
          padding: EdgeInsets.zero,
          child: Column(
            children: <Widget>[
              _OrderHistoryHeader(controller: controller),
              Expanded(
                child: Obx(() {
                  final List<TradeOrder> orders = controller.visibleOrders;
                  return ListView(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.space4,
                      AppSpacing.space4,
                      AppSpacing.space4,
                      AppSpacing.space8,
                    ),
                    children: <Widget>[
                      _OrderFilterControl(controller: controller),
                      const SizedBox(height: AppSpacing.space4),
                      if (orders.isEmpty)
                        _EmptyOrderHistory(
                          filtered:
                              controller.selectedFilter !=
                              OrderHistoryFilter.all,
                        )
                      else
                        ...List<Widget>.generate(orders.length, (int index) {
                          return Padding(
                            padding: EdgeInsets.only(
                              bottom: index == orders.length - 1
                                  ? 0
                                  : AppSpacing.space2,
                            ),
                            child: _OrderHistoryCard(order: orders[index]),
                          );
                        }),
                    ],
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Contextual task header with the reactive visible-order count.
class _OrderHistoryHeader extends StatelessWidget {
  const _OrderHistoryHeader({required this.controller});

  final OrderHistoryController controller;

  /// Builds the back action, production subtitle, and pluralized count.
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 62,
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
              tooltip: 'Back to Trade',
            ),
          ),
          const SizedBox(width: AppSpacing.space3),
          const Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Order History',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.titleLarge,
                ),
                Text(
                  'Executed market orders',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: AppTypography.fontFamily,
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    height: 16 / 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.space3),
          Obx(() {
            final int count = controller.visibleOrders.length;
            return Text(
              '$count ${count == 1 ? 'Order' : 'Orders'}',
              style: AppTypography.financial(
                AppTypography.labelMedium.copyWith(
                  color: AppColors.textSecondary,
                  letterSpacing: 0,
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

/// Three-option All, Buy, and Sell pill filter.
class _OrderFilterControl extends StatelessWidget {
  const _OrderFilterControl({required this.controller});

  final OrderHistoryController controller;

  /// Builds the compact segmented filter matching the supplied reference.
  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        height: 36,
        padding: const EdgeInsets.all(AppSpacing.space1),
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(AppRadii.pill),
        ),
        child: Obx(() {
          final OrderHistoryFilter selected = controller.selectedFilter;
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: OrderHistoryFilter.values
                .map((OrderHistoryFilter filter) {
                  final bool active = filter == selected;
                  return Material(
                    color: active ? AppColors.background : Colors.transparent,
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                    child: InkWell(
                      onTap: () => controller.selectFilter(filter),
                      borderRadius: BorderRadius.circular(AppRadii.pill),
                      child: Container(
                        constraints: const BoxConstraints(minWidth: 48),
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
                          filter.label,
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
          );
        }),
      ),
    );
  }
}

/// One immutable executed-order receipt row.
class _OrderHistoryCard extends StatelessWidget {
  const _OrderHistoryCard({required this.order});

  final TradeOrder order;

  /// Builds the symbol, side, timestamp, quantity, price, and total value.
  @override
  Widget build(BuildContext context) {
    final bool isBuy = order.side == OrderSide.buy;
    final Color sideColor = isBuy ? AppColors.gain : AppColors.loss;
    final Color sideSurface = isBuy
        ? AppColors.gainSurface
        : AppColors.lossSurface;
    return Container(
      key: ValueKey<String>('order-history-${order.id}'),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.space4,
        vertical: AppSpacing.space3,
      ),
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
                child: Row(
                  children: <Widget>[
                    Flexible(
                      child: Text(
                        order.symbol,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.titleMedium,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.space2),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.space2,
                        vertical: AppSpacing.space1,
                      ),
                      decoration: BoxDecoration(
                        color: sideSurface,
                        border: Border.all(color: sideColor),
                        borderRadius: BorderRadius.circular(AppRadii.small),
                      ),
                      child: Text(
                        order.side.label.toUpperCase(),
                        style: AppTypography.labelMedium.copyWith(
                          color: sideColor,
                          letterSpacing: 0,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.space2),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: Text(
                    AppFormatters.orderListDateTime(order.executedAt),
                    maxLines: 1,
                    style: AppTypography.financial(
                      AppTypography.labelMedium.copyWith(
                        color: AppColors.textSecondary,
                        letterSpacing: 0,
                      ),
                    ),
                  ),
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
                  '${order.quantity} qty @ ${AppFormatters.currencyFromPaise(order.executionPricePaise)}',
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
                AppFormatters.currencyFromPaise(order.orderValuePaise),
                maxLines: 1,
                style: AppTypography.financial(AppTypography.titleMedium),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Empty state for a new ledger or a filter without matching orders.
class _EmptyOrderHistory extends StatelessWidget {
  const _EmptyOrderHistory({required this.filtered});

  final bool filtered;

  /// Builds the restrained outlined empty-state card.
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
            Icons.receipt_long_outlined,
            size: 28,
            color: AppColors.textMuted,
          ),
          const SizedBox(height: AppSpacing.space3),
          Text(
            filtered ? 'No matching orders' : 'No orders yet',
            style: AppTypography.titleMedium,
          ),
          const SizedBox(height: AppSpacing.space1),
          Text(
            filtered
                ? 'Choose another filter to view executed orders.'
                : 'Completed orders will appear here.',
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
