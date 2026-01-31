/// App-wide constants and configuration values
class AppConstants {
  AppConstants._();

  // App Info
  static const String appName = 'Trade Tracker';
  static const String appVersion = '1.0.0';

  // Database
  static const String dbName = 'trade_tracker.db';
  static const int dbVersion = 1;

  // Risk Management Defaults
  static const double defaultMaxRiskPerTrade = 0.02; // 2%
  static const double defaultMaxDailyRisk = 0.06; // 6%
  
  // UI
  static const double defaultPadding = 16.0;
  static const double defaultBorderRadius = 12.0;
  static const double cardElevation = 2.0;
  
  // Chart Configuration
  static const int maxChartDataPoints = 100;
  static const int equityCurveInterval = 5;
  
  // Sync Configuration
  static const int syncBatchSize = 50;
  static const Duration syncInterval = Duration(hours: 1);
  
  // Cache Duration
  static const Duration statisticsCacheDuration = Duration(minutes: 5);
  
  // Date Formats
  static const String dateFormat = 'MMM dd, yyyy';
  static const String dateTimeFormat = 'MMM dd, yyyy HH:mm';
  static const String timeFormat = 'HH:mm';
  
  // Number Formats
  static const int priceDecimals = 2;
  static const int percentageDecimals = 2;
  static const int rMultipleDecimals = 2;
}
