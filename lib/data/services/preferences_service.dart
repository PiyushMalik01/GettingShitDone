import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';

/// Service for managing app preferences
class PreferencesService {
  static const String _themeKey = 'theme_mode';
  static const String _currencyKey = 'currency';
  static const String _dateFormatKey = 'date_format';

  final SharedPreferences _prefs;

  PreferencesService(this._prefs);

  /// Theme Mode Methods
  Future<void> saveThemeMode(ThemeMode mode) async {
    await _prefs.setString(_themeKey, mode.name);
  }

  ThemeMode getThemeMode() {
    final value = _prefs.getString(_themeKey);
    if (value == null) return ThemeMode.system;
    
    switch (value) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      case 'system':
        return ThemeMode.system;
      default:
        return ThemeMode.system;
    }
  }

  /// Currency Methods
  Future<void> saveCurrency(String currency) async {
    await _prefs.setString(_currencyKey, currency);
  }

  String getCurrency() {
    return _prefs.getString(_currencyKey) ?? 'USD';
  }

  /// Date Format Methods
  Future<void> saveDateFormat(String format) async {
    await _prefs.setString(_dateFormatKey, format);
  }

  String getDateFormat() {
    return _prefs.getString(_dateFormatKey) ?? 'MMM dd, yyyy';
  }
}
