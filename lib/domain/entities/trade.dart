import 'package:wolf/core/constants/trade_enums.dart';

/// Domain entity for a trade
class Trade {
  final String id; // Changed from int? to String for Supabase UUID
  final DateTime tradeDate;
  final String instrument;
  final Market market;
  final TradeDirection direction;
  
  // Execution
  final double entryPrice;
  final double? exitPrice;
  final double? stopLoss;
  final double? target;
  final double quantity;
  final double? leverage; // Added for Supabase
  
  // Performance
  final double? pnl;
  final double? rMultiple;
  final double fees;
  final double? percentGain;
  final String currency; // Currency in which trade was entered (USD, INR, etc.)
  
  // Strategy
  final String? strategy;
  final TradeSetup? setup;
  final Timeframe? timeframe;
  final TradingSession? session;
  
  // Psychology
  final int? emotionBefore;
  final int? emotionAfter;
  final int? confidence;
  final String? mistakes;
  final String? notes;
  
  // Media
  final List<String> screenshots;
  final String? chartImageUrl; // Single image URL for Supabase
  
  // Metadata
  final bool isOpen;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool syncedToCloud;

  const Trade({
    this.id = '', // Default empty string for new trades
    required this.tradeDate,
    required this.instrument,
    required this.market,
    required this.direction,
    required this.entryPrice,
    this.exitPrice,
    this.stopLoss,
    this.target,
    required this.quantity,
    this.leverage, // Added
    this.pnl,
    this.rMultiple,
    this.fees = 0.0,
    this.percentGain,
    this.currency = 'USD', // Default to USD for existing trades
    this.strategy,
    this.setup,
    this.timeframe,
    this.session,
    this.emotionBefore,
    this.emotionAfter,
    this.confidence,
    this.mistakes,
    this.notes,
    this.screenshots = const [],
    this.chartImageUrl, // Added
    this.isOpen = false,
    required this.createdAt,
    required this.updatedAt,
    this.syncedToCloud = false,
  });

  /// Check if trade is a winner
  bool get isWinner => pnl != null && pnl! > 0;

  /// Check if trade is a loser
  bool get isLoser => pnl != null && pnl! < 0;

  /// Check if trade is breakeven
  bool get isBreakeven => pnl != null && pnl! == 0;

  /// Get risk amount (distance from entry to stop)
  double? get riskAmount {
    if (stopLoss == null) return null;
    return (entryPrice - stopLoss!).abs() * quantity;
  }

  /// Get reward amount (distance from entry to target)
  double? get rewardAmount {
    if (target == null) return null;
    return (target! - entryPrice).abs() * quantity;
  }

  /// Get risk-reward ratio
  double? get riskRewardRatio {
    final risk = riskAmount;
    final reward = rewardAmount;
    if (risk == null || reward == null || risk == 0) return null;
    return reward / risk;
  }

  /// Check if stop loss was set
  bool get hasStopLoss => stopLoss != null;

  /// Check if target was set
  bool get hasTarget => target != null;

  /// Get trade duration (if closed)
  Duration? get duration {
    if (isOpen) return null;
    return updatedAt.difference(tradeDate);
  }

  Trade copyWith({
    int? id,
    DateTime? tradeDate,
    String? instrument,
    Market? market,
    TradeDirection? direction,
    double? entryPrice,
    double? exitPrice,
    double? stopLoss,
    double? target,
    double? quantity,
    double? pnl,
    double? rMultiple,
    double? fees,
    double? percentGain,
    String? currency,
    String? strategy,
    TradeSetup? setup,
    Timeframe? timeframe,
    TradingSession? session,
    int? emotionBefore,
    int? emotionAfter,
    int? confidence,
    String? mistakes,
    String? notes,
    List<String>? screenshots,
    bool? isOpen,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? syncedToCloud,
  }) {
    return Trade(
      id: id as String? ?? this.id,
      tradeDate: tradeDate ?? this.tradeDate,
      instrument: instrument ?? this.instrument,
      market: market ?? this.market,
      direction: direction ?? this.direction,
      entryPrice: entryPrice ?? this.entryPrice,
      exitPrice: exitPrice ?? this.exitPrice,
      stopLoss: stopLoss ?? this.stopLoss,
      target: target ?? this.target,
      quantity: quantity ?? this.quantity,
      pnl: pnl ?? this.pnl,
      rMultiple: rMultiple ?? this.rMultiple,
      fees: fees ?? this.fees,
      currency: currency ?? this.currency,
      percentGain: percentGain ?? this.percentGain,
      strategy: strategy ?? this.strategy,
      setup: setup ?? this.setup,
      timeframe: timeframe ?? this.timeframe,
      session: session ?? this.session,
      emotionBefore: emotionBefore ?? this.emotionBefore,
      emotionAfter: emotionAfter ?? this.emotionAfter,
      confidence: confidence ?? this.confidence,
      mistakes: mistakes ?? this.mistakes,
      notes: notes ?? this.notes,
      screenshots: screenshots ?? this.screenshots,
      isOpen: isOpen ?? this.isOpen,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      syncedToCloud: syncedToCloud ?? this.syncedToCloud,
    );
  }
}
