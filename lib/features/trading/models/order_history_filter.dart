import 'package:trade_app/features/trading/models/order_side.dart';

/// Available side filters for the persisted order log.
enum OrderHistoryFilter {
  /// Displays every executed order.
  all,

  /// Displays only purchase orders.
  buy,

  /// Displays only sale orders.
  sell;

  /// User-facing filter label.
  String get label => switch (this) {
    OrderHistoryFilter.all => 'All',
    OrderHistoryFilter.buy => 'Buy',
    OrderHistoryFilter.sell => 'Sell',
  };

  /// Matching order side, or `null` when all sides are accepted.
  OrderSide? get side => switch (this) {
    OrderHistoryFilter.all => null,
    OrderHistoryFilter.buy => OrderSide.buy,
    OrderHistoryFilter.sell => OrderSide.sell,
  };
}
