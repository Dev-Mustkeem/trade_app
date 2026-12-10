import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:trade_app/core/storage/local_storage_service.dart';
import 'package:trade_app/core/storage/storage_boxes.dart';
import 'package:trade_app/core/storage/storage_keys.dart';
import 'package:trade_app/features/watchlist/models/watchlist.dart';
import 'package:trade_app/features/watchlist/repositories/watchlist_repository.dart';

/// Verifies Hive watchlist seeding, restoration, and validation behavior.
void main() {
  late Directory directory;
  late Box<dynamic> box;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('trade-watchlists-');
    Hive.init(directory.path);
    box = await Hive.openBox<dynamic>(StorageBoxes.watchlists);
  });

  tearDown(() async {
    await Hive.close();
    await directory.delete(recursive: true);
  });

  test('seeds and restores the reference collection', () async {
    final HiveWatchlistRepository repository = HiveWatchlistRepository(
      _BoxStorageService(box),
    );
    await repository.initialize();

    expect(repository.readAll().length, 3);

    final List<Watchlist> changed = List<Watchlist>.of(repository.readAll());
    changed[0] = changed[0].copyWith(stockSymbols: <String>['TCS', 'RELIANCE']);
    await repository.saveAll(changed);

    final HiveWatchlistRepository restored = HiveWatchlistRepository(
      _BoxStorageService(box),
    );
    await restored.initialize();
    expect(restored.readAll().first.stockSymbols, <String>['TCS', 'RELIANCE']);
  });

  test('rejects malformed persisted records', () async {
    await box.put(StorageKeys.watchlistRecords, <String, Object>{});
    final HiveWatchlistRepository repository = HiveWatchlistRepository(
      _BoxStorageService(box),
    );

    expect(repository.initialize, throwsFormatException);
  });

  test('rejects unsupported stock symbols', () async {
    final HiveWatchlistRepository repository = HiveWatchlistRepository(
      _BoxStorageService(box),
    );
    await repository.initialize();

    expect(
      () => repository.saveAll(<Watchlist>[
        Watchlist(
          id: 'invalid',
          name: 'Invalid',
          stockSymbols: <String>['UNKNOWN'],
        ),
      ]),
      throwsArgumentError,
    );
  });
}

/// Supplies a pre-opened Hive box to the production repository in tests.
class _BoxStorageService extends LocalStorageService {
  /// Creates the storage adapter around [box].
  _BoxStorageService(this._box);

  final Box<dynamic> _box;

  /// Returns the test box for the canonical watchlist [name].
  ///
  /// Throws [ArgumentError] for any box outside this test's scope.
  @override
  Box<dynamic> box(String name) {
    if (name != StorageBoxes.watchlists) {
      throw ArgumentError.value(name, 'name', 'Unexpected box.');
    }
    return _box;
  }
}
