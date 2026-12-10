import 'package:get/get.dart';
import 'package:trade_app/features/trading/models/order_history_filter.dart';
import 'package:trade_app/features/trading/models/order_side.dart';
import 'package:trade_app/features/trading/models/trade_order.dart';
import 'package:trade_app/features/trading/services/trading_service.dart';

/// Coordinates persisted order ordering and side filtering.
class OrderHistoryController extends GetxController {
  /// Creates the controller using the authoritative committed [trading] ledger.
  OrderHistoryController(this._trading);

  final TradingService _trading;
  final Rx<OrderHistoryFilter> _selectedFilter = OrderHistoryFilter.all.obs;

  /// Currently selected side filter.
  OrderHistoryFilter get selectedFilter => _selectedFilter.value;

  /// Persisted orders matching [selectedFilter], newest first.
  List<TradeOrder> get visibleOrders {
    final OrderSide? side = selectedFilter.side;
    final Iterable<TradeOrder> matching = side == null
        ? _trading.ledger.orders
        : _trading.ledger.orders.where(
            (TradeOrder order) => order.side == side,
          );
    final List<TradeOrder> sorted = matching.toList(growable: true)
      ..sort(
        (TradeOrder left, TradeOrder right) =>
            right.executedAt.compareTo(left.executedAt),
      );
    return List<TradeOrder>.unmodifiable(sorted);
  }

  /// Selects [filter] and immediately refreshes the visible collection.
  void selectFilter(OrderHistoryFilter filter) {
    _selectedFilter.value = filter;
  }
}
