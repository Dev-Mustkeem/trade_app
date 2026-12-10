/// Immutable quantity and average acquisition price for one stock.
class Holding {
  /// Creates a positive holding for [symbol].
  const Holding({
    required this.symbol,
    required this.quantity,
    required this.averagePricePaise,
  });

  /// Supported NSE stock symbol.
  final String symbol;

  /// Positive whole number of owned shares.
  final int quantity;

  /// Weighted average acquisition price represented as integer paise.
  final int averagePricePaise;

  /// Converts this holding into Hive-compatible primitive values.
  Map<String, Object> toMap() => <String, Object>{
    'symbol': symbol,
    'quantity': quantity,
    'averagePricePaise': averagePricePaise,
  };

  /// Creates a validated holding from persisted [value].
  ///
  /// Throws [FormatException] when fields are missing or non-positive.
  factory Holding.fromMap(Object? value) {
    if (value is! Map) {
      throw const FormatException('Holding record must be a map.');
    }
    final Object? symbol = value['symbol'];
    final Object? quantity = value['quantity'];
    final Object? averagePricePaise = value['averagePricePaise'];
    if (symbol is! String || symbol.isEmpty) {
      throw const FormatException('Holding symbol is invalid.');
    }
    if (quantity is! int || quantity <= 0) {
      throw const FormatException('Holding quantity must be positive.');
    }
    if (averagePricePaise is! int || averagePricePaise <= 0) {
      throw const FormatException('Holding average price must be positive.');
    }
    return Holding(
      symbol: symbol,
      quantity: quantity,
      averagePricePaise: averagePricePaise,
    );
  }
}
