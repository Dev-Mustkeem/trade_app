import 'package:flutter_test/flutter_test.dart';
import 'package:trade_app/features/app_shell/controllers/app_shell_controller.dart';

void main() {
  test('starts on Watchlist and changes the selected destination', () {
    final AppShellController controller = AppShellController();

    expect(controller.selectedIndex, 0);

    controller.changeTab(2);

    expect(controller.selectedIndex, 2);
  });

  test('rejects an out-of-range destination', () {
    final AppShellController controller = AppShellController();

    expect(() => controller.changeTab(4), throwsRangeError);
    expect(controller.selectedIndex, 0);
  });

  test('opens Trade with the requested stock symbol', () {
    final AppShellController controller = AppShellController();

    controller.openTrade('RELIANCE');

    expect(controller.selectedIndex, 2);
    expect(controller.pendingTradeSymbol, 'RELIANCE');
  });
}
