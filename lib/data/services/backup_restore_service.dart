import 'dart:io';
import 'dart:convert';
import 'package:path_provider/path_provider.dart';
import 'package:intl/intl.dart';
import 'package:wolf/domain/entities/trade.dart';
import 'package:wolf/domain/repositories/i_trade_repository.dart';
import 'package:wolf/core/constants/trade_enums.dart';

/// Model for backup metadata
class BackupMetadata {
  final String version;
  final DateTime createdAt;
  final int tradeCount;
  final String appVersion;
  
  const BackupMetadata({
    required this.version,
    required this.createdAt,
    required this.tradeCount,
    required this.appVersion,
  });
  
  Map<String, dynamic> toJson() => {
    'version': version,
    'createdAt': createdAt.toIso8601String(),
    'tradeCount': tradeCount,
    'appVersion': appVersion,
  };
  
  factory BackupMetadata.fromJson(Map<String, dynamic> json) => BackupMetadata(
    version: json['version'] as String,
    createdAt: DateTime.parse(json['createdAt'] as String),
    tradeCount: json['tradeCount'] as int,
    appVersion: json['appVersion'] as String,
  );
}

/// Model for backup file
class BackupData {
  final BackupMetadata metadata;
  final List<Map<String, dynamic>> trades;
  
  const BackupData({
    required this.metadata,
    required this.trades,
  });
  
  Map<String, dynamic> toJson() => {
    'metadata': metadata.toJson(),
    'trades': trades,
  };
  
  factory BackupData.fromJson(Map<String, dynamic> json) => BackupData(
    metadata: BackupMetadata.fromJson(json['metadata'] as Map<String, dynamic>),
    trades: (json['trades'] as List).cast<Map<String, dynamic>>(),
  );
}

/// Result of backup/restore operations
class BackupResult {
  final bool success;
  final String message;
  final String? filePath;
  final int? tradeCount;
  
  const BackupResult({
    required this.success,
    required this.message,
    this.filePath,
    this.tradeCount,
  });
  
  factory BackupResult.success(String message, {String? filePath, int? tradeCount}) {
    return BackupResult(
      success: true,
      message: message,
      filePath: filePath,
      tradeCount: tradeCount,
    );
  }
  
  factory BackupResult.failure(String message) {
    return BackupResult(success: false, message: message);
  }
}

/// Service for backing up and restoring trading data
class BackupRestoreService {
  static const String backupVersion = '1.0';
  static const String appVersion = '1.0.0';
  
  /// Create a backup of all trades
  static Future<BackupResult> createBackup(List<Trade> trades) async {
    try {
      if (trades.isEmpty) {
        return BackupResult.failure('No trades to backup');
      }
      
      // Create metadata
      final metadata = BackupMetadata(
        version: backupVersion,
        createdAt: DateTime.now(),
        tradeCount: trades.length,
        appVersion: appVersion,
      );
      
      // Convert trades to JSON
      final tradesJson = trades.map((trade) => _tradeToJson(trade)).toList();
      
      // Create backup data
      final backupData = BackupData(
        metadata: metadata,
        trades: tradesJson,
      );
      
      // Convert to JSON string
      final jsonString = jsonEncode(backupData.toJson());
      
      // Save to file
      final directory = await getApplicationDocumentsDirectory();
      final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
      final fileName = 'tradingtracker_backup_$timestamp.json';
      final file = File('${directory.path}/$fileName');
      
      await file.writeAsString(jsonString);
      
      return BackupResult.success(
        'Backup created successfully',
        filePath: file.path,
        tradeCount: trades.length,
      );
    } catch (e) {
      return BackupResult.failure('Failed to create backup: ${e.toString()}');
    }
  }
  
  /// Restore trades from backup file
  static Future<BackupResult> restoreFromBackup(
    String filePath,
    ITradeRepository repository,
  ) async {
    try {
      // Read file
      final file = File(filePath);
      if (!await file.exists()) {
        return BackupResult.failure('Backup file not found');
      }
      
      final jsonString = await file.readAsString();
      final jsonData = jsonDecode(jsonString) as Map<String, dynamic>;
      
      // Parse backup data
      final backupData = BackupData.fromJson(jsonData);
      
      // Verify version compatibility
      if (backupData.metadata.version != backupVersion) {
        return BackupResult.failure(
          'Incompatible backup version. Please update the app.',
        );
      }
      
      // Convert JSON to trades
      final trades = backupData.trades
          .map((json) => _jsonToTrade(json))
          .toList();
      
      if (trades.isEmpty) {
        return BackupResult.failure('No trades found in backup');
      }
      
      // Restore trades to database
      int restoredCount = 0;
      for (var trade in trades) {
        try {
          await repository.addTrade(trade);
          restoredCount++;
        } catch (e) {
          // Continue with next trade if one fails
          continue;
        }
      }
      
      if (restoredCount == 0) {
        return BackupResult.failure('Failed to restore any trades');
      }
      
      return BackupResult.success(
        'Restored $restoredCount of ${trades.length} trades',
        tradeCount: restoredCount,
      );
    } catch (e) {
      return BackupResult.failure('Failed to restore backup: ${e.toString()}');
    }
  }
  
