import 'package:intl/intl.dart';

class Formatters {
  // Format numbers with thousand separators
  static String formatNumber(double number, {String currency = 'UZS'}) {
    final formatter = NumberFormat('#,##0.##', 'uz_UZ');

    if (currency == 'USD') {
      return '\$${formatter.format(number)}';
    } else {
      return '${formatter.format(number)} so\'m';
    }
  }

  // Format numbers for display in lists
  static String formatCompactNumber(double number, {String currency = 'UZS'}) {
    if (currency == 'USD') {
      return '\$${NumberFormat.compact().format(number)}';
    } else {
      return '${NumberFormat.compact().format(number)} so\'m';
    }
  }
}