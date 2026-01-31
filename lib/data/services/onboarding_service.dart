import 'package:shared_preferences/shared_preferences.dart';

/// Service for managing onboarding state and user preferences
class OnboardingService {
  final SharedPreferences _prefs;

  static const String _hasCompletedOnboardingKey = 'has_completed_onboarding';
  static const String _primaryMarketKey = 'primary_market';
  static const String _tradingFrequencyKey = 'trading_frequency';
  static const String _experienceLevelKey = 'experience_level';

  OnboardingService(this._prefs);

  /// Check if user has completed onboarding
  bool hasCompletedOnboarding() {
    return _prefs.getBool(_hasCompletedOnboardingKey) ?? false;
  }

  /// Mark onboarding as completed
  Future<void> completeOnboarding() async {
    await _prefs.setBool(_hasCompletedOnboardingKey, true);
  }

  /// Save user's primary market preference
  Future<void> setPrimaryMarket(String market) async {
    await _prefs.setString(_primaryMarketKey, market);
  }

  /// Get user's primary market preference
  String? getPrimaryMarket() {
    return _prefs.getString(_primaryMarketKey);
  }

  /// Save user's trading frequency
  Future<void> setTradingFrequency(String frequency) async {
    await _prefs.setString(_tradingFrequencyKey, frequency);
  }

  /// Get user's trading frequency
  String? getTradingFrequency() {
    return _prefs.getString(_tradingFrequencyKey);
  }

  /// Save user's experience level
  Future<void> setExperienceLevel(String level) async {
    await _prefs.setString(_experienceLevelKey, level);
  }

  /// Get user's experience level
  String? getExperienceLevel() {
    return _prefs.getString(_experienceLevelKey);
  }

  /// Reset onboarding (for testing/debugging)
  Future<void> resetOnboarding() async {
    await _prefs.setBool(_hasCompletedOnboardingKey, false);
    await _prefs.remove(_primaryMarketKey);
    await _prefs.remove(_tradingFrequencyKey);
    await _prefs.remove(_experienceLevelKey);
  }
}
