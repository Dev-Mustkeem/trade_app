import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trade_app/core/theme/app_theme.dart';
import 'package:trade_app/core/widgets/primary_app_header.dart';
import 'package:trade_app/core/widgets/primary_scaffold.dart';
import 'package:trade_app/core/widgets/trade_bottom_navigation.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('matches reference header and navigation geometry', (
    WidgetTester tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: PrimaryScaffold(
          title: 'Watchlist',
          subtitle: 'NSE Market Feed',
          balancePaise: 15000000,
          selectedIndex: 0,
          onControlsPressed: () {},
          onDestinationSelected: (_) {},
          body: const SizedBox.expand(),
        ),
      ),
    );

    expect(tester.getSize(find.byType(PrimaryAppHeader)).height, 62);
    expect(tester.getSize(find.byType(TradeBottomNavigation)).height, 66);
    expect(find.text('021'), findsOneWidget);
    expect(find.text('Watchlist'), findsNWidgets(2));
    expect(find.text('NSE Market Feed'), findsOneWidget);
    expect(find.text('₹1,50,000.00'), findsOneWidget);
  });

  testWidgets('forwards header and destination interactions', (
    WidgetTester tester,
  ) async {
    int? destination;
    bool controlsPressed = false;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: PrimaryScaffold(
          title: 'Market',
          subtitle: 'NSE Market Feed',
          balancePaise: 15000000,
          selectedIndex: 1,
          onControlsPressed: () => controlsPressed = true,
          onDestinationSelected: (int value) => destination = value,
          body: const SizedBox.expand(),
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('primary-header-controls')));
    await tester.tap(find.text('Trade'));

    expect(controlsPressed, isTrue);
    expect(destination, 2);
  });
}
