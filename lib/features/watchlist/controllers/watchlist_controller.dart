import 'dart:collection';

import 'package:get/get.dart';
import 'package:trade_app/features/market/models/stock.dart';
import 'package:trade_app/features/market/services/market_data_service.dart';
import 'package:trade_app/features/watchlist/models/watchlist.dart';
import 'package:trade_app/features/watchlist/models/watchlist_operation_status.dart';
import 'package:trade_app/features/watchlist/repositories/watchlist_repository.dart';

/// Coordinates watchlist selection, ordering, removal, and navigation.
class WatchlistController extends GetxController {
  /// Creates a controller using persisted [repository], shared [marketData],
  /// and application-shell navigation callbacks.
  WatchlistController(
    this._repository,
    this._marketData,
    this._onOpenTrade,
    this._onAddStocks, {
    String Function()? idGenerator,
  }) : _idGenerator = idGenerator ?? _defaultId;

  final WatchlistRepository _repository;
  final MarketDataService _marketData;
  final void Function(String symbol) _onOpenTrade;
  final void Function(String watchlistId) _onAddStocks;
  final String Function() _idGenerator;
  final RxList<Watchlist> _watchlists = <Watchlist>[].obs;
  final RxnString _selectedId = RxnString();
  bool _isMutating = false;

  /// Creates a time-based identifier for newly created watchlists.
  static String _defaultId() =>
      'watchlist-${DateTime.now().microsecondsSinceEpoch}';

  /// All watchlists in their persisted display order.
  UnmodifiableListView<Watchlist> get watchlists =>
      UnmodifiableListView<Watchlist>(_watchlists);

  /// Currently selected watchlist, or `null` when no lists exist.
  Watchlist? get selectedWatchlist {
    final String? selectedId = _selectedId.value;
    if (selectedId == null) {
      return null;
    }
    return _watchlists.firstWhereOrNull(
      (Watchlist item) => item.id == selectedId,
    );
  }

  /// Returns the watchlist identified by [id], or `null` when it was removed.
  Watchlist? watchlistById(String id) {
    return _watchlists.firstWhereOrNull((Watchlist item) => item.id == id);
  }

  /// Centralized quote source shared with Market and future portfolio screens.
  MarketDataService get marketData => _marketData;

  /// Reads the persisted watchlists when GetX activates this controller.
  ///
  /// Returns after reactive state is populated. Throws when repository data is
  /// malformed because continuing would present an inconsistent collection.
  @override
  void onInit() {
    super.onInit();
    final List<Watchlist> stored = _repository.readAll();
    _watchlists.assignAll(stored);
    _selectedId.value = stored.firstOrNull?.id;
  }

  /// Selects the watchlist identified by [id].
  ///
  /// Returns after selection changes. Throws [ArgumentError] when [id] is not
  /// present in the current collection.
  void selectWatchlist(String id) {
    if (!_watchlists.any((Watchlist item) => item.id == id)) {
      throw ArgumentError.value(id, 'id', 'Unknown watchlist.');
    }
    _selectedId.value = id;
  }

  /// Resolves each symbol in [watchlist] to its immutable stock definition.
  ///
  /// Returns stocks in the persisted watchlist order. Throws [StateError] when
  /// persisted data references a stock outside the supported universe.
  List<Stock> stocksFor(Watchlist watchlist) {
    return List<Stock>.unmodifiable(
      watchlist.stockSymbols.map(SupportedStocks.bySymbol),
    );
  }

  /// Persists a drag operation from [oldIndex] to [newIndex].
  ///
  /// Returns `true` when the new ordering is stored. Returns `false` for an
  /// invalid, unchanged, or concurrent operation, or when persistence fails.
  Future<bool> reorderStock(int oldIndex, int newIndex) async {
    final Watchlist? selected = selectedWatchlist;
    if (selected == null || _isMutating) {
      return false;
    }

    if (oldIndex < 0 ||
        oldIndex >= selected.stockSymbols.length ||
        newIndex < 0 ||
        newIndex >= selected.stockSymbols.length ||
        newIndex == oldIndex) {
      return false;
    }

    final List<String> reordered = List<String>.of(selected.stockSymbols);
    final String symbol = reordered.removeAt(oldIndex);
    reordered.insert(newIndex, symbol);
    return _persistWatchlist(selected.copyWith(stockSymbols: reordered));
  }

  /// Removes [symbol] only from the selected watchlist.
  ///
  /// Returns `true` after persistence succeeds. Returns `false` when no list is
  /// selected, the symbol is absent, another mutation is active, or storage
  /// rejects the update.
  Future<bool> removeStock(String symbol) async {
    final Watchlist? selected = selectedWatchlist;
    if (selected == null ||
        _isMutating ||
        !selected.stockSymbols.contains(symbol)) {
      return false;
    }
    final List<String> remaining = selected.stockSymbols
        .where((String item) => item != symbol)
        .toList(growable: false);
    return _persistWatchlist(selected.copyWith(stockSymbols: remaining));
  }

  /// Adds or removes [symbol] in [watchlistId] and persists the collection.
  ///
  /// [shouldInclude] adds the symbol when `true` and removes it when `false`.
  /// Returns `true` after a changed collection is stored. Returns `false` for
  /// an invalid, duplicate, unchanged, concurrent, or failed operation.
  Future<bool> setStockMembership({
    required String watchlistId,
    required String symbol,
    required bool shouldInclude,
  }) async {
    final Watchlist? watchlist = watchlistById(watchlistId);
    if (watchlist == null || _isMutating) {
      return false;
    }
    try {
      SupportedStocks.bySymbol(symbol);
    } on StateError {
      return false;
    }

    final bool containsSymbol = watchlist.stockSymbols.contains(symbol);
    if (containsSymbol == shouldInclude) {
      return false;
    }

    final List<String> symbols = List<String>.of(watchlist.stockSymbols);
    if (shouldInclude) {
      if (symbols.length >= SupportedStocks.all.length) {
        return false;
      }
      symbols.add(symbol);
    } else {
      symbols.remove(symbol);
    }
    return _persistWatchlist(watchlist.copyWith(stockSymbols: symbols));
  }

