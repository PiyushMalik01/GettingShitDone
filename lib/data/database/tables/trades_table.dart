import 'package:drift/drift.dart';

/// Trades table definition
class Trades extends Table {
  IntColumn get id => integer().autoIncrement()();
  
  // Basic trade info
  DateTimeColumn get tradeDate => dateTime()();
  TextColumn get instrument => text().withLength(min: 1, max: 100)();
  TextColumn get market => text()(); // Stores enum value
  TextColumn get direction => text()(); // Stores enum value
  
  // Trade execution
  RealColumn get entryPrice => real()();
  RealColumn get exitPrice => real().nullable()();
  RealColumn get stopLoss => real().nullable()();
  RealColumn get target => real().nullable()();
  RealColumn get quantity => real()();
  
  // Performance
  RealColumn get pnl => real().nullable()();
  RealColumn get rMultiple => real().nullable()();
  RealColumn get fees => real().withDefault(const Constant(0.0))();
  RealColumn get percentGain => real().nullable()();
  
  // Strategy & setup
  TextColumn get strategy => text().nullable()();
  TextColumn get setup => text().nullable()(); // Stores enum value
  TextColumn get timeframe => text().nullable()(); // Stores enum value
  TextColumn get session => text().nullable()(); // Stores enum value
  
  // Psychology
  IntColumn get emotionBefore => integer().nullable()(); // 1-10 scale
  IntColumn get emotionAfter => integer().nullable()();
  IntColumn get confidence => integer().nullable()(); // 1-10 scale
  TextColumn get mistakes => text().nullable()();
  TextColumn get notes => text().nullable()();
  
  // Media
  TextColumn get screenshots => text().nullable()(); // JSON array of file paths
  
  // Metadata
  BoolColumn get isOpen => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  BoolColumn get syncedToCloud => boolean().withDefault(const Constant(false))();
}
