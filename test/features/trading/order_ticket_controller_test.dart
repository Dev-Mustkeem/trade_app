import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:trade_app/features/app_shell/controllers/app_shell_controller.dart';
import 'package:trade_app/features/market/models/feed_interval.dart';
import 'package:trade_app/features/market/repositories/market_settings_repository.dart';
import 'package:trade_app/features/market/services/market_data_service.dart';
import 'package:trade_app/features/trading/controllers/order_ticket_controller.dart';
import 'package:trade_app/features/trading/models/order_execution_result.dart';
import 'package:trade_app/features/trading/models/order_side.dart';
import 'package:trade_app/features/trading/models/trading_ledger.dart';
import 'package:trade_app/features/trading/repositories/trading_repository.dart';
import 'package:trade_app/features/trading/services/trading_service.dart';

/// Verifies ticket input coordination and inline validation.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(Get.reset);

  test('rejects malformed quantity before service execution', () async {
    final _TicketHarness harness = await _TicketHarness.create();
    harness.controller.quantityController.text = '';

    final OrderExecutionResult? result = await harness.controller.submit();

    expect(
      (result as OrderExecutionFailure).failure,
      OrderFailure.invalidQuantity,
    );
    expect(harness.controller.error, 'Enter a positive whole-number quantity.');
    expect(harness.trading.ledger.orders, isEmpty);
    harness.dispose();
  });

  test('reacts to shell stock preselection and sell validation', () async {
    final _TicketHarness harness = await _TicketHarness.create();
    harness.shell.openTrade('TCS');
    harness.controller.selectSide(OrderSide.sell);
    harness.controller.selectQuantity(10);

    final OrderExecutionResult? result = await harness.controller.submit();

    expect(harness.controller.selectedSymbol, 'TCS');
    expect(
      (result as OrderExecutionFailure).failure,
      OrderFailure.insufficientHoldings,
    );
    expect(harness.controller.error, 'Quantity exceeds the available holding.');
    harness.dispose();
  });

  test('presents the immutable result after successful execution', () async {
    OrderExecutionSuccess? presented;
    final _TicketHarness harness = await _TicketHarness.create(
      presenter: (OrderExecutionSuccess result) async {
        presented = result;
      },
    );

    final OrderExecutionResult? result = await harness.controller.submit();

    expect(result, isA<OrderExecutionSuccess>());
    expect(presented, same(result));
    expect(presented!.order.quantity, 10);
    expect(presented!.ledger.revision, 1);
    harness.dispose();
  });
}

/// Initialized dependencies for ticket-controller tests.
class _TicketHarness {
  _TicketHarness(this.marketData, this.trading, this.shell, this.controller);

  final MarketDataService marketData;
  final TradingService trading;
  final AppShellController shell;
  final OrderTicketController controller;

  static Future<_TicketHarness> create({
    OrderConfirmationPresenter? presenter,
  }) async {
    final MarketDataService marketData = MarketDataService(
      _MemoryMarketSettingsRepository(),
    );
    await marketData.initialize();
    final TradingService trading = TradingService(
      _MemoryTradingRepository(),
      marketData,
    );
    await trading.initialize();
    final AppShellController shell = AppShellController();
    final OrderTicketController controller = OrderTicketController(
      marketData,
      trading,
      shell,
      presenter,
    );
    Get.put<AppShellController>(shell);
    Get.put<OrderTicketController>(controller);
    return _TicketHarness(marketData, trading, shell, controller);
  }

  void dispose() => marketData.onClose();
}

/// Mutable in-memory ledger persistence.
class _MemoryTradingRepository implements TradingRepository {
  TradingLedger ledger = SeedTradingLedger.create();

  @override
  Future<void> initialize() async {}

  @override
  TradingLedger read() => ledger;

  @override
  Future<void> save(TradingLedger value) async {
    ledger = value;
  }
}

/// Default market preferences for ticket tests.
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
