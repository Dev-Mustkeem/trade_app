import 'package:trade_app/features/trading/models/order_side.dart';

/// Immutable request to execute a market order.
class OrderCommand {
  /// Creates a command for [symbol], [side], and [quantity].
  const OrderCommand({
    required this.symbol,
    required this.side,
    required this.quantity,
  });

  /// Supported stock symbol.
  final String symbol;

  /// Buy or sell direction.
  final OrderSide side;

  /// Requested whole-number share quantity.
  final int quantity;
}
