import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trade_app/features/market/models/feed_interval.dart';
import 'package:trade_app/features/market/models/market_quote.dart';
import 'package:trade_app/features/market/repositories/market_settings_repository.dart';
import 'package:trade_app/features/market/services/market_data_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('initializes all quotes and generates isolated live updates', (
    WidgetTester tester,
  ) async {
    final _MemoryMarketSettingsRepository repository =
        _MemoryMarketSettingsRepository();
    final MarketDataService service = MarketDataService(
      repository,
      random: _IncreasingRandom(),
    );
    await service.initialize();
    final MarketQuote initial = service.latestQuote('RELIANCE');
    await service.setFeedInterval(FeedInterval.stress);
    await tester.pump(const Duration(milliseconds: 201));
    final MarketQuote updated = service.latestQuote('RELIANCE');

    expect(initial.flashSequence, 0);
    expect(updated.flashSequence, 1);
    expect(updated.previousTickPricePaise, initial.currentPricePaise);
    expect(updated.currentPricePaise, greaterThan(initial.currentPricePaise));
    service.onClose();
  });

  testWidgets('persists settings before changing active state', (
    WidgetTester tester,
  ) async {
    final _MemoryMarketSettingsRepository repository =
        _MemoryMarketSettingsRepository();
    final MarketDataService service = MarketDataService(repository);
    await service.initialize();

    await service.setFeedInterval(FeedInterval.fast);
    await service.setPriceFlashesEnabled(false);

    expect(repository.feedInterval, FeedInterval.fast);
    expect(repository.priceFlashesEnabled, isFalse);
    expect(service.feedInterval, FeedInterval.fast);
    expect(service.priceFlashesEnabled, isFalse);
    service.onClose();
  });

  testWidgets('does not mutate active settings when persistence fails', (
    WidgetTester tester,
  ) async {
    final _MemoryMarketSettingsRepository repository =
        _MemoryMarketSettingsRepository(throwOnSave: true);
    final MarketDataService service = MarketDataService(repository);
    await service.initialize();

    await expectLater(
      service.setFeedInterval(FeedInterval.fast),
      throwsStateError,
    );
    await expectLater(service.setPriceFlashesEnabled(false), throwsStateError);

    expect(service.feedInterval, FeedInterval.normal);
    expect(service.priceFlashesEnabled, isTrue);
    service.onClose();
  });

  testWidgets('pauses and resumes the feed with application lifecycle', (
    WidgetTester tester,
  ) async {
    final MarketDataService service = MarketDataService(
      _MemoryMarketSettingsRepository(),
    );
    await service.initialize();

    expect(service.isRunning, isTrue);
    service.didChangeAppLifecycleState(AppLifecycleState.paused);
    expect(service.isRunning, isFalse);
    service.didChangeAppLifecycleState(AppLifecycleState.resumed);
    expect(service.isRunning, isTrue);
    service.onClose();
  });

  testWidgets('rejects unsupported stock symbols', (WidgetTester tester) async {
    final MarketDataService service = MarketDataService(
      _MemoryMarketSettingsRepository(),
    );
    await service.initialize();

    expect(() => service.quoteFor('UNKNOWN'), throwsArgumentError);
    service.onClose();
  });
}

class _MemoryMarketSettingsRepository implements MarketSettingsRepository {
  _MemoryMarketSettingsRepository({this.throwOnSave = false});

  FeedInterval feedInterval = FeedInterval.normal;
  bool priceFlashesEnabled = true;
  final bool throwOnSave;

  @override
  FeedInterval readFeedInterval() => feedInterval;

  @override
  bool readPriceFlashesEnabled() => priceFlashesEnabled;

  @override
  Future<void> saveFeedInterval(FeedInterval interval) async {
    if (throwOnSave) {
      throw StateError('Feed interval persistence failed.');
    }
    feedInterval = interval;
  }

  @override
  Future<void> savePriceFlashesEnabled(bool enabled) async {
    if (throwOnSave) {
      throw StateError('Price-flash persistence failed.');
    }
    priceFlashesEnabled = enabled;
  }
}

class _IncreasingRandom implements Random {
  @override
  bool nextBool() => true;

  @override
  double nextDouble() => 0.75;

  @override
  int nextInt(int max) => max - 1;
}
