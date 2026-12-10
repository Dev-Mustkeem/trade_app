import 'package:flutter/material.dart';
import 'package:trade_app/core/theme/app_colors.dart';
import 'package:trade_app/core/theme/app_typography.dart';

/// Identifies the four persistent primary destinations.
enum PrimaryDestination {
  /// Saved stock lists.
  watchlist,

  /// Complete live market feed.
  market,

  /// Buy and sell order ticket.
  trade,

  /// Portfolio holdings.
  holdings,
}

/// Four-item bottom navigation matching the supplied primary screens.
class TradeBottomNavigation extends StatelessWidget {
  /// Creates primary navigation with [selectedIndex] and [onDestinationSelected].
  const TradeBottomNavigation({
    required this.selectedIndex,
    required this.onDestinationSelected,
    super.key,
  });

  /// Zero-based active destination index.
  final int selectedIndex;

  /// Callback invoked with the newly selected zero-based index.
  final ValueChanged<int> onDestinationSelected;

  /// Builds the fixed-height bottom navigation.
  ///
  /// [context] supplies inherited directionality and semantics.
  /// Returns four equally sized, accessible navigation destinations.
  /// Throws [RangeError] when [selectedIndex] is outside the destination range.
  @override
  Widget build(BuildContext context) {
    if (selectedIndex < 0 ||
        selectedIndex >= PrimaryDestination.values.length) {
      throw RangeError.range(
        selectedIndex,
        0,
        PrimaryDestination.values.length - 1,
        'selectedIndex',
      );
    }

    return Container(
      height: 66,
      decoration: const BoxDecoration(
        color: AppColors.background,
        border: Border(top: BorderSide(color: AppColors.borderSubtle)),
      ),
      child: Row(
        children: List<Widget>.generate(
          PrimaryDestination.values.length,
          (int index) => Expanded(
            child: _NavigationDestination(
              destination: PrimaryDestination.values[index],
              selected: index == selectedIndex,
              onPressed: () => onDestinationSelected(index),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavigationDestination extends StatelessWidget {
  const _NavigationDestination({
    required this.destination,
    required this.selected,
    required this.onPressed,
  });

  final PrimaryDestination destination;
  final bool selected;
  final VoidCallback onPressed;

  String get _label => switch (destination) {
    PrimaryDestination.watchlist => 'Watchlist',
    PrimaryDestination.market => 'Market',
    PrimaryDestination.trade => 'Trade',
    PrimaryDestination.holdings => 'Holdings',
  };

  IconData get _icon => switch (destination) {
    PrimaryDestination.watchlist =>
      selected ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
    PrimaryDestination.market => Icons.candlestick_chart_rounded,
    PrimaryDestination.trade => Icons.swap_horiz_rounded,
    PrimaryDestination.holdings =>
      selected ? Icons.pie_chart_rounded : Icons.pie_chart_outline_rounded,
  };

  /// Builds one primary destination with its selected visual state.
  ///
  /// [context] supplies inherited directionality and semantics.
  /// Returns one equal-width interactive destination.
  @override
  Widget build(BuildContext context) {
    final Color color = selected
        ? AppColors.primaryDeep
        : AppColors.textSecondary;
    return Semantics(
      selected: selected,
      button: true,
      label: _label,
      child: InkResponse(
        onTap: onPressed,
        containedInkWell: true,
        highlightShape: BoxShape.rectangle,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(_icon, size: 22, color: color),
            const SizedBox(height: 4),
            Text(
              _label,
              style: AppTypography.labelMedium.copyWith(
                color: color,
                fontWeight: FontWeight.w400,
                letterSpacing: 0,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
