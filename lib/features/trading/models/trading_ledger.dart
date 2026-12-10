import 'dart:collection';

import 'package:trade_app/features/trading/models/holding.dart';
import 'package:trade_app/features/trading/models/trade_order.dart';

/// Immutable atomic snapshot of wallet, holdings, and executed orders.
class TradingLedger {
  /// Creates a ledger snapshot and defensively copies its collections.
  TradingLedger({
    required this.walletBalancePaise,
    required Map<String, Holding> holdings,
    required List<TradeOrder> orders,
    required this.revision,
  }) : holdings = UnmodifiableMapView<String, Holding>(
         Map<String, Holding>.of(holdings),
       ),
       orders = UnmodifiableListView<TradeOrder>(List<TradeOrder>.of(orders));

  /// Available wallet funds represented as integer paise.
  final int walletBalancePaise;

  /// Holdings indexed by their supported stock symbol.
  final UnmodifiableMapView<String, Holding> holdings;

  /// Executed orders in chronological insertion order.
  final UnmodifiableListView<TradeOrder> orders;

  /// Monotonically increasing committed-ledger revision.
  final int revision;

  /// Returns the holding for [symbol], or `null` when no shares are owned.
  Holding? holdingFor(String symbol) => holdings[symbol];

  /// Converts this complete snapshot into Hive-compatible primitive values.
  Map<String, Object> toMap() => <String, Object>{
    'walletBalancePaise': walletBalancePaise,
    'holdings': holdings.values
        .map((Holding item) => item.toMap())
        .toList(growable: false),
    'orders': orders
        .map((TradeOrder item) => item.toMap())
        .toList(growable: false),
    'revision': revision,
  };

  /// Creates a validated ledger from persisted [value].
  ///
  /// Throws [FormatException] for malformed money, revision, collections, or
  /// duplicate holding symbols.
  factory TradingLedger.fromMap(Object? value) {
    if (value is! Map) {
      throw const FormatException('Trading ledger must be a map.');
    }
    final Object? wallet = value['walletBalancePaise'];
    final Object? holdingsValue = value['holdings'];
    final Object? ordersValue = value['orders'];
    final Object? revision = value['revision'];
    if (wallet is! int || wallet < 0 || revision is! int || revision < 0) {
      throw const FormatException('Ledger wallet or revision is invalid.');
    }
    if (holdingsValue is! List || ordersValue is! List) {
      throw const FormatException('Ledger collections are invalid.');
    }
    final List<Holding> holdingItems = holdingsValue
        .map<Holding>(Holding.fromMap)
        .toList(growable: false);
    final Map<String, Holding> holdings = <String, Holding>{};
    for (final Holding holding in holdingItems) {
      if (holdings.containsKey(holding.symbol)) {
        throw const FormatException('Holding symbols must be unique.');
      }
      holdings[holding.symbol] = holding;
    }
    final List<TradeOrder> orders = ordersValue
        .map<TradeOrder>(TradeOrder.fromMap)
        .toList(growable: false);
    return TradingLedger(
      walletBalancePaise: wallet,
      holdings: holdings,
      orders: orders,
      revision: revision,
    );
  }
}

/// Supplies the exact opening wallet and holdings from the UI references.
abstract final class SeedTradingLedger {
  /// Opening wallet balance of ₹1,50,000.00.
  static const int walletBalancePaise = 15000000;

  /// Creates a fresh opening ledger with seven reference holdings.
  static TradingLedger create() => TradingLedger(
    walletBalancePaise: walletBalancePaise,
    holdings: const <String, Holding>{
      'RELIANCE': Holding(
        symbol: 'RELIANCE',
        quantity: 12,
        averagePricePaise: 278000,
      ),
      'BHARTIARTL': Holding(
        symbol: 'BHARTIARTL',
        quantity: 15,
        averagePricePaise: 151000,
      ),
      'INFY': Holding(symbol: 'INFY', quantity: 18, averagePricePaise: 179000),
      'SBIN': Holding(symbol: 'SBIN', quantity: 40, averagePricePaise: 81000),
      'ITC': Holding(symbol: 'ITC', quantity: 60, averagePricePaise: 46200),
      'ICICIBANK': Holding(
        symbol: 'ICICIBANK',
        quantity: 25,
        averagePricePaise: 126500,
      ),
      'TCS': Holding(symbol: 'TCS', quantity: 5, averagePricePaise: 419500),
    },
    orders: const <TradeOrder>[],
    revision: 0,
  );
}
