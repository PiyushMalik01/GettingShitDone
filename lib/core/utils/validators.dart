/// Validator functions for form fields
class Validators {
  Validators._();

  /// Validate required field
  static String? required(String? value, {String? fieldName}) {
    if (value == null || value.trim().isEmpty) {
      return '${fieldName ?? 'This field'} is required';
    }
    return null;
  }

  /// Validate number field
  static String? number(String? value, {String? fieldName}) {
    if (value == null || value.isEmpty) return null;
    
    if (double.tryParse(value) == null) {
      return '${fieldName ?? 'Value'} must be a valid number';
    }
    return null;
  }

  /// Validate positive number
  static String? positiveNumber(String? value, {String? fieldName}) {
    final numberError = number(value, fieldName: fieldName);
    if (numberError != null) return numberError;
    
    if (value != null && value.isNotEmpty) {
      final numValue = double.parse(value);
      if (numValue <= 0) {
        return '${fieldName ?? 'Value'} must be greater than 0';
      }
    }
    return null;
  }

  /// Validate price field
  static String? price(String? value) {
    return positiveNumber(value, fieldName: 'Price');
  }

  /// Validate quantity field
  static String? quantity(String? value) {
    return positiveNumber(value, fieldName: 'Quantity');
  }

  /// Validate email
  static String? email(String? value) {
    if (value == null || value.isEmpty) return null;
    
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    
    if (!emailRegex.hasMatch(value)) {
      return 'Enter a valid email address';
    }
    return null;
  }

  /// Validate min length
  static String? minLength(String? value, int minLength, {String? fieldName}) {
    if (value == null || value.isEmpty) return null;
    
    if (value.length < minLength) {
      return '${fieldName ?? 'Value'} must be at least $minLength characters';
    }
    return null;
  }

  /// Validate max length
  static String? maxLength(String? value, int maxLength, {String? fieldName}) {
    if (value == null || value.isEmpty) return null;
    
    if (value.length > maxLength) {
      return '${fieldName ?? 'Value'} must not exceed $maxLength characters';
    }
    return null;
  }

  /// Validate range
  static String? range(
    String? value,
    double min,
    double max, {
    String? fieldName,
  }) {
    final numberError = number(value, fieldName: fieldName);
    if (numberError != null) return numberError;
    
    if (value != null && value.isNotEmpty) {
      final numValue = double.parse(value);
      if (numValue < min || numValue > max) {
        return '${fieldName ?? 'Value'} must be between $min and $max';
      }
    }
    return null;
  }

  /// Validate stop loss (must be less than entry for long, greater for short)
  static String? stopLoss(
    String? value,
    double entryPrice,
    bool isLong,
  ) {
    if (value == null || value.isEmpty) return null;
    
    final stopPrice = double.tryParse(value);
    if (stopPrice == null) return 'Invalid stop loss price';
    
    if (isLong && stopPrice >= entryPrice) {
      return 'Stop loss must be below entry price for long trades';
    }
    
    if (!isLong && stopPrice <= entryPrice) {
      return 'Stop loss must be above entry price for short trades';
    }
    
    return null;
  }

  /// Validate target (must be greater than entry for long, less for short)
  static String? target(
    String? value,
    double entryPrice,
    bool isLong,
  ) {
    if (value == null || value.isEmpty) return null;
    
    final targetPrice = double.tryParse(value);
    if (targetPrice == null) return 'Invalid target price';
    
    if (isLong && targetPrice <= entryPrice) {
      return 'Target must be above entry price for long trades';
    }
    
    if (!isLong && targetPrice >= entryPrice) {
      return 'Target must be below entry price for short trades';
    }
    
    return null;
  }

  /// Combine multiple validators
  static String? Function(String?) combine(
    List<String? Function(String?)> validators,
  ) {
    return (String? value) {
      for (final validator in validators) {
        final error = validator(value);
        if (error != null) return error;
      }
      return null;
    };
  }
}