  /// List available backup files
  static Future<List<File>> listBackups() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final files = directory
          .listSync()
          .whereType<File>()
          .where((file) => file.path.contains('tradingtracker_backup_'))
          .toList();
      
      // Sort by date (newest first)
      files.sort((a, b) => b.path.compareTo(a.path));
      
      return files;
    } catch (e) {
      return [];
    }
  }
  
  /// Get backup file info
  static Future<BackupMetadata?> getBackupInfo(String filePath) async {
    try {
      final file = File(filePath);
      if (!await file.exists()) return null;
      
      final jsonString = await file.readAsString();
      final jsonData = jsonDecode(jsonString) as Map<String, dynamic>;
      final backupData = BackupData.fromJson(jsonData);
      
      return backupData.metadata;
    } catch (e) {
      return null;
    }
  }
  
  /// Delete a backup file
  static Future<bool> deleteBackup(String filePath) async {
    try {
      final file = File(filePath);
      if (await file.exists()) {
        await file.delete();
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }
  
  // Helper methods to convert Trade to/from JSON
  static Map<String, dynamic> _tradeToJson(Trade trade) {
    return {
      'id': trade.id,
      'tradeDate': trade.tradeDate.toIso8601String(),
      'instrument': trade.instrument,
      'market': trade.market.name,
      'direction': trade.direction.name,
      'entryPrice': trade.entryPrice,
      'exitPrice': trade.exitPrice,
      'stopLoss': trade.stopLoss,
      'target': trade.target,
      'quantity': trade.quantity,
      'leverage': trade.leverage,
      'pnl': trade.pnl,
      'rMultiple': trade.rMultiple,
      'fees': trade.fees,
      'percentGain': trade.percentGain,
      'strategy': trade.strategy,
      'setup': trade.setup?.name,
      'timeframe': trade.timeframe?.name,
      'session': trade.session?.name,
      'emotionBefore': trade.emotionBefore,
      'emotionAfter': trade.emotionAfter,
      'confidence': trade.confidence,
      'mistakes': trade.mistakes,
      'notes': trade.notes,
      'screenshots': trade.screenshots,
      'chartImageUrl': trade.chartImageUrl,
      'isOpen': trade.isOpen,
      'createdAt': trade.createdAt.toIso8601String(),
      'updatedAt': trade.updatedAt.toIso8601String(),
    };
  }
  
  static Trade _jsonToTrade(Map<String, dynamic> json) {
    return Trade(
      id: '', // Will be generated by database
      tradeDate: DateTime.parse(json['tradeDate'] as String),
      instrument: json['instrument'] as String,
      market: _parseMarket(json['market'] as String?),
      direction: _parseDirection(json['direction'] as String?),
      entryPrice: (json['entryPrice'] as num).toDouble(),
      exitPrice: json['exitPrice'] != null ? (json['exitPrice'] as num).toDouble() : null,
      stopLoss: json['stopLoss'] != null ? (json['stopLoss'] as num).toDouble() : null,
      target: json['target'] != null ? (json['target'] as num).toDouble() : null,
      quantity: (json['quantity'] as num).toDouble(),
      leverage: json['leverage'] != null ? (json['leverage'] as num).toDouble() : null,
      pnl: json['pnl'] != null ? (json['pnl'] as num).toDouble() : null,
      rMultiple: json['rMultiple'] != null ? (json['rMultiple'] as num).toDouble() : null,
      fees: json['fees'] != null ? (json['fees'] as num).toDouble() : 0.0,
      percentGain: json['percentGain'] != null ? (json['percentGain'] as num).toDouble() : null,
      strategy: json['strategy'] as String?,
      setup: _parseSetup(json['setup'] as String?),
      timeframe: _parseTimeframe(json['timeframe'] as String?),
      session: _parseSession(json['session'] as String?),
      emotionBefore: json['emotionBefore'] as int?,
      emotionAfter: json['emotionAfter'] as int?,
      confidence: json['confidence'] as int?,
      mistakes: json['mistakes'] as String?,
      notes: json['notes'] as String?,
      screenshots: (json['screenshots'] as List?)?.cast<String>() ?? [],
      chartImageUrl: json['chartImageUrl'] as String?,
      isOpen: json['isOpen'] as bool? ?? false,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      syncedToCloud: false,
    );
  }
  
  // Enum parsing helpers (import these from your trade_enums file)
  static Market _parseMarket(String? value) {
    return Market.values.firstWhere(
      (e) => e.name == value,
      orElse: () => Market.stocks,
    );
  }
  
  static TradeDirection _parseDirection(String? value) {
    return TradeDirection.values.firstWhere(
      (e) => e.name == value,
      orElse: () => TradeDirection.long,
    );
  }
  
  static TradeSetup? _parseSetup(String? value) {
    if (value == null) return null;
    return TradeSetup.values.firstWhere(
      (e) => e.name == value,
      orElse: () => TradeSetup.breakout,
    );
  }
  
  static Timeframe? _parseTimeframe(String? value) {
    if (value == null) return null;
    return Timeframe.values.firstWhere(
      (e) => e.name == value,
      orElse: () => Timeframe.m15,
    );
  }
  
  static TradingSession? _parseSession(String? value) {
    if (value == null) return null;
    return TradingSession.values.firstWhere(
      (e) => e.name == value,
      orElse: () => TradingSession.asian,
    );
  }
}
