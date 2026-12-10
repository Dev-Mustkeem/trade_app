/// Supported market-order transaction directions.
enum OrderSide {
  /// Purchases shares using available wallet funds.
  buy,

  /// Sells shares from an existing holding.
  sell;

  /// User-facing title-case label.
  String get label => this == OrderSide.buy ? 'Buy' : 'Sell';
}
