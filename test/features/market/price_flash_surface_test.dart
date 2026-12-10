import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trade_app/core/theme/app_colors.dart';
import 'package:trade_app/features/market/models/market_quote.dart';
import 'package:trade_app/features/market/widgets/price_flash_surface.dart';

void main() {
  testWidgets('uses gain surface for an upward tick then resets', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_surface(_quote(sequence: 0)));
    await tester.pumpWidget(
      _surface(_quote(sequence: 1, movement: PriceMovement.up)),
    );

    expect(_surfaceColor(tester), AppColors.gainSurface);
    await tester.pump(const Duration(milliseconds: 300));
    expect(_surfaceColor(tester), AppColors.background);
  });

  testWidgets('uses loss surface for a downward tick', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_surface(_quote(sequence: 0)));
    await tester.pumpWidget(
      _surface(_quote(sequence: 1, movement: PriceMovement.down)),
    );

    expect(_surfaceColor(tester), AppColors.lossSurface);
  });

  testWidgets('does not flash when disabled or reduced motion is enabled', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_surface(_quote(sequence: 0)));
    await tester.pumpWidget(
      _surface(_quote(sequence: 1, movement: PriceMovement.up), enabled: false),
    );
    expect(_surfaceColor(tester), AppColors.background);

    await tester.pumpWidget(
      _surface(
        _quote(sequence: 2, movement: PriceMovement.up),
        disableAnimations: true,
      ),
    );
    expect(_surfaceColor(tester), AppColors.background);
  });

  testWidgets('clears an active flash immediately when disabled', (
    WidgetTester tester,
  ) async {
    final MarketQuote activeQuote = _quote(
      sequence: 1,
      movement: PriceMovement.up,
    );
    await tester.pumpWidget(_surface(_quote(sequence: 0)));
    await tester.pumpWidget(_surface(activeQuote));
    expect(_surfaceColor(tester), AppColors.gainSurface);

    await tester.pumpWidget(_surface(activeQuote, enabled: false));
    expect(_surfaceColor(tester), AppColors.background);
  });
}

Widget _surface(
  MarketQuote quote, {
  bool enabled = true,
  bool disableAnimations = false,
}) {
  return MaterialApp(
    home: MediaQuery(
      data: MediaQueryData(disableAnimations: disableAnimations),
      child: PriceFlashSurface(
        quote: quote,
        enabled: enabled,
        decoration: const BoxDecoration(color: AppColors.background),
        child: const SizedBox(width: 100, height: 70),
      ),
    ),
  );
}

MarketQuote _quote({
  required int sequence,
  PriceMovement movement = PriceMovement.unchanged,
}) {
  return MarketQuote(
    symbol: 'RELIANCE',
    previousTickPricePaise: 294500,
    currentPricePaise: 294560,
    referencePricePaise: 290720,
    lastUpdatedAt: DateTime(2026, 12, 10),
    movementDirection: movement,
    flashSequence: sequence,
  );
}

Color? _surfaceColor(WidgetTester tester) {
  final AnimatedContainer container = tester.widget<AnimatedContainer>(
    find.byType(AnimatedContainer),
  );
  return (container.decoration! as BoxDecoration).color;
}