  /// Creates and persists an empty watchlist using [name].
  ///
  /// Returns a typed status describing success, validation failure, concurrent
  /// mutation, or persistence rollback.
  Future<WatchlistOperationStatus> createWatchlist(String name) async {
    final String normalizedName = name.trim();
    final WatchlistOperationStatus? validation = _validateName(normalizedName);
    if (validation != null) {
      return validation;
    }
    if (_isMutating) {
      return WatchlistOperationStatus.busy;
    }

    String id = _idGenerator();
    if (_watchlists.any((Watchlist item) => item.id == id)) {
      id = '$id-${_watchlists.length}';
    }
    final Watchlist created = Watchlist(
      id: id,
      name: normalizedName,
      stockSymbols: const <String>[],
    );
    _isMutating = true;
    _watchlists.add(created);
    _selectedId.value ??= created.id;
    try {
      await _repository.saveAll(_watchlists.toList(growable: false));
      return WatchlistOperationStatus.success;
    } catch (_) {
      _watchlists.removeWhere((Watchlist item) => item.id == created.id);
      if (_selectedId.value == created.id) {
        _selectedId.value = _watchlists.firstOrNull?.id;
      }
      return WatchlistOperationStatus.persistenceFailure;
    } finally {
      _isMutating = false;
    }
  }

  /// Renames [watchlistId] to the validated [name].
  ///
  /// Returns a typed status and preserves the previous name when persistence
  /// fails.
  Future<WatchlistOperationStatus> renameWatchlist(
    String watchlistId,
    String name,
  ) async {
    final Watchlist? existing = watchlistById(watchlistId);
    if (existing == null) {
      return WatchlistOperationStatus.notFound;
    }
    final String normalizedName = name.trim();
    final WatchlistOperationStatus? validation = _validateName(
      normalizedName,
      excludingId: watchlistId,
    );
    if (validation != null) {
      return validation;
    }
    if (existing.name == normalizedName) {
      return WatchlistOperationStatus.success;
    }
    if (_isMutating) {
      return WatchlistOperationStatus.busy;
    }
    final bool saved = await _persistWatchlist(
      existing.copyWith(name: normalizedName),
    );
    return saved
        ? WatchlistOperationStatus.success
        : WatchlistOperationStatus.persistenceFailure;
  }

  /// Deletes the watchlist identified by [watchlistId].
  ///
  /// Returns a typed status. Deletion never mutates prices, holdings, or order
  /// history, and rolls back when persistence fails.
  Future<WatchlistOperationStatus> deleteWatchlist(String watchlistId) async {
    final int index = _watchlists.indexWhere(
      (Watchlist item) => item.id == watchlistId,
    );
    if (index < 0) {
      return WatchlistOperationStatus.notFound;
    }
    if (_isMutating) {
      return WatchlistOperationStatus.busy;
    }

    _isMutating = true;
    final Watchlist removed = _watchlists.removeAt(index);
    final String? previousSelectedId = _selectedId.value;
    if (previousSelectedId == watchlistId) {
      _selectedId.value = _watchlists.firstOrNull?.id;
    }
    try {
      await _repository.saveAll(_watchlists.toList(growable: false));
      return WatchlistOperationStatus.success;
    } catch (_) {
      _watchlists.insert(index, removed);
      _selectedId.value = previousSelectedId;
      return WatchlistOperationStatus.persistenceFailure;
    } finally {
      _isMutating = false;
    }
  }

  /// Opens the Trade destination with [symbol] preselected.
  ///
  /// Returns after the application shell receives the navigation request.
  void openTrade(String symbol) {
    _onOpenTrade(symbol);
  }

  /// Requests the Add Stocks screen for the selected watchlist.
  ///
  /// Returns after the navigation request is dispatched. Does nothing when no
  /// watchlist is selected.
  void openAddStocks() {
    final Watchlist? selected = selectedWatchlist;
    if (selected != null) {
      _onAddStocks(selected.id);
    }
  }

  /// Validates [name] and detects duplicates outside [excludingId].
  WatchlistOperationStatus? _validateName(String name, {String? excludingId}) {
    if (name.isEmpty || name.length > 24) {
      return WatchlistOperationStatus.invalidName;
    }
    final String normalizedName = name.toLowerCase();
    if (_watchlists.any(
      (Watchlist item) =>
          item.id != excludingId &&
          item.name.trim().toLowerCase() == normalizedName,
    )) {
      return WatchlistOperationStatus.duplicateName;
    }
    return null;
  }

  /// Optimistically replaces and persists [updated], rolling back on failure.
  Future<bool> _persistWatchlist(Watchlist updated) async {
    final int index = _watchlists.indexWhere(
      (Watchlist item) => item.id == updated.id,
    );
    if (index < 0) {
      return false;
    }

    _isMutating = true;
    final Watchlist previous = _watchlists[index];
    _watchlists[index] = updated;
    try {
      await _repository.saveAll(_watchlists.toList(growable: false));
      return true;
    } catch (_) {
      _watchlists[index] = previous;
      return false;
    } finally {
      _isMutating = false;
    }
  }
}
