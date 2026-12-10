import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:trade_app/core/storage/storage_boxes.dart';
import 'package:trade_app/core/storage/storage_keys.dart';

/// Initializes and owns the application's permanent local Hive boxes.
class LocalStorageService extends GetxService {
  /// Current on-device schema understood by this application build.
  static const int currentSchemaVersion = 1;

  bool _isInitialized = false;

  /// Whether every required box has been opened successfully.
  bool get isInitialized => _isInitialized;

  /// Initializes Hive, opens all required boxes, and validates the schema.
  ///
  /// Returns after local persistence is ready for feature repositories.
  /// Throws [HiveError] when Hive initialization or box opening fails, and
  /// [StateError] when stored data uses a newer unsupported schema version.
  Future<void> initialize() async {
    if (_isInitialized) {
      return;
    }

    await Hive.initFlutter();
    for (final String boxName in StorageBoxes.required) {
      await Hive.openBox<dynamic>(boxName);
    }

    await _validateAndSeedSchema();
    _isInitialized = true;
  }

  /// Returns an already-open application box by its canonical [name].
  ///
  /// Throws [StateError] when initialization has not completed or [HiveError]
  /// when [name] is not open.
  Box<dynamic> box(String name) {
    if (!_isInitialized) {
      throw StateError('Local storage has not been initialized.');
    }
    return Hive.box<dynamic>(name);
  }

  /// Validates the stored schema and writes first-launch schema metadata.
  ///
  /// Returns after any required schema metadata has been persisted. Throws
  /// [StateError] when the stored version is malformed or unsupported.
  Future<void> _validateAndSeedSchema() async {
    final Box<dynamic> settings = Hive.box<dynamic>(StorageBoxes.appSettings);
    final Object? storedValue = settings.get(StorageKeys.schemaVersion);

    if (storedValue == null) {
      await settings.put(StorageKeys.schemaVersion, currentSchemaVersion);
      return;
    }

    if (storedValue is! int) {
      throw StateError('The stored schema version is invalid.');
    }
    if (storedValue > currentSchemaVersion) {
      throw StateError(
        'Stored schema version $storedValue is newer than supported version '
        '$currentSchemaVersion.',
      );
    }
  }
}
