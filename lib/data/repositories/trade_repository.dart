import 'package:wolf/data/database/app_database.dart';
import 'package:wolf/data/mappers/trade_mapper.dart';
import 'package:wolf/domain/entities/trade.dart' as domain;
import 'package:wolf/domain/entities/trade_statistics.dart';
import 'package:wolf/domain/repositories/i_trade_repository.dart';

/// Implementation of trade repository
class TradeRepository implements ITradeRepository {
  final AppDatabase _database;

  TradeRepository(this._database);

  @override
  Future<List<domain.Trade>> getAllTrades() async {
    final trades = await _database.getAllTrades();
    return trades.map((t) => t.toDomain()).toList();
  }

  @override
  Stream<List<domain.Trade>> watchTrades() {
    return _database
        .watchAllTrades()
        .map((trades) => trades.map((t) => t.toDomain()).toList());
  }

  @override
  Future<domain.Trade?> getTradeById(int id) async {
    final trade = await _database.getTradeById(id);
    return trade?.toDomain();
  }

  @override
  Future<List<domain.Trade>> getTradesByDateRange(
    DateTime start,
    DateTime end,
  ) async {
    final trades = await _database.getTradesByDateRange(start, end);
    return trades.map((t) => t.toDomain()).toList();
  }

  @override
  Future<List<domain.Trade>> getTradesByStrategy(String strategy) async {
    final trades = await _database.getTradesByStrategy(strategy);
    return trades.map((t) => t.toDomain()).toList();
  }

  @override
  Future<List<domain.Trade>> getTradesByMarket(String market) async {
    final trades = await _database.getTradesByMarket(market);
    return trades.map((t) => t.toDomain()).toList();
  }

  @override
  Future<List<domain.Trade>> getOpenTrades() async {
    final trades = await _database.getOpenTrades();
    return trades.map((t) => t.toDomain()).toList();
  }

  @override
  Future<List<domain.Trade>> getClosedTrades() async {
    final trades = await _database.getClosedTrades();
    return trades.map((t) => t.toDomain()).toList();
  }

  @override
  Future<int> addTrade(domain.Trade trade) async {
    final companion = trade.toCompanion();
    return await _database.insertTrade(companion);
  }

  @override
  Future<bool> updateTrade(domain.Trade trade) async {
    final dbTrade = trade.toDbTrade();
    return await _database.updateTrade(dbTrade);
  }

  @override
  Future<bool> deleteTrade(int id) async {
    final result = await _database.deleteTrade(id);
    return result > 0;
  }

  @override
  Future<List<domain.Trade>> searchTrades(String query) async {
    final allTrades = await getAllTrades();
    final lowerQuery = query.toLowerCase();

    return allTrades.where((trade) {
      return trade.instrument.toLowerCase().contains(lowerQuery) ||
          trade.strategy?.toLowerCase().contains(lowerQuery) == true ||
          trade.notes?.toLowerCase().contains(lowerQuery) == true ||
          trade.mistakes?.toLowerCase().contains(lowerQuery) == true;
    }).toList();
  }

