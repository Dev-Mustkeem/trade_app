import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:trade_app/features/market/models/feed_interval.dart';
import 'package:trade_app/features/market/repositories/market_settings_repository.dart';
import 'package:trade_app/features/market/services/market_data_service.dart';
import 'package:trade_app/features/trading/models/order_command.dart';
import 'package:trade_app/features/trading/models/order_execution_result.dart';
import 'package:trade_app/features/trading/models/order_side.dart';
import 'package:trade_app/features/trading/models/trading_ledger.dart';
import 'package:trade_app/features/trading/repositories/trading_repository.dart';
import 'package:trade_app/features/trading/services/trading_service.dart';

/// Verifies atomic financial execution and validation rules.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('buy deducts wallet and updates weighted average', () async {
    final _TradingHarness harness = await _TradingHarness.create();

    final OrderExecutionResult result = await harness.service.execute(
      const OrderCommand(symbol: 'RELIANCE', side: OrderSide.buy, quantity: 10),
    );

    expect(result, isA<OrderExecutionSuccess>());
    expect(harness.service.ledger.walletBalancePaise, 12054400);
    expect(harness.service.ledger.holdingFor('RELIANCE')?.quantity, 22);
    expect(
      harness.service.ledger.holdingFor('RELIANCE')?.averagePricePaise,
      285527,
    );
    expect(harness.service.ledger.orders.single.orderValuePaise, 2945600);
    expect(harness.repository.saved, 1);
    harness.dispose();
  });

  test('sell credits wallet and removes a zero holding', () async {
    final _TradingHarness harness = await _TradingHarness.create();

    final OrderExecutionResult result = await harness.service.execute(
      const OrderCommand(symbol: 'TCS', side: OrderSide.sell, quantity: 5),
    );

    expect(result, isA<OrderExecutionSuccess>());
    expect(harness.service.ledger.holdingFor('TCS'), isNull);
    expect(harness.service.ledger.walletBalancePaise, 17056125);
    harness.dispose();
  });

  test('rejects insufficient funds and holdings without mutation', () async {
    final _TradingHarness harness = await _TradingHarness.create();
    final TradingLedger original = harness.service.ledger;

    final OrderExecutionResult buy = await harness.service.execute(
      const OrderCommand(symbol: 'TCS', side: OrderSide.buy, quantity: 100),
    );
    final OrderExecutionResult sell = await harness.service.execute(
      const OrderCommand(symbol: 'TCS', side: OrderSide.sell, quantity: 6),
    );

    expect(
      (buy as OrderExecutionFailure).failure,
      OrderFailure.insufficientFunds,
    );
    expect(
      (sell as OrderExecutionFailure).failure,
      OrderFailure.insufficientHoldings,
    );
    expect(harness.service.ledger, same(original));
    expect(harness.repository.saved, 0);
    harness.dispose();
  });

  test('does not publish ledger when persistence fails', () async {
    final _TradingHarness harness = await _TradingHarness.create(
      failWrites: true,
    );
    final TradingLedger original = harness.service.ledger;

    final OrderExecutionResult result = await harness.service.execute(
      const OrderCommand(symbol: 'ITC', side: OrderSide.buy, quantity: 1),
    );

    expect(
      (result as OrderExecutionFailure).failure,
      OrderFailure.persistenceFailure,
    );
    expect(harness.service.ledger, same(original));
    harness.dispose();
  });

  test('rejects a duplicate submission while persistence is pending', () async {
    final Completer<void> gate = Completer<void>();
    final _TradingHarness harness = await _TradingHarness.create(gate: gate);
    final Future<OrderExecutionResult> first = harness.service.execute(
      const OrderCommand(symbol: 'ITC', side: OrderSide.buy, quantity: 1),
    );
    await Future<void>.delayed(Duration.zero);

    final OrderExecutionResult duplicate = await harness.service.execute(
      const OrderCommand(symbol: 'ITC', side: OrderSide.buy, quantity: 1),
    );
    gate.complete();
    await first;

    expect(
      (duplicate as OrderExecutionFailure).failure,
      OrderFailure.duplicateSubmission,
    );
    expect(harness.service.ledger.orders.length, 1);
    harness.dispose();
  });
}

/// Initialized trading dependencies owned by one test.
class _TradingHarness {
  _TradingHarness(this.marketData, this.repository, this.service);

  final MarketDataService marketData;
  final _MemoryTradingRepository repository;
  final TradingService service;

  static Future<_TradingHarness> create({
    bool failWrites = false,
    Completer<void>? gate,
  }) async {
    final MarketDataService marketData = MarketDataService(
      _MemoryMarketSettingsRepository(),
    );
    await marketData.initialize();
    final _MemoryTradingRepository repository = _MemoryTradingRepository(
      failWrites: failWrites,
      gate: gate,
    );
    final TradingService service = TradingService(
      repository,
      marketData,
      clock: () => DateTime(2026, 12, 8, 10, 8, 12),
      orderIdGenerator: () => 'order-1',
    );
    await service.initialize();
    return _TradingHarness(marketData, repository, service);
  }

  void dispose() => marketData.onClose();
}

/// In-memory atomic ledger persistence with controlled failure and delay.
class _MemoryTradingRepository implements TradingRepository {
  _MemoryTradingRepository({this.failWrites = false, this.gate});

  final bool failWrites;
  final Completer<void>? gate;
  TradingLedger ledger = SeedTradingLedger.create();
  int saved = 0;

  @override
  Future<void> initialize() async {}

  @override
  TradingLedger read() => ledger;

  @override
  Future<void> save(TradingLedger value) async {
    if (gate != null) await gate!.future;
    if (failWrites) throw StateError('Write failed.');
    ledger = value;
    saved++;
  }
}

/// Default in-memory market preferences.
class _MemoryMarketSettingsRepository implements MarketSettingsRepository {
  @override
  FeedInterval readFeedInterval() => FeedInterval.normal;

  @override
  bool readPriceFlashesEnabled() => true;

  @override
  Future<void> saveFeedInterval(FeedInterval interval) async {}

  @override
  Future<void> savePriceFlashesEnabled(bool enabled) async {}
}
