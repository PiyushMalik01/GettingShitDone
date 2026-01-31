import 'dart:convert';
import 'package:drift/drift.dart' as drift;
import 'package:wolf/core/constants/trade_enums.dart';
import 'package:wolf/data/database/app_database.dart';
import 'package:wolf/domain/entities/trade.dart' as domain;

/// Extension to convert Drift Trade to Domain Trade
extension TradeMapper on Trade {
  domain.Trade toDomain() {
    return domain.Trade(
      id: id.toString(),
      tradeDate: tradeDate,
      instrument: instrument,
      market: Market.values.firstWhere(
        (e) => e.name == market,
        orElse: () => Market.stocks,
      ),
      direction: TradeDirection.values.firstWhere(
        (e) => e.name == direction,
        orElse: () => TradeDirection.long,
      ),
      entryPrice: entryPrice,
      exitPrice: exitPrice,
      stopLoss: stopLoss,
      target: target,
      quantity: quantity,
      pnl: pnl,
      rMultiple: rMultiple,
      fees: fees,
      percentGain: percentGain,
      strategy: strategy,
      setup: setup != null
          ? TradeSetup.values.firstWhere(
              (e) => e.name == setup,
              orElse: () => TradeSetup.other,
            )
          : null,
      timeframe: timeframe != null
          ? Timeframe.values.firstWhere(
              (e) => e.name == timeframe,
              orElse: () => Timeframe.h1,
            )
          : null,
      session: session != null
          ? TradingSession.values.firstWhere(
              (e) => e.name == session,
              orElse: () => TradingSession.newYork,
            )
          : null,
      emotionBefore: emotionBefore,
      emotionAfter: emotionAfter,
      confidence: confidence,
      mistakes: mistakes,
      notes: notes,
      screenshots: screenshots != null
          ? List<String>.from(jsonDecode(screenshots!))
          : [],
      isOpen: isOpen,
      createdAt: createdAt,
      updatedAt: updatedAt,
      syncedToCloud: syncedToCloud,
    );
  }
}

/// Extension to convert Domain Trade to Drift TradesCompanion
extension DomainTradeMapper on domain.Trade {
  TradesCompanion toCompanion() {
    return TradesCompanion(
      id: id.isNotEmpty ? drift.Value(int.tryParse(id) ?? 0) : const drift.Value.absent(),
      tradeDate: drift.Value(tradeDate),
      instrument: drift.Value(instrument),
      market: drift.Value(market.name),
      direction: drift.Value(direction.name),
      entryPrice: drift.Value(entryPrice),
      exitPrice: drift.Value(exitPrice),
      stopLoss: drift.Value(stopLoss),
      target: drift.Value(target),
      quantity: drift.Value(quantity),
      pnl: drift.Value(pnl),
      rMultiple: drift.Value(rMultiple),
      fees: drift.Value(fees),
      percentGain: drift.Value(percentGain),
      strategy: drift.Value(strategy),
      setup: drift.Value(setup?.name),
      timeframe: drift.Value(timeframe?.name),
      session: drift.Value(session?.name),
      emotionBefore: drift.Value(emotionBefore),
      emotionAfter: drift.Value(emotionAfter),
      confidence: drift.Value(confidence),
      mistakes: drift.Value(mistakes),
      notes: drift.Value(notes),
      screenshots: drift.Value(
        screenshots.isNotEmpty ? jsonEncode(screenshots) : null,
      ),
      isOpen: drift.Value(isOpen),
      createdAt: drift.Value(createdAt),
      updatedAt: drift.Value(updatedAt),
      syncedToCloud: drift.Value(syncedToCloud),
    );
  }

  Trade toDbTrade() {
    return Trade(
      id: int.tryParse(id) ?? 0,
      tradeDate: tradeDate,
      instrument: instrument,
      market: market.name,
      direction: direction.name,
      entryPrice: entryPrice,
      exitPrice: exitPrice,
      stopLoss: stopLoss,
      target: target,
      quantity: quantity,
      pnl: pnl,
      rMultiple: rMultiple,
      fees: fees,
      percentGain: percentGain,
      strategy: strategy,
      setup: setup?.name,
      timeframe: timeframe?.name,
      session: session?.name,
      emotionBefore: emotionBefore,
      emotionAfter: emotionAfter,
      confidence: confidence,
      mistakes: mistakes,
      notes: notes,
      screenshots: screenshots.isNotEmpty ? jsonEncode(screenshots) : null,
      isOpen: isOpen,
      createdAt: createdAt,
      updatedAt: updatedAt,
      syncedToCloud: syncedToCloud,
    );
  }
}
