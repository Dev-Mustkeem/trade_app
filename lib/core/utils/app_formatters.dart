import 'package:intl/intl.dart';

/// Formats persisted financial and temporal values for the Indian market UI.
abstract final class AppFormatters {
  static final NumberFormat _currency = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 2,
  );

  static final DateFormat _orderDateTime = DateFormat('dd MMM yyyy, HH:mm:ss');
  static final DateFormat _orderListDateTime = DateFormat('dd MMM, HH:mm');

  /// Formats [paise] as Indian rupees with two decimal places.
  ///
  /// Returns a signed value when [paise] is negative.
  static String currencyFromPaise(int paise) {
    return _currency.format(paise / 100);
  }

  /// Formats [value] as a signed percentage with two decimal places.
  static String signedPercentage(num value) {
    final String sign = value >= 0 ? '+' : '';
    return '$sign${value.toStringAsFixed(2)}%';
  }

  /// Formats [paise] as a signed rupee change with two decimal places.
  static String signedCurrencyFromPaise(int paise) {
    final String sign = paise >= 0 ? '+' : '';
    return '$sign${currencyFromPaise(paise)}';
  }

  /// Formats [paise] as a signed decimal change without a currency symbol.
  static String signedDecimalFromPaise(int paise) {
    final String sign = paise >= 0 ? '+' : '';
    return '$sign${(paise / 100).toStringAsFixed(2)}';
  }

  /// Formats [value] for order confirmation details.
  static String orderDateTime(DateTime value) {
    return _orderDateTime.format(value.toLocal());
  }

  /// Formats [value] for compact order-history rows.
  static String orderListDateTime(DateTime value) {
    return _orderListDateTime.format(value.toLocal());
  }
}
