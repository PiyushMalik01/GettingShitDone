/// Trading performance statistics
class TradeStatistics {
  // Overview
  final int totalTrades;
  final int winningTrades;
  final int losingTrades;
  final int breakevenTrades;
  
  // P&L
  final double totalPnL;
  final double averagePnL;
  final double largestWin;
  final double largestLoss;
  
  // Performance Metrics
  final double winRate;
  final double lossRate;
  final double profitFactor;
  final double averageWin;
  final double averageLoss;
  final double expectancy;
  final double averageRMultiple;
  
  // Risk Metrics
  final double maxDrawdown;
  final double maxDrawdownPercent;
  final int maxConsecutiveWins;
  final int maxConsecutiveLosses;
  final int currentStreak;
  final bool isCurrentStreakWinning;
  
  // Distribution
  final Map<String, int> tradesByStrategy;
  final Map<String, int> tradesByMarket;
  final Map<String, double> pnlByStrategy;
  final Map<String, double> pnlByMarket;
  
  // Time-based
  final double tradesPerDay;
  final Map<int, int> tradesByDayOfWeek;
  final Map<int, double> pnlByDayOfWeek;
  
  // Behavioral
  final double averageEmotionBefore;
  final double averageEmotionAfter;
  final double averageConfidence;
  final int tradesWithoutStopLoss;
  final int tradesWithoutTarget;

  const TradeStatistics({
    required this.totalTrades,
    required this.winningTrades,
    required this.losingTrades,
    required this.breakevenTrades,
    required this.totalPnL,
    required this.averagePnL,
    required this.largestWin,
    required this.largestLoss,
    required this.winRate,
    required this.lossRate,
    required this.profitFactor,
    required this.averageWin,
    required this.averageLoss,
    required this.expectancy,
    required this.averageRMultiple,
    required this.maxDrawdown,
    required this.maxDrawdownPercent,
    required this.maxConsecutiveWins,
    required this.maxConsecutiveLosses,
    required this.currentStreak,
    required this.isCurrentStreakWinning,
    required this.tradesByStrategy,
    required this.tradesByMarket,
    required this.pnlByStrategy,
    required this.pnlByMarket,
    required this.tradesPerDay,
    required this.tradesByDayOfWeek,
    required this.pnlByDayOfWeek,
    required this.averageEmotionBefore,
    required this.averageEmotionAfter,
    required this.averageConfidence,
    required this.tradesWithoutStopLoss,
    required this.tradesWithoutTarget,
  });

  /// Check if trading performance is profitable
  bool get isProfitable => totalPnL > 0;

  /// Check if win rate is good (>= 50%)
  bool get hasGoodWinRate => winRate >= 0.5;

  /// Check if profit factor is good (>= 1.5)
  bool get hasGoodProfitFactor => profitFactor >= 1.5;

  /// Check if expectancy is positive
  bool get hasPositiveExpectancy => expectancy > 0;

  /// Get overall performance grade
  String get performanceGrade {
    if (!isProfitable) return 'F';
    if (profitFactor >= 2.0 && winRate >= 0.6) return 'A';
    if (profitFactor >= 1.5 && winRate >= 0.5) return 'B';
    if (profitFactor >= 1.2 && winRate >= 0.4) return 'C';
    return 'D';
  }
}
