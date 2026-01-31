import 'package:shared_preferences/shared_preferences.dart';
import 'package:wolf/domain/entities/trade.dart';
import 'package:wolf/domain/entities/trade_statistics.dart';
import 'package:wolf/domain/repositories/i_trade_repository.dart';
import 'package:wolf/data/repositories/trade_repository.dart';
import 'package:wolf/data/repositories/supabase_trades_repository.dart';

/// Hybrid repository that syncs between local Drift and Supabase cloud storage
/// Implements offline-first strategy: reads from local, writes to both
class HybridTradesRepository implements ITradeRepository {
  final TradeRepository _localRepository;
  final SupabaseTradesRepository? _cloudRepository;

  // Track deleted trade IDs to prevent re-sync
  static const String _deletedTradesKey = 'deleted_trade_ids';
  static Set<String> _deletedTradeIds = {};
  static bool _deletedIdsLoaded = false;

  // Prevent duplicate sync operations
  static bool _isSyncing = false;

  HybridTradesRepository(
    this._localRepository, {
    SupabaseTradesRepository? cloudRepository,
  }) : _cloudRepository = cloudRepository {
    _loadDeletedTradeIds();
  }

  bool get isCloudEnabled => _cloudRepository != null;

  /// Load deleted trade IDs from persistent storage
  Future<void> _loadDeletedTradeIds() async {
    if (_deletedIdsLoaded) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      final ids = prefs.getStringList(_deletedTradesKey) ?? [];
      _deletedTradeIds = ids.toSet();
      _deletedIdsLoaded = true;
    } catch (e) {
      print('Error loading deleted trade IDs: $e');
    }
  }

  /// Save a deleted trade ID to prevent re-sync
  Future<void> _markTradeAsDeleted(String cloudId) async {
    if (cloudId.isEmpty) return;
    _deletedTradeIds.add(cloudId);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_deletedTradesKey, _deletedTradeIds.toList());
    } catch (e) {
      print('Error saving deleted trade ID: $e');
    }
  }

  /// Check if a trade was previously deleted
  bool _wasTradeDeleted(String cloudId) {
    return _deletedTradeIds.contains(cloudId);
  }

  @override
  Future<List<Trade>> getAllTrades() async {
    // Return local trades immediately (offline-first)
    final localTrades = await _localRepository.getAllTrades();

    // Sync from cloud in background if available
    if (isCloudEnabled) {
      _syncFromCloud();
    }

    return localTrades;
  }

  @override
  Stream<List<Trade>> watchTrades() {
    // Watch local database for real-time updates
    return _localRepository.watchTrades();
  }

  @override
  Future<Trade?> getTradeById(int id) async {
    return _localRepository.getTradeById(id);
  }

  @override
  Future<List<Trade>> getOpenTrades() async {
    final trades = await _localRepository.getOpenTrades();

    if (isCloudEnabled) {
      _syncFromCloud();
    }

    return trades;
  }

  @override
  Future<List<Trade>> getClosedTrades() async {
    final trades = await _localRepository.getClosedTrades();

    if (isCloudEnabled) {
      _syncFromCloud();
    }

    return trades;
  }

  @override
  Future<List<Trade>> getTradesByDateRange(DateTime start, DateTime end) async {
    final trades = await _localRepository.getTradesByDateRange(start, end);

    if (isCloudEnabled) {
      _syncFromCloud();
    }

    return trades;
  }

  @override
  Future<List<Trade>> getTradesByStrategy(String strategy) async {
    final trades = await _localRepository.getTradesByStrategy(strategy);

    if (isCloudEnabled) {
      _syncFromCloud();
    }

    return trades;
  }

  @override
  Future<List<Trade>> getTradesByMarket(String market) async {
    final trades = await _localRepository.getTradesByMarket(market);

    if (isCloudEnabled) {
      _syncFromCloud();
    }

    return trades;
  }

  @override
  Future<List<Trade>> searchTrades(String query) async {
    return _localRepository.searchTrades(query);
  }

  // Prevent duplicate add operations
  static bool _isAdding = false;
  static String? _lastAddedTradeKey;
  static DateTime? _lastAddedTime;

  @override
  Future<int> addTrade(Trade trade) async {
    // Generate unique key for this trade
    final tradeKey = _getTradeKey(trade);

    // Prevent duplicate adds within 5 seconds
    if (_isAdding) {
      print('Add trade already in progress, ignoring duplicate call');
      return 0;
    }

    // Check if same trade was just added (within last 5 seconds)
    if (_lastAddedTradeKey == tradeKey &&
        _lastAddedTime != null &&
        DateTime.now().difference(_lastAddedTime!) <
            const Duration(seconds: 5)) {
      print('Duplicate trade detected, ignoring');
      return 0;
    }

    _isAdding = true;

    try {
      // Add to local database first
      final id = await _localRepository.addTrade(trade);

      if (id == 0) {
        _isAdding = false;
        return 0;
      }

      // Track this add to prevent duplicates
      _lastAddedTradeKey = tradeKey;
      _lastAddedTime = DateTime.now();

      // Sync to cloud if available
      if (isCloudEnabled) {
        try {
          await _cloudRepository!.addTrade(trade);
          // Mark as synced - need to get the trade with the new ID
          final addedTrade = await _localRepository.getTradeById(id);
          if (addedTrade != null) {
            await _localRepository.updateTrade(
              addedTrade.copyWith(syncedToCloud: true),
            );
          }
        } catch (e) {
          print('Cloud sync failed, trade saved locally: $e');
          // Still return id since local save succeeded
        }
      }

      return id;
    } catch (e) {
      print('Error adding trade: $e');
      return 0;
    } finally {
      _isAdding = false;
    }
  }

  @override
  Future<bool> updateTrade(Trade trade) async {
    try {
      // Update local first
      final success = await _localRepository.updateTrade(trade);

      if (!success) return false;

      // Sync to cloud if available
      if (isCloudEnabled) {
        try {
          await _cloudRepository!.updateTrade(trade);
          await _localRepository.updateTrade(
            trade.copyWith(syncedToCloud: true),
          );
        } catch (e) {
          print('Cloud sync failed, trade updated locally: $e');
        }
      }

      return true;
    } catch (e) {
      print('Error updating trade: $e');
      return false;
    }
  }

  @override
  Future<bool> deleteTrade(int id) async {
    try {
      // Get trade before deleting to get cloud ID
      final trade = await _localRepository.getTradeById(id);

      // Mark as deleted BEFORE deleting to prevent re-sync
      if (trade != null && trade.id.isNotEmpty) {
        await _markTradeAsDeleted(trade.id);
      }

      // Delete locally first
      final success = await _localRepository.deleteTrade(id);

      if (!success) return false;

      // Delete from cloud if available
      if (isCloudEnabled && trade != null && trade.id.isNotEmpty) {
        try {
          await _cloudRepository!.deleteTrade(trade.id);
        } catch (e) {
          print('Cloud delete failed: $e');
          // Trade is still marked as deleted locally, won't re-sync
        }
      }

      return true;
    } catch (e) {
      print('Error deleting trade: $e');
      return false;
    }
  }

  /// Sync trades from cloud to local database (background operation)
  Future<void> _syncFromCloud() async {
    if (!isCloudEnabled) return;
    if (_isSyncing) return; // Prevent concurrent syncs

    _isSyncing = true;

    try {
      // Ensure deleted IDs are loaded
      await _loadDeletedTradeIds();

      final cloudTrades = await _cloudRepository!.getAllTrades();
      final localTrades = await _localRepository.getAllTrades();

      // Create a set of local trade unique identifiers for fast lookup
      final localTradeKeys = localTrades.map((t) => _getTradeKey(t)).toSet();

      // Update local database with cloud trades
      for (final cloudTrade in cloudTrades) {
        // Skip if this trade was previously deleted
        if (_wasTradeDeleted(cloudTrade.id)) {
          continue;
        }

        // Check if trade exists locally by unique key
        final tradeKey = _getTradeKey(cloudTrade);
        if (!localTradeKeys.contains(tradeKey)) {
          // Add new trade from cloud
          await _localRepository.addTrade(
            cloudTrade.copyWith(syncedToCloud: true),
          );
        }
      }
    } catch (e) {
      print('Background sync from cloud failed: $e');
      // Fail silently - don't disrupt user experience
    } finally {
      _isSyncing = false;
    }
  }

  /// Generate a unique key for a trade to detect duplicates
  String _getTradeKey(Trade trade) {
    return '${trade.tradeDate.toIso8601String()}_${trade.instrument}_${trade.entryPrice}_${trade.quantity}';
  }

  /// Manual sync - call this when user pulls to refresh or opens app
  Future<void> syncAllTrades() async {
    if (!isCloudEnabled) return;

    try {
      // Get all unsynced local trades
      final localTrades = await _localRepository.getAllTrades();
      final unsyncedTrades = localTrades
          .where((t) => !t.syncedToCloud)
          .toList();

      // Upload unsynced trades to cloud
      for (final trade in unsyncedTrades) {
        try {
          await _cloudRepository!.addTrade(trade);
          await _localRepository.updateTrade(
            trade.copyWith(syncedToCloud: true),
          );
        } catch (e) {
          print('Failed to sync trade ${trade.id}: $e');
        }
      }

      // Download new trades from cloud
      await _syncFromCloud();

      print('Sync completed successfully');
    } catch (e) {
      print('Sync failed: $e');
      rethrow;
    }
  }

  @override
  Future<TradeStatistics> calculateStatistics({
    DateTime? startDate,
    DateTime? endDate,
    String? strategy,
    String? market,
  }) async {
    return _localRepository.calculateStatistics(
      startDate: startDate,
      endDate: endDate,
      strategy: strategy,
      market: market,
    );
  }
}
