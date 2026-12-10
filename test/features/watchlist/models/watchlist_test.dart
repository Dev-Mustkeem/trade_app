import 'package:flutter_test/flutter_test.dart';
import 'package:trade_app/features/watchlist/models/watchlist.dart';

/// Verifies immutable watchlist serialization and seed definitions.
void main() {
  test('round-trips a serialized watchlist', () {
    final Watchlist source = Watchlist(
      id: 'income',
      name: 'Income',
      stockSymbols: <String>['ITC', 'SBIN'],
    );

    final Watchlist decoded = Watchlist.fromMap(source.toMap());

    expect(decoded.id, source.id);
    expect(decoded.name, source.name);
    expect(decoded.stockSymbols, source.stockSymbols);
  });

  test('rejects duplicate persisted symbols', () {
    expect(
      () => Watchlist.fromMap(<String, Object>{
        'id': 'duplicate',
        'name': 'Duplicate',
        'stockSymbols': <String>['TCS', 'TCS'],
      }),
      throwsFormatException,
    );
  });

  test('provides the three reference watchlists', () {
    expect(SeedWatchlists.all.map((Watchlist item) => item.name), <String>[
      'Core Nifty',
      'Banking',
      'Ideas',
    ]);
    expect(SeedWatchlists.all.first.stockSymbols, <String>[
      'RELIANCE',
      'TCS',
      'INFY',
      'HDFCBANK',
      'ICICIBANK',
    ]);
    expect(SeedWatchlists.all.last.stockSymbols, isEmpty);
  });
}
