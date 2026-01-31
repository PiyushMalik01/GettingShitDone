import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/services/onboarding_service.dart';

/// Provider for OnboardingService (initialized in main.dart)
final onboardingServiceProvider = Provider<OnboardingService>((ref) {
  throw UnimplementedError(
    'onboardingServiceProvider must be overridden in main.dart',
  );
});

/// User trading preferences state
class UserTradingPreferences {
  final String? primaryMarket;
  final String? tradingFrequency;
  final String? experienceLevel;

  const UserTradingPreferences({
    this.primaryMarket,
    this.tradingFrequency,
    this.experienceLevel,
  });

  UserTradingPreferences copyWith({
    String? primaryMarket,
    String? tradingFrequency,
    String? experienceLevel,
  }) {
    return UserTradingPreferences(
      primaryMarket: primaryMarket ?? this.primaryMarket,
      tradingFrequency: tradingFrequency ?? this.tradingFrequency,
      experienceLevel: experienceLevel ?? this.experienceLevel,
    );
  }
}

/// Notifier for user trading preferences
class UserTradingPreferencesNotifier
    extends StateNotifier<UserTradingPreferences> {
  final OnboardingService _service;

  UserTradingPreferencesNotifier(this._service)
    : super(
        UserTradingPreferences(
          primaryMarket: _service.getPrimaryMarket(),
          tradingFrequency: _service.getTradingFrequency(),
          experienceLevel: _service.getExperienceLevel(),
        ),
      );

  Future<void> setPrimaryMarket(String market) async {
    await _service.setPrimaryMarket(market);
    state = state.copyWith(primaryMarket: market);
  }

  Future<void> setTradingFrequency(String frequency) async {
    await _service.setTradingFrequency(frequency);
    state = state.copyWith(tradingFrequency: frequency);
  }

  Future<void> setExperienceLevel(String level) async {
    await _service.setExperienceLevel(level);
    state = state.copyWith(experienceLevel: level);
  }

  void refresh() {
    state = UserTradingPreferences(
      primaryMarket: _service.getPrimaryMarket(),
      tradingFrequency: _service.getTradingFrequency(),
      experienceLevel: _service.getExperienceLevel(),
    );
  }
}

/// Provider for user trading preferences
final userTradingPreferencesProvider =
    StateNotifierProvider<
      UserTradingPreferencesNotifier,
      UserTradingPreferences
    >((ref) {
      final service = ref.watch(onboardingServiceProvider);
      return UserTradingPreferencesNotifier(service);
    });

/// Notifier for onboarding completion state
class OnboardingNotifier extends StateNotifier<bool> {
  final OnboardingService _service;

  OnboardingNotifier(this._service) : super(_service.hasCompletedOnboarding());

  /// Complete onboarding
  Future<void> completeOnboarding() async {
    await _service.completeOnboarding();
    state = true;
  }

  /// Save user preferences from onboarding
  Future<void> savePreferences({
    String? primaryMarket,
    String? tradingFrequency,
    String? experienceLevel,
  }) async {
    if (primaryMarket != null) {
      await _service.setPrimaryMarket(primaryMarket);
    }
    if (tradingFrequency != null) {
      await _service.setTradingFrequency(tradingFrequency);
    }
    if (experienceLevel != null) {
      await _service.setExperienceLevel(experienceLevel);
    }
  }

  /// Reset onboarding (for testing)
  Future<void> resetOnboarding() async {
    await _service.resetOnboarding();
    state = false;
  }
}

/// StateNotifier provider for onboarding state
final onboardingProvider = StateNotifierProvider<OnboardingNotifier, bool>((
  ref,
) {
  final service = ref.watch(onboardingServiceProvider);
  return OnboardingNotifier(service);
});
