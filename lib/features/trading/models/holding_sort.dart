/// Available ordering strategies for live portfolio positions.
enum HoldingSort {
  /// Highest unrealized monetary profit or loss first.
  profitAndLoss,

  /// Highest current market value first.
  value,

  /// Stock symbols in ascending alphabetical order.
  symbol;

  /// User-facing compact label.
  String get label => switch (this) {
    HoldingSort.profitAndLoss => 'P&L',
    HoldingSort.value => 'Value',
    HoldingSort.symbol => 'Symbol',
  };
}
