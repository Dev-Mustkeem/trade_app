/// Immutable named collection of ordered stock symbols.
class Watchlist {
  /// Creates a watchlist identified by [id] with [name] and [stockSymbols].
  Watchlist({
    required this.id,
    required this.name,
    required List<String> stockSymbols,
  }) : stockSymbols = List<String>.unmodifiable(stockSymbols);

  /// Stable persistence and navigation identifier.
  final String id;

  /// User-facing collection name.
  final String name;

  /// Stock symbols in their user-defined display order.
  final List<String> stockSymbols;

  /// Creates a modified immutable copy.
  ///
  /// [name] replaces the current name when supplied. [stockSymbols] replaces
  /// the ordered symbol collection when supplied. Returns the copied model.
  Watchlist copyWith({String? name, List<String>? stockSymbols}) {
    return Watchlist(
      id: id,
      name: name ?? this.name,
      stockSymbols: stockSymbols ?? this.stockSymbols,
    );
  }

  /// Converts this watchlist into a Hive-compatible map.
  ///
  /// Returns a map containing only primitive values supported by Hive.
  Map<String, Object> toMap() {
    return <String, Object>{
      'id': id,
      'name': name,
      'stockSymbols': stockSymbols,
    };
  }

  /// Creates a validated watchlist from persisted [value].
  ///
  /// Returns an immutable watchlist. Throws [FormatException] when a required
  /// field is missing, malformed, empty, or contains duplicate symbols.
  factory Watchlist.fromMap(Object? value) {
    if (value is! Map) {
      throw const FormatException('Watchlist record must be a map.');
    }

    final Object? idValue = value['id'];
    final Object? nameValue = value['name'];
    final Object? symbolsValue = value['stockSymbols'];
    if (idValue is! String || idValue.trim().isEmpty) {
      throw const FormatException('Watchlist ID is invalid.');
    }
    if (nameValue is! String || nameValue.trim().isEmpty) {
      throw const FormatException('Watchlist name is invalid.');
    }
    if (symbolsValue is! List ||
        symbolsValue.any((Object? item) => item is! String)) {
      throw const FormatException('Watchlist symbols are invalid.');
    }

    final List<String> symbols = List<String>.unmodifiable(
      symbolsValue.cast<String>(),
    );
    if (symbols.toSet().length != symbols.length) {
      throw const FormatException('Watchlist symbols must be unique.');
    }

    return Watchlist(id: idValue, name: nameValue, stockSymbols: symbols);
  }
}

/// Provides the exact first-launch watchlists from the supplied design.
abstract final class SeedWatchlists {
  /// Ordered watchlists shown when no persisted watchlists exist.
  static final List<Watchlist> all = List<Watchlist>.unmodifiable(<Watchlist>[
    Watchlist(
      id: 'core-nifty',
      name: 'Core Nifty',
      stockSymbols: <String>[
        'RELIANCE',
        'TCS',
        'INFY',
        'HDFCBANK',
        'ICICIBANK',
      ],
    ),
    Watchlist(
      id: 'banking',
      name: 'Banking',
      stockSymbols: <String>['HDFCBANK', 'SBIN', 'AXISBANK'],
    ),
    Watchlist(id: 'ideas', name: 'Ideas', stockSymbols: <String>[]),
  ]);
}
