import 'package:intl/intl.dart';
import 'package:wolf/domain/entities/trade.dart';
import 'package:wolf/core/utils/formatters.dart';

/// Model for weekly/monthly trading reports
class TradingReport {
  final String period; // e.g., "Week 3, January 2026"
  final DateTime startDate;
  final DateTime endDate;
  final int totalTrades;
  final int winners;
  final int losers;
  final int breakeven;
  final double netPnL;
  final double winRate;
  final String bestDay;
  final double bestDayPnL;
  final String worstDay;
  final double worstDayPnL;
  final List<String> insights;
  final Map<String, int> tradesByDay;
  final double averageWin;
  final double averageLoss;
  final double profitFactor;
  
  const TradingReport({
    required this.period,
    required this.startDate,
    required this.endDate,
    required this.totalTrades,
    required this.winners,
    required this.losers,
    required this.breakeven,
    required this.netPnL,
    required this.winRate,
    required this.bestDay,
    required this.bestDayPnL,
    required this.worstDay,
    required this.worstDayPnL,
    required this.insights,
    required this.tradesByDay,
    required this.averageWin,
    required this.averageLoss,
    required this.profitFactor,
  });
}

/// Service for generating trading performance reports
class ReportsService {
  /// Generate weekly report
  static TradingReport generateWeeklyReport(List<Trade> allTrades, DateTime weekStart) {
    final weekEnd = weekStart.add(const Duration(days: 7));
    
    // Filter trades for this week
    final weekTrades = allTrades.where((trade) {
      return trade.tradeDate.isAfter(weekStart) && 
             trade.tradeDate.isBefore(weekEnd);
    }).toList();
    
    return _generateReport(
      trades: weekTrades,
      period: 'Week ${_getWeekNumber(weekStart)}, ${DateFormat('MMMM yyyy').format(weekStart)}',
      startDate: weekStart,
      endDate: weekEnd,
    );
  }
  
  /// Generate monthly report
  static TradingReport generateMonthlyReport(List<Trade> allTrades, int year, int month) {
    final monthStart = DateTime(year, month, 1);
    final monthEnd = DateTime(year, month + 1, 0);
    
    // Filter trades for this month
    final monthTrades = allTrades.where((trade) {
      return trade.tradeDate.year == year && trade.tradeDate.month == month;
    }).toList();
    
    return _generateReport(
      trades: monthTrades,
      period: DateFormat('MMMM yyyy').format(monthStart),
      startDate: monthStart,
      endDate: monthEnd,
    );
  }
  
  /// Generate current week report
  static TradingReport generateCurrentWeekReport(List<Trade> allTrades) {
    final now = DateTime.now();
    final weekStart = now.subtract(Duration(days: now.weekday - 1));
    return generateWeeklyReport(allTrades, weekStart);
  }
  
  /// Generate current month report
  static TradingReport generateCurrentMonthReport(List<Trade> allTrades) {
    final now = DateTime.now();
    return generateMonthlyReport(allTrades, now.year, now.month);
  }
  
  /// Core report generation logic
  static TradingReport _generateReport({
    required List<Trade> trades,
    required String period,
    required DateTime startDate,
    required DateTime endDate,
  }) {
    final closedTrades = trades.where((t) => !t.isOpen).toList();
    
    // Basic stats
    final totalTrades = trades.length;
    final winners = closedTrades.where((t) => t.isWinner).length;
    final losers = closedTrades.where((t) => t.isLoser).length;
    final breakeven = closedTrades.where((t) => t.isBreakeven).length;
    
    // P&L
    final netPnL = closedTrades.fold<double>(
      0.0,
      (sum, trade) => sum + (trade.pnl ?? 0.0),
    );
    
    final winRate = closedTrades.isEmpty ? 0.0 : (winners / closedTrades.length) * 100;
    
    // Best and worst days
    final tradesByDay = <String, List<Trade>>{};
    for (var trade in closedTrades) {
      final dayKey = DateFormat('yyyy-MM-dd').format(trade.tradeDate);
      tradesByDay.putIfAbsent(dayKey, () => []).add(trade);
    }
    
    String bestDay = '-';
    double bestDayPnL = 0.0;
    String worstDay = '-';
    double worstDayPnL = 0.0;
    
    tradesByDay.forEach((day, dayTrades) {
      final dayPnL = dayTrades.fold<double>(
        0.0,
        (sum, trade) => sum + (trade.pnl ?? 0.0),
      );
      
      if (dayPnL > bestDayPnL) {
        bestDay = DateFormat('EEE, MMM d').format(DateTime.parse(day));
        bestDayPnL = dayPnL;
      }
      
      if (dayPnL < worstDayPnL) {
        worstDay = DateFormat('EEE, MMM d').format(DateTime.parse(day));
        worstDayPnL = dayPnL;
      }
    });
    
    // Average win/loss
    final winningTrades = closedTrades.where((t) => t.isWinner).toList();
    final losingTrades = closedTrades.where((t) => t.isLoser).toList();
    
    final averageWin = winningTrades.isEmpty
        ? 0.0
        : winningTrades.fold<double>(0.0, (sum, t) => sum + (t.pnl ?? 0.0)) / winningTrades.length;
    
    final averageLoss = losingTrades.isEmpty
        ? 0.0
        : losingTrades.fold<double>(0.0, (sum, t) => sum + (t.pnl ?? 0.0)) / losingTrades.length;
    
    // Profit factor
    final totalWins = winningTrades.fold<double>(0.0, (sum, t) => sum + (t.pnl ?? 0.0));
    final totalLosses = losingTrades.fold<double>(0.0, (sum, t) => sum + (t.pnl ?? 0.0).abs());
    final profitFactor = totalLosses == 0 ? 0.0 : totalWins / totalLosses;
    
    // Trades by day count
    final tradesByDayCount = <String, int>{};
    tradesByDay.forEach((day, dayTrades) {
      tradesByDayCount[day] = dayTrades.length;
    });
    
    // Generate insights
    final insights = _generateInsights(
      trades: trades,
      closedTrades: closedTrades,
      winners: winners,
      losers: losers,
      netPnL: netPnL,
      winRate: winRate,
      averageWin: averageWin,
      averageLoss: averageLoss,
      profitFactor: profitFactor,
    );
    
    return TradingReport(
      period: period,
      startDate: startDate,
      endDate: endDate,
      totalTrades: totalTrades,
      winners: winners,
      losers: losers,
      breakeven: breakeven,
      netPnL: netPnL,
      winRate: winRate,
      bestDay: bestDay,
      bestDayPnL: bestDayPnL,
      worstDay: worstDay,
      worstDayPnL: worstDayPnL,
      insights: insights,
      tradesByDay: tradesByDayCount,
      averageWin: averageWin,
      averageLoss: averageLoss,
      profitFactor: profitFactor,
    );
  }
  
