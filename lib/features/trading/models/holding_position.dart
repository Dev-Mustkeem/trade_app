import 'package:trade_app/features/market/models/market_quote.dart';
import 'package:trade_app/features/trading/models/holding.dart';

/// Immutable live valuation of one committed holding.
class HoldingPosition {
  /// Creates a position from persisted [holding] and current [quote].
  HoldingPosition({required this.holding, required this.quote})
    : investedValuePaise = holding.quantity * holding.averagePricePaise,
      currentValuePaise = holding.quantity * quote.currentPricePaise,
      unrealizedProfitLossPaise =
          holding.quantity *
          (quote.currentPricePaise - holding.averagePricePaise);

  /// Persisted quantity and weighted average acquisition price.
  final Holding holding;

  /// Latest immutable market quote used for valuation.
  final MarketQuote quote;

  /// Quantity multiplied by average acquisition price.
  final int investedValuePaise;

  /// Quantity multiplied by current LTP.
  final int currentValuePaise;

  /// Current value minus invested value.
  final int unrealizedProfitLossPaise;

  /// Unrealized return relative to invested value.
  double get unrealizedProfitLossPercentage =>
      unrealizedProfitLossPaise * 100 / investedValuePaise;
}

/// Immutable aggregate valuation across every current holding.
class PortfolioSummary {
  /// Creates a reconciled portfolio summary.
  const PortfolioSummary({
    required this.stockCount,
    required this.investedValuePaise,
    required this.currentValuePaise,
  });

  /// Number of unique held stocks.
  final int stockCount;

  /// Total acquisition cost across all positions.
  final int investedValuePaise;

  /// Total market value across all positions.
  final int currentValuePaise;

  /// Aggregate current value minus aggregate acquisition cost.
  int get unrealizedProfitLossPaise => currentValuePaise - investedValuePaise;

  /// Aggregate unrealized return, or zero for an empty portfolio.
  double get unrealizedProfitLossPercentage => investedValuePaise == 0
      ? 0
      : unrealizedProfitLossPaise * 100 / investedValuePaise;
}
