import 'package:get/get.dart';
import 'package:trade_app/features/market/models/stock.dart';
import 'package:trade_app/features/market/services/market_data_service.dart';
import 'package:trade_app/features/trading/models/holding.dart';
import 'package:trade_app/features/trading/models/order_command.dart';
import 'package:trade_app/features/trading/models/order_execution_result.dart';
import 'package:trade_app/features/trading/models/order_side.dart';
import 'package:trade_app/features/trading/models/trade_order.dart';
import 'package:trade_app/features/trading/models/trading_ledger.dart';
import 'package:trade_app/features/trading/repositories/trading_repository.dart';

/// Serializes market-order execution and publishes committed ledger state.
class TradingService extends GetxService {
  /// Creates the service using [repository] and centralized [marketData].
  TradingService(
    this._repository,
    this._marketData, {
    DateTime Function()? clock,
    String Function()? orderIdGenerator,
  }) : _clock = clock ?? DateTime.now,
       _orderIdGenerator = orderIdGenerator ?? _defaultOrderId;

  final TradingRepository _repository;
  final MarketDataService _marketData;
  final DateTime Function() _clock;
  final String Function() _orderIdGenerator;
  final Rxn<TradingLedger> _ledger = Rxn<TradingLedger>();
  bool _executing = false;

  /// Creates a time-based unique order identifier.
  static String _defaultOrderId() =>
      'order-${DateTime.now().microsecondsSinceEpoch}';

  /// Current committed ledger.
  TradingLedger get ledger {
    final TradingLedger? value = _ledger.value;
    if (value == null) throw StateError('Trading service is not initialized.');
    return value;
  }

  /// Reactive committed ledger for wallet and portfolio consumers.
  Rxn<TradingLedger> get reactiveLedger => _ledger;

  /// Loads the persisted ledger.
  Future<void> initialize() async {
    _ledger.value = _repository.read();
  }

  /// Restores the deterministic opening wallet and portfolio snapshot.
  ///
  /// The replacement is persisted before it is published so observers never
  /// see a reset that failed to reach local storage.
  Future<void> resetWallet() async {
    final TradingLedger opening = SeedTradingLedger.create();
    await _repository.save(opening);
    _ledger.value = opening;
  }

  /// Returns currently held shares for [symbol].
  int quantityHeld(String symbol) => ledger.holdingFor(symbol)?.quantity ?? 0;

  /// Executes [command] at the latest LTP and commits one ledger snapshot.
  Future<OrderExecutionResult> execute(OrderCommand command) async {
    if (_executing) {
      return const OrderExecutionFailure(OrderFailure.duplicateSubmission);
    }
    if (command.quantity <= 0) {
      return const OrderExecutionFailure(OrderFailure.invalidQuantity);
    }
    try {
      SupportedStocks.bySymbol(command.symbol);
    } on StateError {
      return const OrderExecutionFailure(OrderFailure.unsupportedSymbol);
    }

    _executing = true;
    try {
      final TradingLedger current = ledger;
      final int price = _marketData
          .latestQuote(command.symbol)
          .currentPricePaise;
      final int total = price * command.quantity;
      final Map<String, Holding> holdings = Map<String, Holding>.of(
        current.holdings,
      );
      int wallet = current.walletBalancePaise;
      final Holding? existing = holdings[command.symbol];

      if (command.side == OrderSide.buy) {
        if (total > wallet) {
          return const OrderExecutionFailure(OrderFailure.insufficientFunds);
        }
        wallet -= total;
        final int existingQuantity = existing?.quantity ?? 0;
        final int newQuantity = existingQuantity + command.quantity;
        final int acquisitionTotal =
            (existingQuantity * (existing?.averagePricePaise ?? 0)) + total;
        holdings[command.symbol] = Holding(
          symbol: command.symbol,
          quantity: newQuantity,
          averagePricePaise:
              (acquisitionTotal + newQuantity ~/ 2) ~/ newQuantity,
        );
      } else {
        if (existing == null || command.quantity > existing.quantity) {
          return const OrderExecutionFailure(OrderFailure.insufficientHoldings);
        }
        wallet += total;
        final int remaining = existing.quantity - command.quantity;
        if (remaining == 0) {
          holdings.remove(command.symbol);
        } else {
          holdings[command.symbol] = Holding(
            symbol: command.symbol,
            quantity: remaining,
            averagePricePaise: existing.averagePricePaise,
          );
        }
      }

      final DateTime executedAt = _clock();
      final TradeOrder order = TradeOrder(
        id: _orderIdGenerator(),
        symbol: command.symbol,
        side: command.side,
        quantity: command.quantity,
        executionPricePaise: price,
        orderValuePaise: total,
        executedAt: executedAt,
      );
      final TradingLedger updated = TradingLedger(
        walletBalancePaise: wallet,
        holdings: holdings,
        orders: <TradeOrder>[...current.orders, order],
        revision: current.revision + 1,
      );
      try {
        await _repository.save(updated);
      } catch (_) {
        return const OrderExecutionFailure(OrderFailure.persistenceFailure);
      }
      _ledger.value = updated;
      return OrderExecutionSuccess(order: order, ledger: updated);
    } finally {
      _executing = false;
    }
  }
}
