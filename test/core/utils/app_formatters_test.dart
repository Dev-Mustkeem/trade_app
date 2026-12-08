import 'package:flutter_test/flutter_test.dart';
import 'package:trade_app/core/utils/app_formatters.dart';

void main() {
  group('AppFormatters', () {
    test('formats paise using Indian rupee grouping', () {
      expect(AppFormatters.currencyFromPaise(15000000), '₹1,50,000.00');
      expect(AppFormatters.currencyFromPaise(294560), '₹2,945.60');
    });

    test('formats signed financial changes', () {
      expect(AppFormatters.signedCurrencyFromPaise(3840), '+₹38.40');
      expect(AppFormatters.signedCurrencyFromPaise(-1975), '-₹19.75');
      expect(AppFormatters.signedPercentage(1.32), '+1.32%');
      expect(AppFormatters.signedPercentage(-0.48), '-0.48%');
    });

    test('formats order timestamps consistently', () {
      final DateTime value = DateTime(2026, 12, 8, 10, 8, 12);

      expect(AppFormatters.orderDateTime(value), '08 Dec 2026, 10:08:12');
      expect(AppFormatters.orderListDateTime(value), '08 Dec, 10:08');
    });
  });
}
