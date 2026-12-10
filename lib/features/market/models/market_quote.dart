/// Direction of the latest generated market tick.
enum PriceMovement {
  /// Current price increased from the previous tick.
  up,

  /// Current price decreased from the previous tick.
  down,

  /// Current price did not change.
  unchanged,
}

/// Immutable live quote emitted for one supported stock.
class MarketQuote {
  /// Creates a market quote snapshot.
  const MarketQuote({
    required this.symbol,
    required this.previousTickPricePaise,
    required this.currentPricePaise,
    required this.referencePricePaise,
    required this.lastUpdatedAt,
    required this.movementDirection,
    required this.flashSequence,
  });

  /// Stock symbol represented by this quote.
  final String symbol;

  /// Price immediately before the latest market tick.
  final int previousTickPricePaise;

  /// Latest market price.
  final int currentPricePaise;

  /// Stable comparison price used for displayed change.
  final int referencePricePaise;

  /// Time at which this quote was last generated.
  final DateTime lastUpdatedAt;

  /// Direction of movement from the previous tick.
  final PriceMovement movementDirection;

  /// Monotonically increasing value used to restart price flashes.
  final int flashSequence;

  /// Absolute change from the stable reference price in paise.
  int get changePaise => currentPricePaise - referencePricePaise;

  /// Percentage change from the stable reference price.
  double get changePercentage => changePaise * 100 / referencePricePaise;

  /// Whether the current price is at or above its reference price.
  bool get isAdvancing => changePaise >= 0;
}
