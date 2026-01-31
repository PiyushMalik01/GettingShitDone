import 'package:wolf/domain/entities/trade.dart';
import 'package:wolf/domain/entities/trade_statistics.dart';

/// Repository interface for trade operations
abstract class ITradeRepository {
  /// Get all trades
  Future<List<Trade>> getAllTrades();

  /// Watch all trades (stream)
  Stream<List<Trade>> watchTrades();

  /// Get trade by ID
  Future<Trade?> getTradeById(int id);

  /// Get trades by date range
  Future<List<Trade>> getTradesByDateRange(DateTime start, DateTime end);

  /// Get trades by strategy
  Future<List<Trade>> getTradesByStrategy(String strategy);

  /// Get trades by market
  Future<List<Trade>> getTradesByMarket(String market);

  /// Get open trades
  Future<List<Trade>> getOpenTrades();

  /// Get closed trades
  Future<List<Trade>> getClosedTrades();

  /// Add new trade
  Future<int> addTrade(Trade trade);

  /// Update existing trade
  Future<bool> updateTrade(Trade trade);

  /// Delete trade
  Future<bool> deleteTrade(int id);

  /// Search trades
  Future<List<Trade>> searchTrades(String query);

  /// Calculate statistics for trades
  Future<TradeStatistics> calculateStatistics({
    DateTime? startDate,
    DateTime? endDate,
    String? strategy,
    String? market,
  });
}
