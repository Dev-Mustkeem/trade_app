import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:trade_app/features/app_shell/controllers/app_shell_controller.dart';
import 'package:trade_app/features/market/models/market_quote.dart';
import 'package:trade_app/features/market/models/stock.dart';
import 'package:trade_app/features/market/services/market_data_service.dart';
import 'package:trade_app/features/trading/models/order_command.dart';
import 'package:trade_app/features/trading/models/order_execution_result.dart';
import 'package:trade_app/features/trading/models/order_side.dart';
import 'package:trade_app/features/trading/services/trading_service.dart';

/// Presents a committed order confirmation and completes when it is dismissed.
typedef OrderConfirmationPresenter =
    Future<void> Function(OrderExecutionSuccess result);

/// Coordinates order-ticket inputs, live estimates, and submission.
class OrderTicketController extends GetxController {
  /// Creates the controller using centralized market and ledger services.
  OrderTicketController(
    this._marketData,
    this._trading,
    this._appShell, [
    this._presentConfirmation,
  ]);

  final MarketDataService _marketData;
  final TradingService _trading;
  final AppShellController _appShell;
  final OrderConfirmationPresenter? _presentConfirmation;
  final RxString _selectedSymbol = SupportedStocks.all.first.symbol.obs;
  final Rx<OrderSide> _side = OrderSide.buy.obs;
  final RxnString _error = RxnString();
  final RxBool _submitting = false.obs;
  Worker? _symbolWorker;

  /// Editable positive whole-number quantity.
  final TextEditingController quantityController = TextEditingController(
    text: '10',
  );

  /// All supported stock definitions.
  List<Stock> get stocks => SupportedStocks.all;

  /// Selected stock symbol.
  String get selectedSymbol => _selectedSymbol.value;

  /// Selected immutable stock definition.
  Stock get selectedStock => SupportedStocks.bySymbol(selectedSymbol);

  /// Current order side.
  OrderSide get side => _side.value;

  /// Latest inline validation error.
  String? get error => _error.value;

  /// Whether an order submission is pending.
  bool get isSubmitting => _submitting.value;

  /// Centralized quote source used by the live ticket card.
  MarketDataService get marketData => _marketData;

  /// Current committed wallet balance.
  int get walletBalancePaise => _trading.ledger.walletBalancePaise;

  /// Held quantity for the selected stock.
  int get heldQuantity => _trading.quantityHeld(selectedSymbol);

  /// Latest quote for the selected stock.
  MarketQuote get quote => _marketData.latestQuote(selectedSymbol);

  /// Parsed positive quantity, or zero for empty/malformed input.
  int get quantity => int.tryParse(quantityController.text.trim()) ?? 0;

  /// Current live estimated value in paise.
  int get estimatedValuePaise => quantity * quote.currentPricePaise;

  /// Subscribes to stock requests originating from Market and Watchlist.
  @override
  void onInit() {
    super.onInit();
    final String? pending = _appShell.pendingTradeSymbol;
    if (pending != null) _selectedSymbol.value = pending;
    _symbolWorker = ever<String?>(_appShell.pendingTradeSymbolState, (value) {
      if (value != null) selectSymbol(value);
    });
  }

  /// Selects supported [symbol] and clears stale validation.
  void selectSymbol(String symbol) {
    SupportedStocks.bySymbol(symbol);
    _selectedSymbol.value = symbol;
    _error.value = null;
  }

  /// Selects the Buy or Sell [value].
  void selectSide(OrderSide value) {
    _side.value = value;
    _error.value = null;
  }

  /// Replaces quantity input with positive preset [value].
  void selectQuantity(int value) {
    if (value <= 0) throw ArgumentError.value(value, 'value');
    quantityController.text = value.toString();
    _error.value = null;
    _selectedSymbol.refresh();
  }

  /// Recalculates presentation after manual quantity input.
  void quantityChanged(String value) {
    _error.value = null;
    _selectedSymbol.refresh();
  }

  /// Validates and submits one order at the latest available LTP.
  Future<OrderExecutionResult?> submit() async {
    if (_submitting.value) return null;
    final String raw = quantityController.text.trim();
    final int? parsed = int.tryParse(raw);
    if (parsed == null || parsed <= 0 || raw.contains('.')) {
      _error.value = 'Enter a positive whole-number quantity.';
      return const OrderExecutionFailure(OrderFailure.invalidQuantity);
    }

    _submitting.value = true;
    try {
      final OrderExecutionResult result = await _trading.execute(
        OrderCommand(symbol: selectedSymbol, side: side, quantity: parsed),
      );
      if (result case OrderExecutionFailure(:final failure)) {
        _error.value = switch (failure) {
          OrderFailure.insufficientFunds =>
            'Insufficient wallet balance for this order.',
          OrderFailure.insufficientHoldings =>
            'Quantity exceeds the available holding.',
          OrderFailure.duplicateSubmission =>
            'This order is already being processed.',
          OrderFailure.persistenceFailure =>
            'Could not save the order. Try again.',
          _ => 'Enter a valid order quantity.',
        };
      } else if (result case final OrderExecutionSuccess success) {
        _error.value = null;
        await _presentConfirmation?.call(success);
      }
      return result;
    } finally {
      _submitting.value = false;
    }
  }

  /// Releases text and reactive resources.
  @override
  void onClose() {
    _symbolWorker?.dispose();
    quantityController.dispose();
    super.onClose();
  }
}
