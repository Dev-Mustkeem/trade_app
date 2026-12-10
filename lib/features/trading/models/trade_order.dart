import 'package:trade_app/features/trading/models/order_side.dart';

/// Immutable record of one successfully executed market order.
class TradeOrder {
  /// Creates an executed order with integer-safe financial values.
  const TradeOrder({
    required this.id,
    required this.symbol,
    required this.side,
    required this.quantity,
    required this.executionPricePaise,
    required this.orderValuePaise,
    required this.executedAt,
  });

  /// Stable unique order identifier.
  final String id;

  /// Executed stock symbol.
  final String symbol;

  /// Buy or sell direction.
  final OrderSide side;

  /// Positive whole-number share quantity.
  final int quantity;

  /// Latest LTP used at submission, represented in paise.
  final int executionPricePaise;

  /// Exact [quantity] multiplied by [executionPricePaise].
  final int orderValuePaise;

  /// Local execution timestamp.
  final DateTime executedAt;

  /// Converts this order into Hive-compatible primitive values.
  Map<String, Object> toMap() => <String, Object>{
    'id': id,
    'symbol': symbol,
    'side': side.name,
    'quantity': quantity,
    'executionPricePaise': executionPricePaise,
    'orderValuePaise': orderValuePaise,
    'executedAt': executedAt.toIso8601String(),
  };

  /// Creates a validated order from persisted [value].
  ///
  /// Throws [FormatException] when any required field is malformed.
  factory TradeOrder.fromMap(Object? value) {
    if (value is! Map) {
      throw const FormatException('Order record must be a map.');
    }
    final Object? id = value['id'];
    final Object? symbol = value['symbol'];
    final Object? side = value['side'];
    final Object? quantity = value['quantity'];
    final Object? price = value['executionPricePaise'];
    final Object? total = value['orderValuePaise'];
    final Object? timestamp = value['executedAt'];
    final OrderSide? parsedSide = side is String
        ? OrderSide.values
              .where((OrderSide item) => item.name == side)
              .firstOrNull
        : null;
    final DateTime? parsedTime = timestamp is String
        ? DateTime.tryParse(timestamp)
        : null;
    if (id is! String || id.isEmpty || symbol is! String || symbol.isEmpty) {
      throw const FormatException('Order identity is invalid.');
    }
    if (parsedSide == null || parsedTime == null) {
      throw const FormatException('Order side or timestamp is invalid.');
    }
    if (quantity is! int || quantity <= 0 || price is! int || price <= 0) {
      throw const FormatException('Order quantity or price is invalid.');
    }
    if (total is! int || total != quantity * price) {
      throw const FormatException('Order total is invalid.');
    }
    return TradeOrder(
      id: id,
      symbol: symbol,
      side: parsedSide,
      quantity: quantity,
      executionPricePaise: price,
      orderValuePaise: total,
      executedAt: parsedTime,
    );
  }
}
