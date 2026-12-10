import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:trade_app/core/widgets/trade_bottom_navigation.dart';

/// Coordinates the persistent primary destination selected by the user.
class AppShellController extends GetxController {
  /// Creates the shell with an optional contextual header callback.
  AppShellController([this._onControlsPressed]);

  final VoidCallback? _onControlsPressed;
  final RxInt _selectedIndex = PrimaryDestination.watchlist.index.obs;
  final RxnString _pendingTradeSymbol = RxnString();

  /// Currently selected zero-based primary destination index.
  int get selectedIndex => _selectedIndex.value;

  /// Symbol most recently passed into the Trade destination.
  String? get pendingTradeSymbol => _pendingTradeSymbol.value;

  /// Reactive symbol requests consumed by the persistent Trade controller.
  RxnString get pendingTradeSymbolState => _pendingTradeSymbol;

  /// Selects the primary destination at [index].
  ///
  /// Returns after the observable selection has been updated. Throws
  /// [RangeError] when [index] is outside the four primary destinations.
  void changeTab(int index) {
    if (index < 0 || index >= PrimaryDestination.values.length) {
      throw RangeError.range(
        index,
        0,
        PrimaryDestination.values.length - 1,
        'index',
      );
    }
    _selectedIndex.value = index;
  }

  /// Opens the Trade destination with [symbol] ready for ticket selection.
  ///
  /// Returns after the symbol and primary destination have been updated.
  void openTrade(String symbol) {
    _pendingTradeSymbol.value = symbol;
    _selectedIndex.value = PrimaryDestination.trade.index;
  }

  /// Opens the contextual controls destination for the active implementation.
  ///
  /// Returns after the configured navigation callback is dispatched. Does
  /// nothing when the destination has not been implemented.
  void openControls() {
    _onControlsPressed?.call();
  }
}
