import 'package:hive/hive.dart';
import 'package:trade_app/core/storage/local_storage_service.dart';
import 'package:trade_app/core/storage/storage_boxes.dart';
import 'package:trade_app/core/storage/storage_keys.dart';
import 'package:trade_app/features/trading/models/trading_ledger.dart';

/// Persistence contract for the complete financial ledger snapshot.
abstract interface class TradingRepository {
  /// Seeds or validates the stored ledger.
  Future<void> initialize();

  /// Returns the latest committed ledger.
  TradingLedger read();

  /// Atomically persists [ledger].
  Future<void> save(TradingLedger ledger);
}

/// Hive-backed repository storing the ledger under one atomic key.
class HiveTradingRepository implements TradingRepository {
  /// Creates a repository using initialized [storage].
  HiveTradingRepository(this._storage);

  final LocalStorageService _storage;
  bool _initialized = false;

  /// Seeds the reference ledger or validates existing data.
  @override
  Future<void> initialize() async {
    if (_initialized) return;
    final Box<dynamic> box = _storage.box(StorageBoxes.tradingState);
    final Object? stored = box.get(StorageKeys.tradingLedger);
    if (stored == null) {
      await box.put(
        StorageKeys.tradingLedger,
        SeedTradingLedger.create().toMap(),
      );
    } else {
      TradingLedger.fromMap(stored);
    }
    _initialized = true;
  }

  /// Reads the validated ledger after initialization.
  @override
  TradingLedger read() {
    if (!_initialized) {
      throw StateError('Trading repository has not been initialized.');
    }
    return TradingLedger.fromMap(
      _storage.box(StorageBoxes.tradingState).get(StorageKeys.tradingLedger),
    );
  }

  /// Stores [ledger] as one complete primitive snapshot.
  @override
  Future<void> save(TradingLedger ledger) {
    if (!_initialized) {
      throw StateError('Trading repository has not been initialized.');
    }
    return _storage
        .box(StorageBoxes.tradingState)
        .put(StorageKeys.tradingLedger, ledger.toMap());
  }
}
