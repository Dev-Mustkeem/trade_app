import 'package:flutter_test/flutter_test.dart';
import 'package:trade_app/features/market/models/market_quote.dart';

void main() {
  test('calculates absolute and percentage change from reference price', () {
    final MarketQuote quote = MarketQuote(
      symbol: 'RELIANCE',
      previousTickPricePaise: 294500,
      currentPricePaise: 294560,
      referencePricePaise: 290720,
      lastUpdatedAt: DateTime(2026, 12, 9),
      movementDirection: PriceMovement.up,
      flashSequence: 1,
    );

    expect(quote.changePaise, 3840);
    expect(quote.changePercentage, closeTo(1.3209, 0.0001));
    expect(quote.isAdvancing, isTrue);
  });

  test('marks a quote below its reference as declining', () {
    final MarketQuote quote = MarketQuote(
      symbol: 'TCS',
      previousTickPricePaise: 411300,
      currentPricePaise: 411225,
      referencePricePaise: 413200,
      lastUpdatedAt: DateTime(2026, 12, 9),
      movementDirection: PriceMovement.down,
      flashSequence: 1,
    );

    expect(quote.changePaise, -1975);
    expect(quote.changePercentage, closeTo(-0.4780, 0.0001));
    expect(quote.isAdvancing, isFalse);
  });
}
