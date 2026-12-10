/// Immutable definition of a stock supported by the local market feed.
class Stock {
  /// Creates a supported stock definition.
  const Stock({
    required this.symbol,
    required this.companyName,
    required this.initialPricePaise,
    required this.referencePricePaise,
  });

  /// NSE trading symbol.
  final String symbol;

  /// Full company name displayed below the symbol.
  final String companyName;

  /// Price used when the local feed starts.
  final int initialPricePaise;

  /// Stable baseline used for absolute and percentage change.
  final int referencePricePaise;
}

/// Canonical ordered universe shown on the Market screen.
abstract final class SupportedStocks {
  /// All ten supported NSE stocks in design-reference order.
  static const List<Stock> all = <Stock>[
    Stock(
      symbol: 'RELIANCE',
      companyName: 'Reliance Industries',
      initialPricePaise: 294560,
      referencePricePaise: 290720,
    ),
    Stock(
      symbol: 'TCS',
      companyName: 'Tata Consultancy Services',
      initialPricePaise: 411225,
      referencePricePaise: 413200,
    ),
    Stock(
      symbol: 'INFY',
      companyName: 'Infosys',
      initialPricePaise: 187410,
      referencePricePaise: 185925,
    ),
    Stock(
      symbol: 'HDFCBANK',
      companyName: 'HDFC Bank',
      initialPricePaise: 173850,
      referencePricePaise: 172730,
    ),
    Stock(
      symbol: 'ICICIBANK',
      companyName: 'ICICI Bank',
      initialPricePaise: 128940,
      referencePricePaise: 129570,
    ),
    Stock(
      symbol: 'SBIN',
      companyName: 'State Bank of India',
      initialPricePaise: 84290,
      referencePricePaise: 83375,
    ),
    Stock(
      symbol: 'ITC',
      companyName: 'ITC Limited',
      initialPricePaise: 47865,
      referencePricePaise: 47455,
    ),
    Stock(
      symbol: 'LT',
      companyName: 'Larsen & Toubro',
      initialPricePaise: 364280,
      referencePricePaise: 359040,
    ),
    Stock(
      symbol: 'BHARTIARTL',
      companyName: 'Bharti Airtel',
      initialPricePaise: 161830,
      referencePricePaise: 159640,
    ),
    Stock(
      symbol: 'AXISBANK',
      companyName: 'Axis Bank',
      initialPricePaise: 116475,
      referencePricePaise: 116925,
    ),
  ];

  /// Returns the stock whose symbol exactly matches [symbol].
  ///
  /// Throws [StateError] when [symbol] is not in the supported universe.
  static Stock bySymbol(String symbol) {
    return all.firstWhere((Stock stock) => stock.symbol == symbol);
  }
}
