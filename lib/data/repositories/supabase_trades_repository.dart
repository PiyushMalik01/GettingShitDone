import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:wolf/core/config/supabase_config.dart';
import 'package:wolf/domain/entities/trade.dart';
import 'package:wolf/core/constants/trade_enums.dart';

/// Supabase Trades Repository
/// Handles all trade CRUD operations with Supabase backend
class SupabaseTradesRepository {
  final SupabaseClient _client;

  SupabaseTradesRepository(this._client);

  /// Get current user ID
  String? get _userId => _client.auth.currentUser?.id;

  /// Get all trades for current user
  Future<List<Trade>> getAllTrades() async {
    try {
      if (_userId == null) throw Exception('User not authenticated');

      final response = await _client
          .from(SupabaseConfig.tradesTable)
          .select()
          .eq('user_id', _userId!)
          .order('trade_date', ascending: false);

      return (response as List)
          .map((trade) => _tradeFromJson(trade))
          .toList();
    } catch (e) {
      print('Get all trades error: $e');
      rethrow;
    }
  }

  /// Get trade by ID
  Future<Trade?> getTradeById(String id) async {
    try {
      if (_userId == null) throw Exception('User not authenticated');

      final response = await _client
          .from(SupabaseConfig.tradesTable)
          .select()
          .eq('id', id)
          .eq('user_id', _userId!)
          .maybeSingle();

      if (response == null) return null;

      return _tradeFromJson(response);
    } catch (e) {
      print('Get trade by ID error: $e');
      return null;
    }
  }

  /// Add new trade
  Future<Trade> addTrade(Trade trade) async {
    try {
      if (_userId == null) throw Exception('User not authenticated');

      final tradeData = _tradeToJson(trade, _userId!);

      final response = await _client
          .from(SupabaseConfig.tradesTable)
          .insert(tradeData)
          .select()
          .single();

      return _tradeFromJson(response);
    } catch (e) {
      print('Add trade error: $e');
      rethrow;
    }
  }

  /// Update existing trade
  Future<Trade> updateTrade(Trade trade) async {
    try {
      if (_userId == null) throw Exception('User not authenticated');

      final tradeData = _tradeToJson(trade, _userId!);
      tradeData['updated_at'] = DateTime.now().toIso8601String();

      final response = await _client
          .from(SupabaseConfig.tradesTable)
          .update(tradeData)
          .eq('id', trade.id)
          .eq('user_id', _userId!)
          .select()
          .single();

      return _tradeFromJson(response);
    } catch (e) {
      print('Update trade error: $e');
      rethrow;
    }
  }

  /// Delete trade
  Future<void> deleteTrade(String id) async {
    try {
      if (_userId == null) throw Exception('User not authenticated');

      await _client
          .from(SupabaseConfig.tradesTable)
          .delete()
          .eq('id', id)
          .eq('user_id', _userId!);
    } catch (e) {
      print('Delete trade error: $e');
      rethrow;
    }
  }

  /// Get trades within date range
  Future<List<Trade>> getTradesByDateRange({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      if (_userId == null) throw Exception('User not authenticated');

      final response = await _client
          .from(SupabaseConfig.tradesTable)
          .select()
          .eq('user_id', _userId!)
          .gte('trade_date', startDate.toIso8601String())
          .lte('trade_date', endDate.toIso8601String())
          .order('trade_date', ascending: false);

      return (response as List)
          .map((trade) => _tradeFromJson(trade))
          .toList();
    } catch (e) {
      print('Get trades by date range error: $e');
      rethrow;
    }
  }

  /// Get open trades
  Future<List<Trade>> getOpenTrades() async {
    try {
      if (_userId == null) throw Exception('User not authenticated');

      final response = await _client
          .from(SupabaseConfig.tradesTable)
          .select()
          .eq('user_id', _userId!)
          .eq('is_open', true)
          .order('trade_date', ascending: false);

      return (response as List)
          .map((trade) => _tradeFromJson(trade))
          .toList();
    } catch (e) {
      print('Get open trades error: $e');
      rethrow;
    }
  }

  /// Get trades by market
  Future<List<Trade>> getTradesByMarket(Market market) async {
    try {
      if (_userId == null) throw Exception('User not authenticated');

      final response = await _client
          .from(SupabaseConfig.tradesTable)
          .select()
          .eq('user_id', _userId!)
          .eq('market', market.name)
          .order('trade_date', ascending: false);

      return (response as List)
          .map((trade) => _tradeFromJson(trade))
          .toList();
    } catch (e) {
      print('Get trades by market error: $e');
      rethrow;
    }
  }

  /// Stream trades (real-time updates)
  Stream<List<Trade>> streamTrades() {
    if (_userId == null) throw Exception('User not authenticated');

    return _client
        .from(SupabaseConfig.tradesTable)
        .stream(primaryKey: ['id'])
        .eq('user_id', _userId!)
        .order('trade_date', ascending: false)
        .map((data) => data.map((trade) => _tradeFromJson(trade)).toList());
  }

  /// Convert JSON to Trade entity
  Trade _tradeFromJson(Map<String, dynamic> json) {
    return Trade(
      id: json['id'],
      tradeDate: DateTime.parse(json['trade_date']),
      instrument: json['instrument'],
      market: Market.values.firstWhere((m) => m.name == json['market']),
      direction: TradeDirection.values.firstWhere((d) => d.name == json['direction']),
      entryPrice: (json['entry_price'] as num).toDouble(),
      exitPrice: json['exit_price'] != null ? (json['exit_price'] as num).toDouble() : null,
      stopLoss: json['stop_loss'] != null ? (json['stop_loss'] as num).toDouble() : null,
      target: json['target'] != null ? (json['target'] as num).toDouble() : null,
      quantity: (json['quantity'] as num).toDouble(),
      leverage: json['leverage'] != null ? (json['leverage'] as num).toDouble() : null,
      pnl: json['pnl'] != null ? (json['pnl'] as num).toDouble() : null,
      isOpen: json['is_open'],
      emotionBefore: json['emotion_before'],
      emotionAfter: json['emotion_after'],
      notes: json['notes'],
      mistakes: json['mistakes'],
      chartImageUrl: json['chart_image_url'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }

  /// Convert Trade entity to JSON
  Map<String, dynamic> _tradeToJson(Trade trade, String userId) {
    return {
      if (trade.id.isNotEmpty) 'id': trade.id,
      'user_id': userId,
      'trade_date': trade.tradeDate.toIso8601String(),
      'instrument': trade.instrument,
      'market': trade.market.name,
      'direction': trade.direction.name,
      'entry_price': trade.entryPrice,
      'exit_price': trade.exitPrice,
      'stop_loss': trade.stopLoss,
      'target': trade.target,
      'quantity': trade.quantity,
      'leverage': trade.leverage,
      'pnl': trade.pnl,
      'is_open': trade.isOpen,
      'emotion_before': trade.emotionBefore,
      'emotion_after': trade.emotionAfter,
      'notes': trade.notes,
      'mistakes': trade.mistakes,
      'chart_image_url': trade.chartImageUrl,
    };
  }
}
