import 'package:wolf/domain/entities/trade.dart';

/// Analytics service for calculating trading metrics and insights
class AnalyticsService {
  /// Calculate win rate
  static double calculateWinRate(List<Trade> trades) {
    if (trades.isEmpty) return 0.0;
    final winners = trades.where((t) => (t.pnl ?? 0) > 0).length;
    return winners / trades.length * 100;
  }

  /// Calculate profit factor (gross profit / gross loss)
  static double calculateProfitFactor(List<Trade> trades) {
    final grossProfit = trades
        .where((t) => (t.pnl ?? 0) > 0)
        .fold<double>(0, (sum, t) => sum + (t.pnl ?? 0));
    final grossLoss = trades
        .where((t) => (t.pnl ?? 0) < 0)
        .fold<double>(0, (sum, t) => sum + (t.pnl ?? 0).abs());
    
    if (grossLoss == 0) return grossProfit > 0 ? double.infinity : 0;
    return grossProfit / grossLoss;
  }

  /// Calculate average R-multiple
  static double calculateAverageR(List<Trade> trades) {
    final withR = trades.where((t) => t.rMultiple != null);
    if (withR.isEmpty) return 0.0;
    return withR.fold<double>(0, (sum, t) => sum + t.rMultiple!) / withR.length;
  }

  /// Calculate average win and loss
  static Map<String, double> calculateAvgWinLoss(List<Trade> trades) {
    final winners = trades.where((t) => (t.pnl ?? 0) > 0).toList();
    final losers = trades.where((t) => (t.pnl ?? 0) < 0).toList();
    
    final avgWin = winners.isEmpty
        ? 0.0
        : winners.fold<double>(0, (sum, t) => sum + (t.pnl ?? 0)) / winners.length;
    final avgLoss = losers.isEmpty
        ? 0.0
        : losers.fold<double>(0, (sum, t) => sum + (t.pnl ?? 0)) / losers.length;
    
    return {'avgWin': avgWin, 'avgLoss': avgLoss};
  }

  /// Calculate emotion-to-outcome correlation
  static Map<String, dynamic> analyzeEmotionPerformance(List<Trade> trades) {
    final emotionStats = <int, Map<String, dynamic>>{};
    
    for (var trade in trades.where((t) => t.emotionBefore != null)) {
      final emotion = trade.emotionBefore!;
      if (!emotionStats.containsKey(emotion)) {
        emotionStats[emotion] = {
          'total': 0,
          'wins': 0,
          'losses': 0,
          'totalPnL': 0.0,
          'trades': <Trade>[],
        };
      }
      
      emotionStats[emotion]!['total']++;
      emotionStats[emotion]!['totalPnL'] += (trade.pnl ?? 0);
      emotionStats[emotion]!['trades'].add(trade);
      
      if ((trade.pnl ?? 0) > 0) {
        emotionStats[emotion]!['wins']++;
      } else if ((trade.pnl ?? 0) < 0) {
        emotionStats[emotion]!['losses']++;
      }
    }
    
    // Calculate win rates
    final results = emotionStats.map((emotion, stats) {
      final winRate = stats['total'] > 0
          ? (stats['wins'] / stats['total'] * 100)
          : 0.0;
      return MapEntry(emotion, {
        ...stats,
        'winRate': winRate,
      });
    });
    
    // Find best and worst emotions
    if (results.isEmpty) {
      return {
        'emotions': results,
        'bestEmotion': null,
        'worstEmotion': null,
      };
    }
    
    final sorted = results.entries.toList()
      ..sort((a, b) => (b.value['winRate'] as double)
          .compareTo(a.value['winRate'] as double));
    
    return {
      'emotions': results,
      'bestEmotion': sorted.first.key,
      'worstEmotion': sorted.last.key,
    };
  }

  /// Analyze trading times (hour of day)
  static Map<int, Map<String, dynamic>> analyzeTimeOfDay(List<Trade> trades) {
    final hourStats = <int, Map<String, dynamic>>{};
    
    for (var trade in trades) {
      final hour = trade.tradeDate.hour;
      if (!hourStats.containsKey(hour)) {
        hourStats[hour] = {
          'total': 0,
          'wins': 0,
          'totalPnL': 0.0,
        };
      }
      
      hourStats[hour]!['total']++;
      hourStats[hour]!['totalPnL'] += (trade.pnl ?? 0);
      
      if ((trade.pnl ?? 0) > 0) {
        hourStats[hour]!['wins']++;
      }
    }
    
    // Calculate win rates
    return hourStats.map((hour, stats) {
      final winRate = stats['total'] > 0
          ? (stats['wins'] / stats['total'] * 100)
          : 0.0;
      return MapEntry(hour, {
        ...stats,
        'winRate': winRate,
      });
    });
  }

  /// Analyze trading days (day of week)
  static Map<int, Map<String, dynamic>> analyzeDayOfWeek(List<Trade> trades) {
    final dayStats = <int, Map<String, dynamic>>{};
    
    for (var trade in trades) {
      final day = trade.tradeDate.weekday;
      if (!dayStats.containsKey(day)) {
        dayStats[day] = {
          'total': 0,
          'wins': 0,
          'totalPnL': 0.0,
        };
      }
      
      dayStats[day]!['total']++;
      dayStats[day]!['totalPnL'] += (trade.pnl ?? 0);
      
      if ((trade.pnl ?? 0) > 0) {
        dayStats[day]!['wins']++;
      }
    }
    
    // Calculate win rates
    return dayStats.map((day, stats) {
      final winRate = stats['total'] > 0
          ? (stats['wins'] / stats['total'] * 100)
          : 0.0;
      return MapEntry(day, {
        ...stats,
        'winRate': winRate,
      });
    });
  }

