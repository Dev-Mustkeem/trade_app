import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trade_app/app.dart';
import 'package:trade_app/features/trading/models/order_execution_result.dart';
import 'package:trade_app/features/trading/models/order_side.dart';
import 'package:trade_app/features/trading/models/trade_order.dart';
import 'package:trade_app/features/trading/models/trading_ledger.dart';
import 'package:trade_app/features/trading/views/order_confirmation_view.dart';

/// Verifies immutable confirmation content, actions, and compact rendering.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('renders committed order values and dispatches both actions', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    int holdingsActions = 0;
    int historyActions = 0;

    await tester.pumpWidget(
      TradeApplication(
        home: OrderConfirmationView(
          result: _success(),
          onViewHoldings: () => holdingsActions++,
          onViewOrderHistory: () => historyActions++,
        ),
      ),
    );

    expect(find.text('Order Executed'), findsOneWidget);
    expect(
      find.text('Your market Buy order was filled at the latest LTP.'),
      findsOneWidget,
    );
    expect(find.text('RELIANCE'), findsOneWidget);
    expect(find.text('Reliance Industries'), findsOneWidget);
    expect(find.text('BUY · MARKET'), findsOneWidget);
    expect(find.text('10 shares'), findsOneWidget);
    expect(find.text('₹2,945.60'), findsOneWidget);
    expect(find.text('08 Dec 2026, 10:08:12'), findsOneWidget);
    expect(find.text('₹29,456.00'), findsOneWidget);
    expect(find.text('₹1,20,544.00'), findsOneWidget);

    await tester.tap(find.text('View Portfolio Holdings'));
    await tester.tap(find.text('View Order History'));
    expect(holdingsActions, 1);
    expect(historyActions, 1);
  });

  testWidgets('does not overflow on a compact phone', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      TradeApplication(
        home: OrderConfirmationView(
          result: _success(),
          onViewHoldings: () {},
          onViewOrderHistory: () {},
        ),
      ),
    );

    expect(find.byType(SingleChildScrollView), findsOneWidget);
    expect(find.text('Order Executed'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

/// Creates a fixed committed result matching the supplied UI reference.
OrderExecutionSuccess _success() {
  final TradeOrder order = TradeOrder(
    id: 'order-1',
    symbol: 'RELIANCE',
    side: OrderSide.buy,
    quantity: 10,
    executionPricePaise: 294560,
    orderValuePaise: 2945600,
    executedAt: DateTime(2026, 12, 8, 10, 8, 12),
  );
  final TradingLedger seeded = SeedTradingLedger.create();
  return OrderExecutionSuccess(
    order: order,
    ledger: TradingLedger(
      walletBalancePaise: 12054400,
      holdings: seeded.holdings,
      orders: <TradeOrder>[order],
      revision: 1,
    ),
  );
}
