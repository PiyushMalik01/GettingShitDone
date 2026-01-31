import 'package:flutter/material.dart';

/// Trade direction
enum TradeDirection {
  long('Long', 'L'),
  short('Short', 'S');

  const TradeDirection(this.displayName, this.code);
  
  final String displayName;
  final String code;
}

/// Market type
enum Market {
  forex('Forex', '💱'),
  stocks('Stocks', '📈'),
  crypto('Crypto', '₿'),
  futures('Futures', '📊'),
  options('Options', '🎯'),
  commodities('Commodities', '🛢️'),
  other('Other', '📋');

  const Market(this.displayName, this.emoji);
  
  final String displayName;
  final String emoji;
}

/// Trading session
enum TradingSession {
  asian('Asian', '🌏'),
  london('London', '🇬🇧'),
  newYork('New York', '🇺🇸'),
  overnight('Overnight', '🌙'),
  other('Other', '🕐');

  const TradingSession(this.displayName, this.emoji);
  
  final String displayName;
  final String emoji;
}

/// Timeframe
enum Timeframe {
  m1('1 Minute', '1m'),
  m5('5 Minutes', '5m'),
  m15('15 Minutes', '15m'),
  m30('30 Minutes', '30m'),
  h1('1 Hour', '1h'),
  h4('4 Hours', '4h'),
  d1('1 Day', '1D'),
  w1('1 Week', '1W'),
  mn1('1 Month', '1M');

  const Timeframe(this.displayName, this.code);
  
  final String displayName;
  final String code;
}

/// Trade setup type
enum TradeSetup {
  breakout('Breakout'),
  pullback('Pullback'),
  reversal('Reversal'),
  trendContinuation('Trend Continuation'),
  rangeTrading('Range Trading'),
  news('News Event'),
  pattern('Chart Pattern'),
  indicator('Indicator Signal'),
  other('Other');

  const TradeSetup(this.displayName);
  
  final String displayName;
}

/// Trade status
enum TradeStatus {
  open('Open', '🟢'),
  closed('Closed', '⚪'),
  cancelled('Cancelled', '🔴');

  const TradeStatus(this.displayName, this.emoji);
  
  final String displayName;
  final String emoji;
}

/// Mistake categories
enum MistakeCategory {
  entryTiming('Entry Timing'),
  exitTiming('Exit Timing'),
  riskManagement('Risk Management'),
  emotionalDecision('Emotional Decision'),
  overtrading('Overtrading'),
  revengeTrade('Revenge Trade'),
  noStopLoss('No Stop Loss'),
  movedStopLoss('Moved Stop Loss'),
  oversized('Position Too Large'),
  lackOfPatience('Lack of Patience'),
  poorSetup('Poor Setup'),
  other('Other');

  const MistakeCategory(this.displayName);
  
  final String displayName;
}

/// Emotion scale helper
class EmotionScale {
  EmotionScale._();
  
  static const int min = 1;
  static const int max = 10;
  
  static String getLabel(int value) {
    if (value <= 2) return 'Very Anxious';
    if (value <= 4) return 'Anxious';
    if (value <= 6) return 'Neutral';
    if (value <= 8) return 'Calm';
    return 'Very Confident';
  }
  
  static IconData getIcon(int value) {
    if (value <= 2) return Icons.sentiment_very_dissatisfied_rounded;
    if (value <= 4) return Icons.sentiment_dissatisfied_rounded;
    if (value <= 6) return Icons.sentiment_neutral_rounded;
    if (value <= 8) return Icons.sentiment_satisfied_rounded;
    return Icons.sentiment_very_satisfied_rounded;
  }
  
  static Color getColor(int value) {
    if (value <= 2) return const Color(0xFFE53935);
    if (value <= 4) return const Color(0xFFFF9800);
    if (value <= 6) return const Color(0xFF9E9E9E);
    if (value <= 8) return const Color(0xFF4CAF50);
    return const Color(0xFF2196F3);
  }
}

/// Confidence scale helper
class ConfidenceScale {
  ConfidenceScale._();
  
  static const int min = 1;
  static const int max = 10;
  
  static String getLabel(int value) {
    if (value <= 3) return '🔴 Low';
    if (value <= 6) return '🟡 Medium';
    return '🟢 High';
  }
}
