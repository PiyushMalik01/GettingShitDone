import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

/// Live currency exchange rate service using CurrencyAPI
/// Supports USD, EUR, and INR with caching and offline fallback
class CurrencyApiService {
  // TODO: It is strongly recommended to load the API key from a secure source,
  // such as environment variables, rather than hardcoding it.
  // For example, using the flutter_dotenv package:
  // static const String _apiKey = String.fromEnvironment('CURRENCY_API_KEY', defaultValue: 'YOUR_API_KEY_HERE');
  static final String _apiKey = dotenv.env['CURRENCY_API_KEY'] ?? 'YOUR_API_KEY_HERE';
  static const String _baseUrl = 'https://api.currencyapi.com/v3/latest';
  
  // Cache keys
  static const String _ratesCacheKey = 'currency_rates_cache';
  static const String _lastFetchKey = 'currency_last_fetch';
  
  // Cache duration: 24 hours (to conserve API credits - 300/month limit)
  static const Duration _cacheDuration = Duration(hours: 24);
  
  // Supported currencies
  static const List<String> supportedCurrencies = ['USD', 'EUR', 'INR'];
  
  // In-memory cache for quick access
  static Map<String, double>? _cachedRates;
  static DateTime? _lastFetchTime;
  
  // Fallback rates (used when offline and no cache available)
  static const Map<String, double> _fallbackRates = {
    'USD': 1.0,
    'EUR': 0.92,
    'INR': 83.50,
  };

  /// Initialize the service - load cached rates
  static Future<void> init() async {
    await _loadCachedRates();
  }

  /// Fetch latest exchange rates from API
  /// Returns true if successful, false if using cached/fallback rates
  static Future<bool> fetchLatestRates() async {
    // Check if we have recent cached rates
    if (_cachedRates != null && _lastFetchTime != null) {
      final timeSinceLastFetch = DateTime.now().difference(_lastFetchTime!);
      if (timeSinceLastFetch < _cacheDuration) {
        return true; // Use cached rates
      }
    }

    try {
      final currencies = supportedCurrencies.join(',');
      final url = '$_baseUrl?apikey=$_apiKey&currencies=$currencies&base_currency=USD';
      
      final response = await http.get(
        Uri.parse(url),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        if (data['data'] != null) {
          final rates = <String, double>{'USD': 1.0};
          
          for (final currency in supportedCurrencies) {
            if (currency != 'USD' && data['data'][currency] != null) {
              rates[currency] = (data['data'][currency]['value'] as num).toDouble();
            }
          }
          
          _cachedRates = rates;
          _lastFetchTime = DateTime.now();
          
          // Save to persistent cache
          await _saveRatesToCache(rates);
          
          return true;
        }
      }
      
      return false;
    } catch (e) {
      // Network error - use cached or fallback rates
      print('Currency API error: $e');
      return false;
    }
  }

  /// Get current exchange rates
  /// Will use cached rates or fallback if not available
  static Map<String, double> getRates() {
    return _cachedRates ?? _fallbackRates;
  }

  /// Convert amount from one currency to another
  static double convert({
    required double amount,
    required String from,
    required String to,
  }) {
    if (from == to) return amount;
    
    final rates = getRates();
    final fromRate = rates[from] ?? 1.0;
    final toRate = rates[to] ?? 1.0;
    
    // Convert to USD first, then to target currency
    final usdAmount = amount / fromRate;
    return usdAmount * toRate;
  }

  /// Get exchange rate between two currencies
  static double getRate(String from, String to) {
    if (from == to) return 1.0;
    
    final rates = getRates();
    final fromRate = rates[from] ?? 1.0;
    final toRate = rates[to] ?? 1.0;
    
    return toRate / fromRate;
  }

  /// Get currency symbol
  static String getSymbol(String currency) {
    switch (currency) {
      case 'USD':
        return '\$';
      case 'EUR':
        return '€';
      case 'INR':
        return '₹';
      default:
        return currency;
    }
  }

  /// Format amount with currency symbol
  static String formatWithSymbol(double amount, String currency) {
    final symbol = getSymbol(currency);
    final absAmount = amount.abs();
    final sign = amount < 0 ? '-' : '';
    
    // Format based on currency
    if (currency == 'INR') {
      // Indian formatting (lakhs, crores)
      return '$sign$symbol${_formatIndian(absAmount)}';
    } else {
      return '$sign$symbol${_formatStandard(absAmount)}';
    }
  }

  static String _formatStandard(double amount) {
    if (amount >= 1000000) {
      return '${(amount / 1000000).toStringAsFixed(2)}M';
    } else if (amount >= 1000) {
      return '${(amount / 1000).toStringAsFixed(2)}K';
    } else {
      return amount.toStringAsFixed(2);
    }
  }

  static String _formatIndian(double amount) {
    if (amount >= 10000000) {
      return '${(amount / 10000000).toStringAsFixed(2)}Cr';
    } else if (amount >= 100000) {
      return '${(amount / 100000).toStringAsFixed(2)}L';
    } else if (amount >= 1000) {
      return '${(amount / 1000).toStringAsFixed(2)}K';
    } else {
      return amount.toStringAsFixed(2);
    }
  }

  /// Check if rates are stale and need refresh
  static bool needsRefresh() {
    if (_lastFetchTime == null) return true;
    return DateTime.now().difference(_lastFetchTime!) > _cacheDuration;
  }

  /// Get last fetch time
  static DateTime? getLastFetchTime() => _lastFetchTime;

  /// Check if using fallback rates (offline mode)
  static bool isUsingFallbackRates() {
    return _cachedRates == null;
  }

  // Private methods for caching

  static Future<void> _loadCachedRates() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      final ratesJson = prefs.getString(_ratesCacheKey);
      final lastFetchMs = prefs.getInt(_lastFetchKey);
      
      if (ratesJson != null && lastFetchMs != null) {
        final ratesMap = json.decode(ratesJson) as Map<String, dynamic>;
        _cachedRates = ratesMap.map((k, v) => MapEntry(k, (v as num).toDouble()));
        _lastFetchTime = DateTime.fromMillisecondsSinceEpoch(lastFetchMs);
      }
    } catch (e) {
      print('Error loading cached rates: $e');
    }
  }

  static Future<void> _saveRatesToCache(Map<String, double> rates) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      await prefs.setString(_ratesCacheKey, json.encode(rates));
      await prefs.setInt(_lastFetchKey, DateTime.now().millisecondsSinceEpoch);
    } catch (e) {
      print('Error saving rates to cache: $e');
    }
  }

  /// Clear cached rates (for testing)
  static Future<void> clearCache() async {
    _cachedRates = null;
    _lastFetchTime = null;
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_ratesCacheKey);
    await prefs.remove(_lastFetchKey);
  }
}
