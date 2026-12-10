import 'dart:async';
import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:trade_app/features/market/models/feed_interval.dart';
import 'package:trade_app/features/market/models/market_quote.dart';
import 'package:trade_app/features/market/models/stock.dart';
import 'package:trade_app/features/market/repositories/market_settings_repository.dart';

/// Centralized source of live prices for every application feature.
class MarketDataService extends GetxService with WidgetsBindingObserver {
  /// Creates the market engine backed by [settings].
  MarketDataService(this._settings, {Random? random})
    : _random = random ?? Random();

  final MarketSettingsRepository _settings;
  final Random _random;
  final Map<String, Rx<MarketQuote>> _quotes = <String, Rx<MarketQuote>>{};
  final Rx<FeedInterval> _feedInterval = FeedInterval.normal.obs;
  final RxBool _priceFlashesEnabled = true.obs;

  Timer? _timer;
  bool _isInitialized = false;
  bool _isForeground = true;

  /// Currently selected feed interval.
  FeedInterval get feedInterval => _feedInterval.value;

  /// Whether brief gain and loss surface flashes are enabled.
  bool get priceFlashesEnabled => _priceFlashesEnabled.value;

  /// Whether the engine timer is actively generating prices.
  bool get isRunning => _timer?.isActive ?? false;

  /// Initializes seed quotes, stored preferences, and the market timer.
  ///
  /// Returns after the service is ready for synchronous quote reads. Throws
  /// an exception when the settings repository cannot read persisted values.
  Future<void> initialize() async {
    if (_isInitialized) {
      return;
    }

    _feedInterval.value = _settings.readFeedInterval();
    _priceFlashesEnabled.value = _settings.readPriceFlashesEnabled();

    final DateTime initializedAt = DateTime.now();
    for (final Stock stock in SupportedStocks.all) {
      _quotes[stock.symbol] = MarketQuote(
        symbol: stock.symbol,
        previousTickPricePaise: stock.initialPricePaise,
        currentPricePaise: stock.initialPricePaise,
        referencePricePaise: stock.referencePricePaise,
        lastUpdatedAt: initializedAt,
        movementDirection: PriceMovement.unchanged,
        flashSequence: 0,
      ).obs;
    }

    WidgetsBinding.instance.addObserver(this);
    _isInitialized = true;
    _restartTimer();
  }

  /// Returns the independently observable quote for [symbol].
  ///
  /// Throws [StateError] when the service is not initialized or [ArgumentError]
  /// when [symbol] is not supported.
  Rx<MarketQuote> quoteFor(String symbol) {
    if (!_isInitialized) {
      throw StateError('Market data has not been initialized.');
    }
    final Rx<MarketQuote>? quote = _quotes[symbol];
    if (quote == null) {
      throw ArgumentError.value(symbol, 'symbol', 'Unsupported stock symbol.');
    }
    return quote;
  }

  /// Returns the latest immutable quote snapshot for [symbol].
  ///
  /// Throws the same errors as [quoteFor].
  MarketQuote latestQuote(String symbol) => quoteFor(symbol).value;

  /// Applies and persists a new market [interval] immediately.
  ///
  /// Returns after the preference has been durably stored.
  Future<void> setFeedInterval(FeedInterval interval) async {
    if (_feedInterval.value == interval) {
      return;
    }
    await _settings.saveFeedInterval(interval);
    _feedInterval.value = interval;
    _restartTimer();
  }

  /// Applies and persists the price-flash [enabled] preference.
  ///
  /// Returns after the preference has been durably stored.
  Future<void> setPriceFlashesEnabled(bool enabled) async {
    if (_priceFlashesEnabled.value == enabled) {
      return;
    }
    await _settings.savePriceFlashesEnabled(enabled);
    _priceFlashesEnabled.value = enabled;
  }

  /// Pauses or resumes market generation with the application lifecycle.
  ///
  /// [state] is the latest platform lifecycle state. Returns after the timer
  /// has been synchronized with foreground availability.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _isForeground = state == AppLifecycleState.resumed;
    if (_isForeground) {
      _restartTimer();
    } else {
      _timer?.cancel();
    }
  }

  /// Releases the lifecycle observer and active timer.
  ///
  /// Returns after all service-owned runtime resources are released.
  @override
  void onClose() {
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.onClose();
  }

  /// Restarts price generation using the currently selected interval.
  void _restartTimer() {
    _timer?.cancel();
    if (!_isInitialized || !_isForeground) {
      return;
    }
    _timer = Timer.periodic(_feedInterval.value.duration, (_) => _tick());
  }

  /// Generates one bounded, independently randomized tick for every stock.
  void _tick() {
    final DateTime updatedAt = DateTime.now();
    for (final Stock stock in SupportedStocks.all) {
      final Rx<MarketQuote> reactiveQuote = _quotes[stock.symbol]!;
      final MarketQuote previous = reactiveQuote.value;
      final int maximumStep = max(1, previous.currentPricePaise * 8 ~/ 10000);
      int delta = _random.nextInt(maximumStep * 2 + 1) - maximumStep;
      if (delta == 0) {
        delta = _random.nextBool() ? 1 : -1;
      }

      final int lowerBound = stock.initialPricePaise * 80 ~/ 100;
      final int upperBound = stock.initialPricePaise * 120 ~/ 100;
      final int nextPrice = min(
        upperBound,
        max(lowerBound, previous.currentPricePaise + delta),
      );
      final PriceMovement movement = nextPrice > previous.currentPricePaise
          ? PriceMovement.up
          : PriceMovement.down;

      reactiveQuote.value = MarketQuote(
        symbol: stock.symbol,
        previousTickPricePaise: previous.currentPricePaise,
        currentPricePaise: nextPrice,
        referencePricePaise: previous.referencePricePaise,
        lastUpdatedAt: updatedAt,
        movementDirection: movement,
        flashSequence: previous.flashSequence + 1,
      );
    }
  }
}
