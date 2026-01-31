import 'package:wolf/core/constants/subscription_plans.dart';
import 'package:wolf/domain/entities/trade.dart';

/// Service to check and enforce free plan limitations
class FreePlanLimitService {
  /// Check if user can add more trades today (free plan only)
  static Future<bool> canAddTradeToday(List<Trade> allTrades, bool isPremium) async {
    if (isPremium) return true;
    
    final today = DateTime.now();
    final todayTrades = allTrades.where((trade) {
      return trade.tradeDate.year == today.year &&
             trade.tradeDate.month == today.month &&
             trade.tradeDate.day == today.day;
    }).length;
    
    return todayTrades < FreePlanLimits.maxTradesPerDay;
  }
  
  /// Get trades within free plan limit (last 14 days)
  static List<Trade> filterTradesForFreePlan(List<Trade> allTrades, bool isPremium) {
    if (isPremium) return allTrades;
    
    final cutoffDate = DateTime.now().subtract(Duration(days: FreePlanLimits.historyDays));
    return allTrades.where((trade) => trade.tradeDate.isAfter(cutoffDate)).toList();
  }
  
  /// Check if user has hit today's limit
  static int getTradesAddedToday(List<Trade> allTrades) {
    final today = DateTime.now();
    return allTrades.where((trade) {
      return trade.tradeDate.year == today.year &&
             trade.tradeDate.month == today.month &&
             trade.tradeDate.day == today.day;
    }).length;
  }
  
  /// Get remaining trades for today
  static int getRemainingTradesToday(List<Trade> allTrades, bool isPremium) {
    if (isPremium) return -1; // Unlimited
    
    final addedToday = getTradesAddedToday(allTrades);
    return (FreePlanLimits.maxTradesPerDay - addedToday).clamp(0, FreePlanLimits.maxTradesPerDay);
  }
  
  /// Check if feature is available
  static bool isFeatureAvailable(PremiumFeature feature, bool isPremium) {
    if (isPremium) return true;
    
    // All premium features require subscription
    return false;
  }
  
  /// Get upgrade message for specific context
  static String getUpgradeMessage(PaywallContext context) {
    switch (context) {
      case PaywallContext.dailyTradeLimit:
        return 'You\'ve reached your daily limit of ${FreePlanLimits.maxTradesPerDay} trades';
      case PaywallContext.historyLimit:
        return 'Access your complete trading history beyond ${FreePlanLimits.historyDays} days';
      case PaywallContext.advancedAnalytics:
        return 'Unlock advanced performance insights and charts';
      case PaywallContext.weeklyReview:
        return 'View your weekly trading performance reports';
      case PaywallContext.monthlyReview:
        return 'Access monthly performance summaries';
      case PaywallContext.dataExport:
        return 'Export your trades as CSV or PDF';
      case PaywallContext.emotionAnalysis:
        return 'Understand emotions behind your trades';
      case PaywallContext.backupRestore:
        return 'Secure your data with backup & restore';
      default:
        return 'Upgrade to unlock all premium features';
    }
  }
}

/// Extended paywall contexts for new features
enum PaywallContext {
  historyLimit('Access your complete trading history'),
  advancedAnalytics('Unlock advanced performance insights'),
  weeklyReview('View your weekly trading reviews'),
  monthlyReview('Access monthly performance reports'),
  reports('Get automated weekly & monthly reports'),
  dataExport('Export your trades as CSV or PDF'),
  emotionAnalysis('Understand emotions behind your trades'),
  dailyTradeLimit('Add unlimited trades per day'),
  backupRestore('Secure your data with backup & restore'),
  general('Upgrade to unlock all premium features');

  const PaywallContext(this.title);
  final String title;
}
