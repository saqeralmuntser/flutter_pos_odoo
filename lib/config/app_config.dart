class AppConfig {
  static const String appName = 'Odoo POS';
  static const String version = '1.0.0';
  static String odooUrl = 'http://localhost:8069';
  static String database = 'odoo18';
  static const String authEndpoint = '/web/session/authenticate';
  static const String jsonRpcEndpoint = '/jsonrpc';
  static const int syncIntervalMinutes = 5;
  static const int batchSize = 100;
  static const String currency = 'SAR';
  static const String currencySymbol = '\$';
  static const int decimalPlaces = 2;
  static const double taxRate = 0.1;
  static const int maxOfflineDays = 7;
  static const int maxOfflineOrders = 1000;
}
