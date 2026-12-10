import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:trade_app/features/market/models/market_quote.dart';
import 'package:trade_app/features/market/services/market_data_service.dart';
import 'package:trade_app/features/trading/models/holding.dart';
import 'package:trade_app/features/trading/models/holding_position.dart';
import 'package:trade_app/features/trading/models/holding_sort.dart';
import 'package:trade_app/features/trading/services/trading_service.dart';

/// Coordinates live portfolio valuation, sorting, and Trade navigation.
class HoldingsController extends GetxController {
  /// Creates the controller from authoritative ledger and market services.
  HoldingsController(this._trading, this._marketData, this._openTrade);

  final TradingService _trading;
  final MarketDataService _marketData;
  final ValueChanged<String> _openTrade;
  final Rx<HoldingSort> _selectedSort = HoldingSort.profitAndLoss.obs;

  /// Current position ordering strategy.
  HoldingSort get selectedSort => _selectedSort.value;

  /// Central market service used by price-flash presentation.
  MarketDataService get marketData => _marketData;

  /// Current live positions ordered by [selectedSort].
  List<HoldingPosition> get positions {
    final List<HoldingPosition> items = _trading.ledger.holdings.values
        .map((Holding holding) {
          final MarketQuote quote = _marketData.quoteFor(holding.symbol).value;
          return HoldingPosition(holding: holding, quote: quote);
        })
        .toList(growable: true);
    items.sort(_comparePositions);
    return List<HoldingPosition>.unmodifiable(items);
  }

  /// Aggregate valuation reconciled from the current live positions.
  PortfolioSummary get summary {
    final List<HoldingPosition> currentPositions = positions;
    return PortfolioSummary(
      stockCount: currentPositions.length,
      investedValuePaise: currentPositions.fold<int>(
        0,
        (int total, HoldingPosition item) => total + item.investedValuePaise,
      ),
      currentValuePaise: currentPositions.fold<int>(
        0,
        (int total, HoldingPosition item) => total + item.currentValuePaise,
      ),
    );
  }

  /// Applies [sort] immediately to the reactive position list.
  void selectSort(HoldingSort sort) {
    _selectedSort.value = sort;
  }

  /// Opens the Trade destination with [symbol] preselected.
  void openTrade(String symbol) {
    _openTrade(symbol);
  }

  /// Compares positions according to the active strategy and stable symbol tie.
  int _comparePositions(HoldingPosition left, HoldingPosition right) {
    final int result = switch (selectedSort) {
      HoldingSort.profitAndLoss => right.unrealizedProfitLossPaise.compareTo(
        left.unrealizedProfitLossPaise,
      ),
      HoldingSort.value => right.currentValuePaise.compareTo(
        left.currentValuePaise,
      ),
      HoldingSort.symbol => left.holding.symbol.compareTo(right.holding.symbol),
    };
    return result == 0
        ? left.holding.symbol.compareTo(right.holding.symbol)
        : result;
  }
}
