import 'package:trade_app/features/trading/models/trade_order.dart';
import 'package:trade_app/features/trading/models/trading_ledger.dart';

/// Typed order-execution failure categories.
enum OrderFailure {
  /// Quantity was not a positive whole number.
  invalidQuantity,

  /// Symbol is outside the supported market universe.
  unsupportedSymbol,

  /// Wallet funds were below the final order value.
  insufficientFunds,

  /// Held quantity was below the requested sell quantity.
  insufficientHoldings,

  /// Another order submission is already being committed.
  duplicateSubmission,

  /// Local ledger persistence failed.
  persistenceFailure,
}

/// Base typed result of an order-execution attempt.
sealed class OrderExecutionResult {
  /// Creates an execution result subtype.
  const OrderExecutionResult();
}

/// Successful order and its committed ledger snapshot.
class OrderExecutionSuccess extends OrderExecutionResult {
  /// Creates a success result with [order] and [ledger].
  const OrderExecutionSuccess({required this.order, required this.ledger});

  /// Immutable executed order.
  final TradeOrder order;

  /// Complete ledger after execution.
  final TradingLedger ledger;
}

/// Failed execution that made no committed financial change.
class OrderExecutionFailure extends OrderExecutionResult {
  /// Creates a failure result for [failure].
  const OrderExecutionFailure(this.failure);

  /// Typed reason the order was rejected.
  final OrderFailure failure;
}
