import 'currency_api_service.dart';

/// Currency exchange service
/// Uses live rates from CurrencyAPI with fallback support
class CurrencyService {
  // Supported currencies (USD, EUR, INR)
  static List<String> getAllCurrencies() {
    return CurrencyApiService.supportedCurrencies;
  }

  /// Convert amount from one currency to another
  static double convert({
    required double amount,
    required String from,
    required String to,
  }) {
    return CurrencyApiService.convert(amount: amount, from: from, to: to);
  }

  /// Get exchange rate between two currencies
  static double getRate(String from, String to) {
    return CurrencyApiService.getRate(from, to);
  }

  /// Format currency with symbol
  static String formatWithSymbol(double amount, String currency) {
    return CurrencyApiService.formatWithSymbol(amount, currency);
  }

  /// Get currency symbol
  static String getSymbol(String currency) {
    return CurrencyApiService.getSymbol(currency);
  }

  /// Check if service is using fallback rates (offline)
  static bool isOffline() {
    return CurrencyApiService.isUsingFallbackRates();
  }

  /// Refresh rates from API
  static Future<bool> refreshRates() {
    return CurrencyApiService.fetchLatestRates();
  }
}
