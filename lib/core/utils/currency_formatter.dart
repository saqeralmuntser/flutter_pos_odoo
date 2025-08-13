import '../../config/app_config.dart';
import 'package:intl/intl.dart';

class CurrencyFormatter {
  static String format(double value) {
    final formatter = NumberFormat.currency(
      symbol: AppConfig.currencySymbol, decimalDigits: AppConfig.decimalPlaces);
    return formatter.format(value);
  }
}
