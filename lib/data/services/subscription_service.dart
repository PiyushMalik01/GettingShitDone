import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants/subscription_plans.dart';

/// Service for managing subscription state and feature access
class SubscriptionService {
  final SharedPreferences _prefs;

  static const String _subscriptionPlanKey = 'subscription_plan';
  static const String _subscriptionExpiryKey = 'subscription_expiry';

  SubscriptionService(this._prefs);

  /// Get current subscription plan
  SubscriptionPlan getCurrentPlan() {
    final planId = _prefs.getString(_subscriptionPlanKey) ?? 'free';

    // Check if subscription has expired
    if (planId != 'free' && planId != 'lifetime') {
      final expiry = getSubscriptionExpiry();
      if (expiry != null && DateTime.now().isAfter(expiry)) {
        // Subscription expired, revert to free
        _prefs.setString(_subscriptionPlanKey, 'free');
        return SubscriptionPlan.free;
      }
    }

    return SubscriptionPlan.values.firstWhere(
      (plan) => plan.id == planId,
      orElse: () => SubscriptionPlan.free,
    );
  }

  /// Check if user has any premium plan
  bool isPremium() {
    return getCurrentPlan().isPremium;
  }

  /// Check if specific feature is available
  bool hasFeatureAccess(PremiumFeature feature) {
    return isPremium();
  }

  /// Get subscription expiry date (null for free and lifetime)
  DateTime? getSubscriptionExpiry() {
    final expiryMillis = _prefs.getInt(_subscriptionExpiryKey);
    if (expiryMillis == null) return null;
    return DateTime.fromMillisecondsSinceEpoch(expiryMillis);
  }

  /// Set subscription plan (simulated for demo/testing)
  /// In production, this would be called after successful payment verification
  Future<void> setSubscription(SubscriptionPlan plan) async {
    await _prefs.setString(_subscriptionPlanKey, plan.id);

    // Set expiry date based on plan
    if (plan == SubscriptionPlan.monthly) {
      final expiry = DateTime.now().add(const Duration(days: 30));
      await _prefs.setInt(_subscriptionExpiryKey, expiry.millisecondsSinceEpoch);
    } else if (plan == SubscriptionPlan.yearly) {
      final expiry = DateTime.now().add(const Duration(days: 365));
      await _prefs.setInt(_subscriptionExpiryKey, expiry.millisecondsSinceEpoch);
    } else if (plan == SubscriptionPlan.lifetime) {
      // Lifetime has no expiry
      await _prefs.remove(_subscriptionExpiryKey);
    } else {
      // Free plan
      await _prefs.remove(_subscriptionExpiryKey);
    }
  }

  /// Cancel subscription (revert to free)
  Future<void> cancelSubscription() async {
    await _prefs.setString(_subscriptionPlanKey, 'free');
    await _prefs.remove(_subscriptionExpiryKey);
  }

  /// Check if trade date is within free plan limit (last 30 days)
  bool isTradeAccessibleOnFreePlan(DateTime tradeDate) {
    if (isPremium()) return true;

    final cutoffDate = DateTime.now().subtract(
      const Duration(days: FreePlanLimits.historyDays),
    );

    return tradeDate.isAfter(cutoffDate);
  }

  /// Get days remaining in subscription (null for free and lifetime)
  int? getDaysRemaining() {
    final expiry = getSubscriptionExpiry();
    if (expiry == null) return null;

    final remaining = expiry.difference(DateTime.now()).inDays;
    return remaining > 0 ? remaining : 0;
  }

  /// Format subscription status for display
  String getSubscriptionStatusText() {
    final plan = getCurrentPlan();

    if (plan == SubscriptionPlan.free) {
      return 'Free Plan';
    } else if (plan == SubscriptionPlan.lifetime) {
      return 'Lifetime Premium';
    } else {
      final daysRemaining = getDaysRemaining();
      if (daysRemaining == null) return plan.displayName;

      if (daysRemaining == 0) {
        return '${plan.displayName} (Expired)';
      } else if (daysRemaining <= 7) {
        return '${plan.displayName} ($daysRemaining days left)';
      } else {
        final expiry = getSubscriptionExpiry();
        if (expiry != null) {
          final expiryStr =
              '${expiry.day}/${expiry.month}/${expiry.year}';
          return '${plan.displayName} (until $expiryStr)';
        }
        return plan.displayName;
      }
    }
  }

  /// Get feature access summary for UI
  Map<String, bool> getFeatureAccessMap() {
    final premium = isPremium();
    return {
      'unlimited_history': premium,
      'advanced_analytics': premium,
      'emotion_analysis': premium,
      'weekly_reviews': premium,
      'monthly_reviews': premium,
      'data_export': premium,
      'advanced_filters': premium,
      'behavior_insights': premium,
    };
  }
}
