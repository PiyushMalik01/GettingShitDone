import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:wolf/core/constants/app_constants.dart';
import 'package:wolf/data/database/tables/trades_table.dart';
import 'package:wolf/data/database/tables/settings_table.dart';

part 'app_database.g.dart';

/// Main database class for the app
@DriftDatabase(tables: [Trades, Settings])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => AppConstants.dbVersion;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (Migrator m) async {
        await m.createAll();
        
        // Create indexes
        await customStatement(
          'CREATE INDEX idx_trades_date ON trades (trade_date DESC);',
        );
        await customStatement(
          'CREATE INDEX idx_trades_instrument ON trades (instrument);',
        );
        await customStatement(
          'CREATE INDEX idx_trades_strategy ON trades (strategy);',
        );
        await customStatement(
          'CREATE INDEX idx_trades_market ON trades (market);',
        );
      },
      onUpgrade: (Migrator m, int from, int to) async {
        // Handle future migrations here
      },
    );
  }

  // Trades operations
  Future<List<Trade>> getAllTrades() => select(trades).get();

  Stream<List<Trade>> watchAllTrades() {
    return (select(trades)
          ..orderBy([
            (t) => OrderingTerm(expression: t.tradeDate, mode: OrderingMode.desc),
          ]))
        .watch();
  }

  Future<Trade?> getTradeById(int id) {
    return (select(trades)..where((t) => t.id.equals(id))).getSingleOrNull();
  }

  Future<int> insertTrade(TradesCompanion trade) {
    return into(trades).insert(trade);
  }

  Future<bool> updateTrade(Trade trade) {
    return update(trades).replace(trade);
  }

  Future<int> deleteTrade(int id) {
    return (delete(trades)..where((t) => t.id.equals(id))).go();
  }

  // Get trades by date range
  Future<List<Trade>> getTradesByDateRange(DateTime start, DateTime end) {
    return (select(trades)
          ..where((t) => t.tradeDate.isBetweenValues(start, end))
          ..orderBy([
            (t) => OrderingTerm(expression: t.tradeDate, mode: OrderingMode.desc),
          ]))
        .get();
  }

  // Get trades by strategy
  Future<List<Trade>> getTradesByStrategy(String strategy) {
    return (select(trades)
          ..where((t) => t.strategy.equals(strategy))
          ..orderBy([
            (t) => OrderingTerm(expression: t.tradeDate, mode: OrderingMode.desc),
          ]))
        .get();
  }

  // Get trades by market
  Future<List<Trade>> getTradesByMarket(String market) {
    return (select(trades)
          ..where((t) => t.market.equals(market))
          ..orderBy([
            (t) => OrderingTerm(expression: t.tradeDate, mode: OrderingMode.desc),
          ]))
        .get();
  }

  // Get open trades
  Future<List<Trade>> getOpenTrades() {
    return (select(trades)
          ..where((t) => t.isOpen.equals(true))
          ..orderBy([
            (t) => OrderingTerm(expression: t.tradeDate, mode: OrderingMode.desc),
          ]))
        .get();
  }

  // Get closed trades
  Future<List<Trade>> getClosedTrades() {
    return (select(trades)
          ..where((t) => t.isOpen.equals(false))
          ..orderBy([
            (t) => OrderingTerm(expression: t.tradeDate, mode: OrderingMode.desc),
          ]))
        .get();
  }

  // Settings operations
  Future<String?> getSetting(String key) async {
    final setting = await (select(settings)..where((s) => s.key.equals(key)))
        .getSingleOrNull();
    return setting?.value;
  }

  Future<void> setSetting(String key, String value) async {
    await into(settings).insertOnConflictUpdate(
      SettingsCompanion(
        key: Value(key),
        value: Value(value),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<void> deleteSetting(String key) async {
    await (delete(settings)..where((s) => s.key.equals(key))).go();
  }
}

/// Opens a connection to the database
LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, AppConstants.dbName));
    return NativeDatabase(file);
  });
}