  /// Generate behavioral insights
  static List<String> _generateInsights({
    required List<Trade> trades,
    required List<Trade> closedTrades,
    required int winners,
    required int losers,
    required double netPnL,
    required double winRate,
    required double averageWin,
    required double averageLoss,
    required double profitFactor,
  }) {
    final insights = <String>[];
    
    if (closedTrades.isEmpty) {
      insights.add('No closed trades yet. Keep executing your strategy.');
      return insights;
    }
    
    // Performance insight
    if (netPnL > 0) {
      insights.add('Period ended profitable at ${NumberFormatters.formatCurrency(netPnL)}.');
    } else if (netPnL < 0) {
      insights.add('Period ended with a loss of ${NumberFormatters.formatCurrency(netPnL.abs())}. Review your setup quality.');
    } else {
      insights.add('Period ended breakeven. Focus on high-probability setups.');
    }
    
    // Win rate insight
    if (winRate >= 60) {
      insights.add('Strong win rate of ${winRate.toStringAsFixed(1)}%. Maintain your discipline.');
    } else if (winRate >= 45) {
      insights.add('Win rate at ${winRate.toStringAsFixed(1)}%. Verify your edge is intact.');
    } else {
      insights.add('Win rate below 45%. Consider reviewing your strategy and execution.');
    }
    
    // Risk-reward insight
    if (averageWin.abs() > averageLoss.abs() * 1.5) {
      insights.add('Your average win exceeds average loss. Good risk management.');
    } else if (averageWin.abs() < averageLoss.abs()) {
      insights.add('Average losses exceed average wins. Focus on letting winners run.');
    }
    
    // Profit factor insight
    if (profitFactor > 2.0) {
      insights.add('Excellent profit factor above 2.0. Strategy is working well.');
    } else if (profitFactor < 1.0) {
      insights.add('Profit factor below 1.0 indicates losses outweigh gains. Review entries and exits.');
    }
    
    // Trading frequency insight
    if (trades.length > 20) {
      insights.add('High trading frequency. Ensure you are not overtrading.');
    } else if (trades.length < 5) {
      insights.add('Low trading activity. Consider if you are missing valid setups.');
    }
    
    // Emotion tracking insight
    final tradesWithEmotions = closedTrades.where((t) => 
      t.emotionBefore != null && t.emotionAfter != null
    ).toList();
    
    if (tradesWithEmotions.length >= 5) {
      final avgBefore = tradesWithEmotions.fold<double>(
        0.0,
        (sum, t) => sum + (t.emotionBefore ?? 0),
      ) / tradesWithEmotions.length;
      
      if (avgBefore < 3) {
        insights.add('Pre-trade emotions indicate stress. Consider reducing position sizes.');
      } else if (avgBefore > 4) {
        insights.add('Pre-trade confidence is high. Ensure you are not becoming overconfident.');
      }
    }
    
    return insights;
  }
  
  /// Get week number of the year
  static int _getWeekNumber(DateTime date) {
    final dayOfYear = int.parse(DateFormat('D').format(date));
    return ((dayOfYear - date.weekday + 10) / 7).floor();
  }
}