  @override
  Future<TradeStatistics> calculateStatistics({
    DateTime? startDate,
    DateTime? endDate,
    String? strategy,
    String? market,
  }) async {
    List<domain.Trade> trades;

    if (startDate != null && endDate != null) {
      trades = await getTradesByDateRange(startDate, endDate);
    } else {
      trades = await getClosedTrades();
    }

    // Filter by strategy if provided
    if (strategy != null) {
      trades = trades.where((t) => t.strategy == strategy).toList();
    }

    // Filter by market if provided
    if (market != null) {
      trades = trades.where((t) => t.market.name == market).toList();
    }

    if (trades.isEmpty) {
      return _emptyStatistics();
    }

    // Calculate basic metrics
    final totalTrades = trades.length;
    final winningTrades = trades.where((t) => t.isWinner).length;
    final losingTrades = trades.where((t) => t.isLoser).length;
    final breakevenTrades = trades.where((t) => t.isBreakeven).length;

    final totalPnL = trades.fold<double>(
      0,
      (sum, trade) => sum + (trade.pnl ?? 0),
    );

    final winners = trades.where((t) => t.isWinner).toList();
    final losers = trades.where((t) => t.isLoser).toList();

    final totalWinAmount = winners.fold<double>(
      0,
      (sum, trade) => sum + (trade.pnl ?? 0),
    );

    final totalLossAmount = losers.fold<double>(
      0,
      (sum, trade) => sum + (trade.pnl ?? 0),
    ).abs();

    // Performance metrics
    final winRate = totalTrades > 0 ? winningTrades / totalTrades : 0.0;
    final lossRate = totalTrades > 0 ? losingTrades / totalTrades : 0.0;
    final profitFactor =
        totalLossAmount > 0 ? totalWinAmount / totalLossAmount : 0.0;
    final averageWin = winners.isNotEmpty
        ? totalWinAmount / winners.length
        : 0.0;
    final averageLoss = losers.isNotEmpty
        ? totalLossAmount / losers.length
        : 0.0;
    final averagePnL = totalPnL / totalTrades;
    final expectancy = (winRate * averageWin) - (lossRate * averageLoss);

    // R-multiple
    final averageRMultiple = trades
            .where((t) => t.rMultiple != null)
            .fold<double>(0, (sum, t) => sum + t.rMultiple!) /
        trades.where((t) => t.rMultiple != null).length;

    // Find largest win and loss
    final largestWin = winners.isNotEmpty
        ? winners.map((t) => t.pnl!).reduce((a, b) => a > b ? a : b)
        : 0.0;
    final largestLoss = losers.isNotEmpty
        ? losers.map((t) => t.pnl!).reduce((a, b) => a < b ? a : b)
        : 0.0;

    // Calculate drawdown
    double maxDrawdown = 0;
    double peak = 0;
    double cumulative = 0;

    for (final trade in trades) {
      cumulative += trade.pnl ?? 0;
      if (cumulative > peak) {
        peak = cumulative;
      }
      final drawdown = peak - cumulative;
      if (drawdown > maxDrawdown) {
        maxDrawdown = drawdown;
      }
    }

    final maxDrawdownPercent = peak > 0 ? (maxDrawdown / peak) * 100 : 0.0;

    // Consecutive wins/losses
    int maxConsecutiveWins = 0;
    int maxConsecutiveLosses = 0;
    int currentWinStreak = 0;
    int currentLossStreak = 0;

    for (final trade in trades) {
      if (trade.isWinner) {
        currentWinStreak++;
        currentLossStreak = 0;
        if (currentWinStreak > maxConsecutiveWins) {
          maxConsecutiveWins = currentWinStreak;
        }
      } else if (trade.isLoser) {
        currentLossStreak++;
        currentWinStreak = 0;
        if (currentLossStreak > maxConsecutiveLosses) {
          maxConsecutiveLosses = currentLossStreak;
        }
      }
    }

    final currentStreak =
        currentWinStreak > 0 ? currentWinStreak : currentLossStreak;
    final isCurrentStreakWinning = currentWinStreak > 0;

    // Group by strategy and market
    final tradesByStrategy = <String, int>{};
    final tradesByMarket = <String, int>{};
    final pnlByStrategy = <String, double>{};
    final pnlByMarket = <String, double>{};

    for (final trade in trades) {
      if (trade.strategy != null) {
        tradesByStrategy[trade.strategy!] =
            (tradesByStrategy[trade.strategy!] ?? 0) + 1;
        pnlByStrategy[trade.strategy!] =
            (pnlByStrategy[trade.strategy!] ?? 0) + (trade.pnl ?? 0);
      }

      final marketName = trade.market.name;
      tradesByMarket[marketName] = (tradesByMarket[marketName] ?? 0) + 1;
      pnlByMarket[marketName] =
          (pnlByMarket[marketName] ?? 0) + (trade.pnl ?? 0);
    }

    // Time-based analysis
    final tradesByDayOfWeek = <int, int>{};
    final pnlByDayOfWeek = <int, double>{};

    for (final trade in trades) {
      final dayOfWeek = trade.tradeDate.weekday;
      tradesByDayOfWeek[dayOfWeek] = (tradesByDayOfWeek[dayOfWeek] ?? 0) + 1;
      pnlByDayOfWeek[dayOfWeek] =
          (pnlByDayOfWeek[dayOfWeek] ?? 0) + (trade.pnl ?? 0);
    }

    final firstTradeDate = trades.last.tradeDate;
    final lastTradeDate = trades.first.tradeDate;
    final tradingDays = lastTradeDate.difference(firstTradeDate).inDays + 1;
    final tradesPerDay = totalTrades / tradingDays;

    // Behavioral metrics
    final tradesWithEmotion =
        trades.where((t) => t.emotionBefore != null && t.emotionAfter != null);
    final averageEmotionBefore = tradesWithEmotion.isNotEmpty
        ? tradesWithEmotion.fold<double>(
                0, (sum, t) => sum + t.emotionBefore!) /
            tradesWithEmotion.length
        : 0.0;
    final averageEmotionAfter = tradesWithEmotion.isNotEmpty
        ? tradesWithEmotion.fold<double>(
                0, (sum, t) => sum + t.emotionAfter!) /
            tradesWithEmotion.length
        : 0.0;

    final tradesWithConfidence = trades.where((t) => t.confidence != null);
    final averageConfidence = tradesWithConfidence.isNotEmpty
        ? tradesWithConfidence.fold<double>(
                0, (sum, t) => sum + t.confidence!) /
            tradesWithConfidence.length
        : 0.0;

    final tradesWithoutStopLoss = trades.where((t) => !t.hasStopLoss).length;
    final tradesWithoutTarget = trades.where((t) => !t.hasTarget).length;

    return TradeStatistics(
      totalTrades: totalTrades,
      winningTrades: winningTrades,
      losingTrades: losingTrades,
      breakevenTrades: breakevenTrades,
      totalPnL: totalPnL,
      averagePnL: averagePnL,
      largestWin: largestWin,
      largestLoss: largestLoss,
      winRate: winRate,
      lossRate: lossRate,
      profitFactor: profitFactor,
      averageWin: averageWin,
      averageLoss: averageLoss,
      expectancy: expectancy,
      averageRMultiple: averageRMultiple.isNaN ? 0.0 : averageRMultiple,
      maxDrawdown: maxDrawdown,
      maxDrawdownPercent: maxDrawdownPercent,
      maxConsecutiveWins: maxConsecutiveWins,
      maxConsecutiveLosses: maxConsecutiveLosses,
      currentStreak: currentStreak,
      isCurrentStreakWinning: isCurrentStreakWinning,
      tradesByStrategy: tradesByStrategy,
      tradesByMarket: tradesByMarket,
      pnlByStrategy: pnlByStrategy,
      pnlByMarket: pnlByMarket,
      tradesPerDay: tradesPerDay,
      tradesByDayOfWeek: tradesByDayOfWeek,
      pnlByDayOfWeek: pnlByDayOfWeek,
      averageEmotionBefore: averageEmotionBefore,
      averageEmotionAfter: averageEmotionAfter,
      averageConfidence: averageConfidence,
      tradesWithoutStopLoss: tradesWithoutStopLoss,
      tradesWithoutTarget: tradesWithoutTarget,
    );
  }

  TradeStatistics _emptyStatistics() {
    return const TradeStatistics(
      totalTrades: 0,
      winningTrades: 0,
      losingTrades: 0,
      breakevenTrades: 0,
      totalPnL: 0,
      averagePnL: 0,
      largestWin: 0,
      largestLoss: 0,
      winRate: 0,
      lossRate: 0,
      profitFactor: 0,
      averageWin: 0,
      averageLoss: 0,
      expectancy: 0,
      averageRMultiple: 0,
      maxDrawdown: 0,
      maxDrawdownPercent: 0,
      maxConsecutiveWins: 0,
      maxConsecutiveLosses: 0,
      currentStreak: 0,
      isCurrentStreakWinning: false,
      tradesByStrategy: {},
      tradesByMarket: {},
      pnlByStrategy: {},
      pnlByMarket: {},
      tradesPerDay: 0,
      tradesByDayOfWeek: {},
      pnlByDayOfWeek: {},
      averageEmotionBefore: 0,
      averageEmotionAfter: 0,
      averageConfidence: 0,
      tradesWithoutStopLoss: 0,
      tradesWithoutTarget: 0,
    );
  }
}