  /// Analyze mistake costs
  static Map<String, dynamic> analyzeMistakes(List<Trade> trades) {
    final mistakeTrades = trades.where((t) => 
        t.mistakes != null && t.mistakes!.isNotEmpty).toList();
    
    if (mistakeTrades.isEmpty) {
      return {
        'totalCost': 0.0,
        'mistakeBreakdown': <String, dynamic>{},
        'mostExpensive': null,
      };
    }
    
    final mistakeStats = <String, Map<String, dynamic>>{};
    double totalMistakeCost = 0.0;
    
    for (var trade in mistakeTrades) {
      final mistakes = trade.mistakes!.split(',').map((m) => m.trim()).toList();
      final tradeCost = (trade.pnl ?? 0) < 0 ? (trade.pnl ?? 0).abs() : 0.0;
      
      totalMistakeCost += tradeCost;
      
      for (var mistake in mistakes) {
        if (mistake.isEmpty) continue;
        
        if (!mistakeStats.containsKey(mistake)) {
          mistakeStats[mistake] = {
            'count': 0,
            'totalCost': 0.0,
            'avgCost': 0.0,
          };
        }
        
        mistakeStats[mistake]!['count']++;
        mistakeStats[mistake]!['totalCost'] += tradeCost;
      }
    }
    
    // Calculate average costs
    mistakeStats.forEach((mistake, stats) {
      stats['avgCost'] = stats['totalCost'] / stats['count'];
    });
    
    // Find most expensive mistake
    String? mostExpensive;
    if (mistakeStats.isNotEmpty) {
      final sorted = mistakeStats.entries.toList()
        ..sort((a, b) => (b.value['totalCost'] as double)
            .compareTo(a.value['totalCost'] as double));
      mostExpensive = sorted.first.key;
    }
    
    return {
      'totalCost': totalMistakeCost,
      'mistakeBreakdown': mistakeStats,
      'mostExpensive': mostExpensive,
    };
  }

  /// Analyze strategy performance
  static Map<String, Map<String, dynamic>> analyzeStrategyPerformance(
      List<Trade> trades) {
    final strategyStats = <String, Map<String, dynamic>>{};
    
    for (var trade in trades.where((t) => t.strategy != null)) {
      final strategy = trade.strategy!;
      if (!strategyStats.containsKey(strategy)) {
        strategyStats[strategy] = {
          'total': 0,
          'wins': 0,
          'losses': 0,
          'totalPnL': 0.0,
          'avgR': 0.0,
          'rMultiples': <double>[],
        };
      }
      
      strategyStats[strategy]!['total']++;
      strategyStats[strategy]!['totalPnL'] += (trade.pnl ?? 0);
      
      if (trade.rMultiple != null) {
        (strategyStats[strategy]!['rMultiples'] as List<double>)
            .add(trade.rMultiple!);
      }
      
      if ((trade.pnl ?? 0) > 0) {
        strategyStats[strategy]!['wins']++;
      } else if ((trade.pnl ?? 0) < 0) {
        strategyStats[strategy]!['losses']++;
      }
    }
    
    // Calculate win rates and average R
    return strategyStats.map((strategy, stats) {
      final winRate = stats['total'] > 0
          ? (stats['wins'] / stats['total'] * 100)
          : 0.0;
      final rMultiples = stats['rMultiples'] as List<double>;
      final avgR = rMultiples.isNotEmpty
          ? rMultiples.reduce((a, b) => a + b) / rMultiples.length
          : 0.0;
      
      return MapEntry(strategy, {
        'total': stats['total'],
        'wins': stats['wins'],
        'losses': stats['losses'],
        'totalPnL': stats['totalPnL'],
        'winRate': winRate,
        'avgR': avgR,
      });
    });
  }

  /// Get best performing symbols
  static List<Map<String, dynamic>> getBestSymbols(List<Trade> trades, {int limit = 5}) {
    final symbolStats = <String, Map<String, dynamic>>{};
    
    for (var trade in trades) {
      final symbol = trade.instrument;
      if (!symbolStats.containsKey(symbol)) {
        symbolStats[symbol] = {
          'symbol': symbol,
          'total': 0,
          'wins': 0,
          'totalPnL': 0.0,
        };
      }
      
      symbolStats[symbol]!['total']++;
      symbolStats[symbol]!['totalPnL'] += (trade.pnl ?? 0);
      
      if ((trade.pnl ?? 0) > 0) {
        symbolStats[symbol]!['wins']++;
      }
    }
    
    // Calculate win rates and sort by total P&L
    final results = symbolStats.values.map((stats) {
      final winRate = stats['total'] > 0
          ? (stats['wins'] / stats['total'] * 100)
          : 0.0;
      return {
        ...stats,
        'winRate': winRate,
      };
    }).toList()
      ..sort((a, b) => (b['totalPnL'] as double)
          .compareTo(a['totalPnL'] as double));
    
    return results.take(limit).toList();
  }

  /// Get emotion label
  static String getEmotionLabel(int emotion) {
    switch (emotion) {
      case 1:
        return 'Confident';
      case 2:
        return 'Excited';
      case 3:
        return 'Calm';
      case 4:
        return 'Anxious';
      case 5:
        return 'Fearful';
      default:
        return 'Unknown';
    }
  }

  /// Get day name
  static String getDayName(int weekday) {
    switch (weekday) {
      case 1:
        return 'Monday';
      case 2:
        return 'Tuesday';
      case 3:
        return 'Wednesday';
      case 4:
        return 'Thursday';
      case 5:
        return 'Friday';
      case 6:
        return 'Saturday';
      case 7:
        return 'Sunday';
      default:
        return 'Unknown';
    }
  }
}
