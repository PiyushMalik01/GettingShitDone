import 'package:intl/intl.dart';
import 'package:wolf/data/services/currency_service.dart';

/// Date formatting utilities
class DateFormatters {
  DateFormatters._();

  static final DateFormat _dateFormat = DateFormat('MMM dd, yyyy');
  static final DateFormat _dateTimeFormat = DateFormat('MMM dd, yyyy HH:mm');
  static final DateFormat _timeFormat = DateFormat('HH:mm');
  static final DateFormat _monthYearFormat = DateFormat('MMMM yyyy');
  static final DateFormat _shortDateFormat = DateFormat('MM/dd/yy');

  static String formatDate(DateTime date) => _dateFormat.format(date);
  
  static String formatDateTime(DateTime dateTime) => _dateTimeFormat.format(dateTime);
  
  static String formatTime(DateTime time) => _timeFormat.format(time);
  
  static String formatMonthYear(DateTime date) => _monthYearFormat.format(date);
  
  static String formatShortDate(DateTime date) => _shortDateFormat.format(date);
  
  static String formatRelative(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);
    
    if (difference.inDays == 0) {
      if (difference.inHours == 0) {
        if (difference.inMinutes == 0) {
          return 'Just now';
        }
        return '${difference.inMinutes}m ago';
      }
      return '${difference.inHours}h ago';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else if (difference.inDays < 30) {
      return '${(difference.inDays / 7).floor()}w ago';
    } else if (difference.inDays < 365) {
      return '${(difference.inDays / 30).floor()}mo ago';
    } else {
      return '${(difference.inDays / 365).floor()}y ago';
    }
  }
}

/// Number formatting utilities
class NumberFormatters {
  NumberFormatters._();

  static final NumberFormat _compactFormat = NumberFormat.compact();

  /// Format as currency (e.g., $1,234.56)
  /// Use preferredCurrency parameter to format in user's preferred currency
  static String formatCurrency(
    double value, {
    String? symbol,
    String? preferredCurrency,
    String? originalCurrency,
  }) {
    // Convert if different currencies
    double displayValue = value;
    if (preferredCurrency != null && originalCurrency != null && preferredCurrency != originalCurrency) {
      displayValue = CurrencyService.convert(
        amount: value,
        from: originalCurrency,
        to: preferredCurrency,
      );
    }

    // Get symbol
    final displaySymbol = symbol ?? (preferredCurrency != null ? _getCurrencySymbol(preferredCurrency) : '\$');
    
    final format = NumberFormat.currency(symbol: displaySymbol, decimalDigits: 2);
    return format.format(displayValue);
  }

  static String _getCurrencySymbol(String currency) {
    switch (currency) {
      case 'USD':
        return '\$';
      case 'EUR':
        return '€';
      case 'GBP':
        return '£';
      case 'JPY':
      case 'CNY':
        return '¥';
      case 'INR':
        return '₹';
      case 'AUD':
        return 'A\$';
      case 'CAD':
        return 'C\$';
      case 'CHF':
        return 'CHF ';
      case 'HKD':
        return 'HK\$';
      default:
        return currency + ' ';
    }
  }
    /// Format price (e.g., $1,234.56)
  static String formatPrice(double value, {String symbol = '\$'}) {
    return formatCurrency(value, symbol: symbol);
  }
    /// Format as percentage (e.g., 12.34%)
  static String formatPercent(double value, {int decimals = 2}) {
    return '${value.toStringAsFixed(decimals)}%';
  }
  
  /// Format as decimal (e.g., 1,234.56)
  static String formatDecimal(double value, {int decimals = 2}) {
    return value.toStringAsFixed(decimals);
  }
  
  /// Format R-multiple (e.g., 2.5R)
  static String formatRMultiple(double value) {
    final sign = value >= 0 ? '+' : '';
    return '$sign${value.toStringAsFixed(2)}R';
  }
  
  /// Format with color indicator (profit/loss)
  static String formatPnL(double value, {String? symbol, String? preferredCurrency}) {
    final sign = value >= 0 ? '+' : '';
    return '$sign${formatCurrency(value.abs(), symbol: symbol, preferredCurrency: preferredCurrency)}';
  }
  
  /// Format compact (e.g., 1.2K, 1.5M)
  static String formatCompact(double value) {
    return _compactFormat.format(value);
  }
  
  /// Format win rate (e.g., 65.5%)
  static String formatWinRate(double winRate) {
    return '${(winRate * 100).toStringAsFixed(1)}%';
  }
  
  /// Format profit factor (e.g., 2.5x)
  static String formatProfitFactor(double profitFactor) {
    return '${profitFactor.toStringAsFixed(2)}x';
  }
}
