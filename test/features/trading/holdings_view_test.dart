import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:trade_app/core/theme/app_theme.dart';
import 'package:trade_app/core/utils/app_formatters.dart';
import 'package:trade_app/features/market/models/feed_interval.dart';
import 'package:trade_app/features/market/repositories/market_settings_repository.dart';
import 'package:trade_app/features/market/services/market_data_service.dart';
import 'package:trade_app/features/trading/controllers/holdings_controller.dart';
import 'package:trade_app/features/trading/models/holding.dart';
import 'package:trade_app/features/trading/models/trade_order.dart';
import 'package:trade_app/features/trading/models/trading_ledger.dart';
import 'package:trade_app/features/trading/repositories/trading_repository.dart';
import 'package:trade_app/features/trading/services/trading_service.dart';
import 'package:trade_app/features/trading/views/holdings_view.dart';

/// Verifies Holdings reference values, interactions, and responsive states.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    Get.testMode = true;
  });

  tearDown(Get.reset);

  testWidgets('renders exact reference totals and opens Trade', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final _ViewHarness harness = await _pumpHoldings(tester);

    expect(find.text('Current Value'), findsOneWidget);
    expect(find.text('₹2,08,586.75'), findsOneWidget);
    expect(find.text('₹2,00,950.00'), findsOneWidget);
    expect(find.text('+₹7,636.75 (+3.80%)'), findsOneWidget);
    expect(find.text('7 Stocks'), findsOneWidget);
    expect(find.text('RELIANCE'), findsOneWidget);
    expect(find.text('12 qty · Avg ₹2,780.00'), findsOneWidget);
    expect(find.text('₹35,347.20'), findsOneWidget);
    expect(find.text('+₹1,987.20 (+5.96%)'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey<String>('holding-RELIANCE')));
    expect(harness.openedSymbol, 'RELIANCE');
    harness.dispose();
  });

  testWidgets('changes the visible sort order', (WidgetTester tester) async {
    final _ViewHarness harness = await _pumpHoldings(tester);

    await tester.tap(find.text('Symbol'));
    await tester.pump();

    expect(harness.controller.positions.first.holding.symbol, 'BHARTIARTL');
    expect(
      find.byKey(const ValueKey<String>('holding-BHARTIARTL')),
      findsOneWidget,
    );
    harness.dispose();
  });

  testWidgets('updates aggregate valuation after a market tick', (
    WidgetTester tester,
  ) async {
    final _ViewHarness harness = await _pumpHoldings(tester);
    final int before = harness.controller.summary.currentValuePaise;

    await tester.pump(const Duration(milliseconds: 1501));
    final int after = harness.controller.summary.currentValuePaise;

    expect(after, isNot(before));
    expect(find.text(AppFormatters.currencyFromPaise(after)), findsOneWidget);
    harness.dispose();
  });

  testWidgets('renders populated holdings without overflow at compact width', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final _ViewHarness harness = await _pumpHoldings(tester);

    expect(find.text('7 Stocks'), findsOneWidget);
    expect(find.text('RELIANCE'), findsOneWidget);
    expect(tester.takeException(), isNull);
    harness.dispose();
  });

  testWidgets('shows the empty portfolio state', (WidgetTester tester) async {
    final _ViewHarness harness = await _pumpHoldings(tester, empty: true);

    expect(find.text('0 Stocks'), findsOneWidget);
    expect(find.text('₹0.00'), findsWidgets);
    expect(find.text('No holdings yet'), findsOneWidget);
    harness.dispose();
  });
}

/// Pumps Holdings with either the reference or an empty ledger.
Future<_ViewHarness> _pumpHoldings(
  WidgetTester tester, {
  bool empty = false,
}) async {
  final MarketDataService marketData = MarketDataService(
    _MemoryMarketSettingsRepository(),
    random: Random(1),
  );
  await marketData.initialize();
  final TradingLedger seeded = SeedTradingLedger.create();
  final TradingLedger ledger = empty
      ? TradingLedger(
          walletBalancePaise: seeded.walletBalancePaise,
          holdings: const <String, Holding>{},
          orders: const <TradeOrder>[],
          revision: 0,
        )
      : seeded;
  final TradingService trading = TradingService(
    _MemoryTradingRepository(ledger),
    marketData,
  );
  await trading.initialize();
  late _ViewHarness harness;
  final HoldingsController controller = HoldingsController(
    trading,
    marketData,
    (String symbol) => harness.openedSymbol = symbol,
  );
  harness = _ViewHarness(marketData, controller);
  Get.put<HoldingsController>(controller);
  await tester.pumpWidget(
    GetMaterialApp(theme: AppTheme.light, home: const HoldingsView()),
  );
  return harness;
}

/// Captures view navigation and owns the market timer.
class _ViewHarness {
  /// Creates a harness for [marketData].
  _ViewHarness(this.marketData, this.controller);

  final MarketDataService marketData;
  final HoldingsController controller;
  String? openedSymbol;

  /// Releases the active market timer.
  void dispose() => marketData.onClose();
}

/// Mutable in-memory ledger persistence for widget tests.
class _MemoryTradingRepository implements TradingRepository {
  _MemoryTradingRepository(this.ledger);

  TradingLedger ledger;

  @override
  Future<void> initialize() async {}

  @override
  TradingLedger read() => ledger;

  @override
  Future<void> save(TradingLedger value) async {
    ledger = value;
  }
}

/// Default market preferences required by Holdings widget tests.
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
