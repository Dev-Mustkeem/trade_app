import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:trade_app/core/storage/local_storage_service.dart';
import 'package:trade_app/core/storage/storage_boxes.dart';
import 'package:trade_app/core/storage/storage_keys.dart';
import 'package:trade_app/features/trading/models/trading_ledger.dart';
import 'package:trade_app/features/trading/repositories/trading_repository.dart';

/// Verifies Hive trading-ledger seeding, restoration, and validation behavior.
void main() {
  late Directory directory;
  late Box<dynamic> box;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('trade-ledger-');
    Hive.init(directory.path);
    box = await Hive.openBox<dynamic>(StorageBoxes.tradingState);
  });

  tearDown(() async {
    await Hive.close();
    await directory.delete(recursive: true);
  });

  test('seeds and restores a complete ledger snapshot', () async {
    final HiveTradingRepository repository = HiveTradingRepository(
      _BoxStorageService(box),
    );
    await repository.initialize();

    final TradingLedger seeded = repository.read();
    expect(seeded.walletBalancePaise, SeedTradingLedger.walletBalancePaise);
    expect(seeded.holdings.length, 7);

    final TradingLedger changed = TradingLedger(
      walletBalancePaise: seeded.walletBalancePaise - 100000,
      holdings: seeded.holdings,
      orders: seeded.orders,
      revision: seeded.revision + 1,
    );
    await repository.save(changed);

    final HiveTradingRepository restored = HiveTradingRepository(
      _BoxStorageService(box),
    );
    await restored.initialize();
    expect(restored.read().walletBalancePaise, changed.walletBalancePaise);
    expect(restored.read().revision, 1);
  });

  test('rejects malformed persisted ledgers', () async {
    await box.put(StorageKeys.tradingLedger, <String, Object>{});
    final HiveTradingRepository repository = HiveTradingRepository(
      _BoxStorageService(box),
    );

    expect(repository.initialize, throwsFormatException);
  });
}

/// Supplies a pre-opened Hive box to the production repository in tests.
class _BoxStorageService extends LocalStorageService {
  /// Creates the storage adapter around [box].
  _BoxStorageService(this._box);

  final Box<dynamic> _box;

  /// Returns the test box for the canonical trading-state [name].
  ///
  /// Throws [ArgumentError] for any box outside this test's scope.
  @override
  Box<dynamic> box(String name) {
    if (name != StorageBoxes.tradingState) {
      throw ArgumentError.value(name, 'name', 'Unexpected box.');
    }
    return _box;
  }
}
