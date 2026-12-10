import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:trade_app/core/theme/app_theme.dart';
import 'package:trade_app/features/market/controllers/market_controller.dart';
import 'package:trade_app/features/market/models/feed_interval.dart';
import 'package:trade_app/features/market/repositories/market_settings_repository.dart';
import 'package:trade_app/features/market/services/market_data_service.dart';
import 'package:trade_app/features/market/views/market_view.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    Get.testMode = true;
  });

  tearDown(() {
    Get.reset();
  });

  testWidgets('renders reference content and opens the selected stock', (
    WidgetTester tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    final _MemoryMarketSettingsRepository repository =
        _MemoryMarketSettingsRepository();
    final MarketDataService service = MarketDataService(repository);
    await service.initialize();
    String? openedSymbol;
    Get.put<MarketController>(
      MarketController(service, (String symbol) => openedSymbol = symbol),
    );

    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(body: MarketView()),
      ),
    );

    expect(find.text('10 NSE stocks'), findsOneWidget);
    expect(find.text('7 Adv · 3 Dec'), findsOneWidget);
    expect(find.text('RELIANCE'), findsOneWidget);
    expect(find.text('₹2,945.60'), findsOneWidget);
    expect(find.text('+38.40 (+1.32%)'), findsOneWidget);

    await tester.tap(find.text('RELIANCE'));
    expect(openedSymbol, 'RELIANCE');
    service.onClose();
  });

  testWidgets('changes and persists the selected feed interval', (
    WidgetTester tester,
  ) async {
    final _MemoryMarketSettingsRepository repository =
        _MemoryMarketSettingsRepository();
    final MarketDataService service = MarketDataService(repository);
    await service.initialize();
    Get.put<MarketController>(MarketController(service, (_) {}));

    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(body: MarketView()),
      ),
    );
    await tester.tap(find.text('500ms'));
    await tester.pump();

    expect(service.feedInterval, FeedInterval.fast);
    expect(repository.feedInterval, FeedInterval.fast);
    service.onClose();
  });
}

class _MemoryMarketSettingsRepository implements MarketSettingsRepository {
  FeedInterval feedInterval = FeedInterval.normal;
  bool priceFlashesEnabled = true;

  @override
  FeedInterval readFeedInterval() => feedInterval;

  @override
  bool readPriceFlashesEnabled() => priceFlashesEnabled;

  @override
  Future<void> saveFeedInterval(FeedInterval interval) async {
    feedInterval = interval;
  }

  @override
  Future<void> savePriceFlashesEnabled(bool enabled) async {
    priceFlashesEnabled = enabled;
  }
}
