import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/subscription_plans.dart';
import '../../data/services/subscription_service.dart';

/// Provider for SubscriptionService (needs to be initialized in main.dart)
final subscriptionServiceProvider = Provider<SubscriptionService>((ref) {
  throw UnimplementedError('subscriptionServiceProvider must be overridden in main.dart');
});

/// Provider for current subscription plan
final subscriptionPlanProvider =
    StateNotifierProvider<SubscriptionNotifier, SubscriptionPlan>((ref) {
  final service = ref.watch(subscriptionServiceProvider);
  return SubscriptionNotifier(service);
});

/// Notifier for subscription state
class SubscriptionNotifier extends StateNotifier<SubscriptionPlan> {
  final SubscriptionService _service;

  SubscriptionNotifier(this._service) : super(_service.getCurrentPlan());

  /// Upgrade to premium plan
  Future<void> upgradeToPlan(SubscriptionPlan plan) async {
    if (plan.isPremium) {
      await _service.setSubscription(plan);
      state = plan;
    }
  }

  /// Cancel subscription and revert to free
  Future<void> cancelSubscription() async {
    await _service.cancelSubscription();
    state = SubscriptionPlan.free;
  }

  /// Refresh subscription status (checks expiry)
  void refresh() {
    state = _service.getCurrentPlan();
  }

  /// Check if user is premium
  bool get isPremium => state.isPremium;

  /// Check feature access
  bool hasFeatureAccess(PremiumFeature feature) {
    return _service.hasFeatureAccess(feature);
  }
}

/// Provider to check if user has premium access
final isPremiumProvider = Provider<bool>((ref) {
  final plan = ref.watch(subscriptionPlanProvider);
  return plan.isPremium;
});

/// Provider for subscription status text
final subscriptionStatusProvider = Provider<String>((ref) {
  final service = ref.watch(subscriptionServiceProvider);
  return service.getSubscriptionStatusText();
});
