/// Subscription plan types for TradingTracker
enum SubscriptionPlan {
  free('free', 'Free Plan'),
  monthly('monthly', 'Monthly Premium'),
  yearly('yearly', 'Yearly Premium'),
  lifetime('lifetime', 'Lifetime Premium');

  const SubscriptionPlan(this.id, this.displayName);

  final String id;
  final String displayName;

  bool get isPremium => this != SubscriptionPlan.free;
}

/// Features available in different subscription plans
enum PremiumFeature {
  // Free plan limitations
  unlimitedHistory,
  advancedAnalytics,
  emotionAnalysis,
  sessionStats,
  weeklyReviews,
  monthlyReviews,
  advancedFilters,
  dataExport,
  behaviorInsights,
  disciplineTracking,
  mistakeAnalysis,
  priorityFeatures,
}

/// Subscription pricing information
class SubscriptionPricing {
  final SubscriptionPlan plan;
  final int inr;
  final double usd;
  final String period;
  final String? savings;
  final bool recommended;

  const SubscriptionPricing({
    required this.plan,
    required this.inr,
    required this.usd,
    required this.period,
    this.savings,
    this.recommended = false,
  });

  String get inrDisplay => '₹$inr';
  String get usdDisplay => '\$$usd';
  String get periodDisplay => period.isEmpty ? '' : '/$period';

  static const monthly = SubscriptionPricing(
    plan: SubscriptionPlan.monthly,
    inr: 129,
    usd: 1.99,
    period: 'month',
  );

  static const yearly = SubscriptionPricing(
    plan: SubscriptionPlan.yearly,
    inr: 999,
    usd: 14.99,
    period: 'year',
    savings: 'Save ₹549/year',
    recommended: true,
  );

  static const lifetime = SubscriptionPricing(
    plan: SubscriptionPlan.lifetime,
    inr: 2499,
    usd: 34.99,
    period: '',
    savings: 'One-time payment',
  );

  static List<SubscriptionPricing> get all => [monthly, yearly, lifetime];
}

/// Free plan limitations
class FreePlanLimits {
  // Trade limits
  static const int maxTradesPerDay = 3;
  static const int historyDays = 14;
  
  // Feature descriptions
  static const String historyMessage = 'Free plan shows last 14 days of trades';
  static const String dailyLimitMessage = 'Free plan: 3 trades per day';
  
  static const List<String> allowedFeatures = [
    'Add up to 3 trades per day',
    'View last 14 days of history',
    'Basic stats (Total, Win Rate, P&L)',
    'Simple trade list view',
  ];
  
  static const List<String> premiumOnlyFeatures = [
    'Unlimited trades per day',
    'Unlimited trade history',
    'Advanced analytics & charts',
    'Weekly & monthly reports',
    'CSV & PDF export',
    'Behavioral insights',
    'Emotion analysis',
    'Backup & restore',
  ];
}

/// Premium plan benefits (for paywall screen)
class PremiumBenefits {
  static const List<String> benefits = [
    'Unlimited trades per day',
    'Unlimited trade history',
    'Advanced analytics dashboard',
    'Weekly & monthly performance reports',
    'CSV & PDF export',
    'Behavioral & psychological insights',
    'Emotion tracking & analysis',
    'Backup & restore',
    'Priority access to new features',
  ];

  static const String headline = 'Unlock Your Full Trading Potential';
  static const String subheadline =
      'Professional analytics, unlimited history, and insights to improve your trading';

  static const String primaryCTA = 'Upgrade to Premium';
  static const String secondaryCTA = 'Continue with Free Plan';

  static const String reassurance =
      'Cancel anytime • No ads • Secure payments';
}
