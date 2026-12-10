import 'package:flutter_test/flutter_test.dart';
import 'package:trade_app/features/market/models/stock.dart';

void main() {
  test('contains the ten stocks in the supplied design order', () {
    expect(SupportedStocks.all, hasLength(10));
    expect(SupportedStocks.all.map((Stock stock) => stock.symbol), <String>[
      'RELIANCE',
      'TCS',
      'INFY',
      'HDFCBANK',
      'ICICIBANK',
      'SBIN',
      'ITC',
      'LT',
      'BHARTIARTL',
      'AXISBANK',
    ]);
  });

  test('rejects an unsupported symbol lookup', () {
    expect(() => SupportedStocks.bySymbol('UNKNOWN'), throwsStateError);
  });
}
