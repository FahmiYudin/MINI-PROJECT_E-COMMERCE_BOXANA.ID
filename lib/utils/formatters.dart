import 'package:intl/intl.dart';

// ============================================================
// FORMATTERS
// Utility functions for formatting currency, dates, etc.
// ============================================================

class Formatters {
  Formatters._();

  static final NumberFormat _currency = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp',
    decimalDigits: 0,
  );

  /// Format a number as Indonesian Rupiah
  static String currency(num amount) => _currency.format(amount);

  /// Format a number as compact (e.g. 1.2K, 3M)
  static String compact(num amount) {
    if (amount >= 1000000) return '${(amount / 1000000).toStringAsFixed(1)}M';
    if (amount >= 1000) return '${(amount / 1000).toStringAsFixed(1)}K';
    return amount.toString();
  }

  /// Format a DateTime to a readable Indonesian date string
  static String date(DateTime date) {
    return DateFormat('dd MMM yyyy', 'id_ID').format(date);
  }

  /// Format a DateTime to show time as well
  static String dateTime(DateTime date) {
    return DateFormat('dd MMM yyyy, HH:mm', 'id_ID').format(date);
  }

  /// Format a discount percentage
  static String discount(int percent) => '$percent%';

  /// Calculate the discounted price
  static double discountedPrice(double price, int discountPercent) {
    return price - (price * discountPercent / 100);
  }

  /// Format rating with one decimal
  static String rating(double rating) => rating.toStringAsFixed(1);
}
